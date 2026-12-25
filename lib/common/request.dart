import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/headers.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/common/string.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/views/identity/win32_env_ffi.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' show join;

class Request {
  static const _releasesPerPage = 100;
  static const _releasePages = 5;

  late final Dio dio;
  late final Dio _clashDio;

  /// Refuses an untrusted certificate even with the certificate check turned
  /// off, because what it fetches is installed, on Windows as administrator.
  @visibleForTesting
  late final Dio releaseDio;

  String Function(Uri uri)? _proxyFor;
  String Function()? _userAgent;

  void attach({
    required String Function(Uri uri) proxyFor,
    required String Function() userAgent,
  }) {
    _proxyFor = proxyFor;
    _userAgent = userAgent;
  }

  Request() {
    dio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    dio.httpClientAdapter = _OverridesAwareAdapter(_verifyingClient);
    _clashDio = Dio();
    _clashDio.httpClientAdapter = _OverridesAwareAdapter(() {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 12);
      client.findProxy = (Uri uri) {
        if (_userAgent case final userAgent?) {
          client.userAgent = userAgent();
        }
        return _findProxy(uri);
      };
      return client;
    });
    releaseDio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    releaseDio.httpClientAdapter = _OverridesAwareAdapter(_verifyingClient);
  }

  HttpClient _verifyingClient() => HttpClient()
    ..badCertificateCallback = ((_, _, _) => false)
    ..findProxy = _findProxy;

  String _findProxy(Uri uri) => _proxyFor?.call(uri) ?? 'DIRECT';

  Future<Response<T>> _download<T>(String url, ResponseType responseType) async {
    final target = downloadTarget(url);
    final currentProxy = _findProxy(target.uri);
    try {
      return await _downloadWithDio<T>(
        _clashDio,
        target,
        url,
        responseType,
      );
    } on DioException catch (firstError) {
      if (!_shouldRetrySubscriptionError(firstError, target.uri)) {
        rethrow;
      }
      final isTlsFailure = _isTlsError(firstError);
      final isProxyAuthMismatch =
          firstError.type == DioExceptionType.badResponse &&
          firstError.response?.statusCode == HttpStatus.proxyAuthenticationRequired;
      final isNetworkOrTimeout =
          firstError.type == DioExceptionType.connectionError ||
          firstError.type == DioExceptionType.connectionTimeout ||
          firstError.type == DioExceptionType.receiveTimeout ||
          firstError.type == DioExceptionType.sendTimeout ||
          isProxyAuthMismatch;

      // Build ordered alternate routes so subscription import survives broken/idle local proxies,
      // port collisions with another local client (HTTP 407), missing intermediate CAs, or direct-blocked networks.
      final systemProxy = _readExternalSystemProxy();
      final envProxy = HttpClient.findProxyFromEnvironment(target.uri);
      final alternateRoutes = <String>[
        if (systemProxy != null && systemProxy != currentProxy) systemProxy,
        if (envProxy != 'DIRECT' &&
            envProxy != currentProxy &&
            envProxy != systemProxy)
          envProxy,
        // If current active proxy stalled/failed (e.g. mixed-port dead or node unreachable),
        // fall back to DIRECT so domestic/CDN subscription URLs still import cleanly.
        if (currentProxy != 'DIRECT') 'DIRECT',
      ];

      var sawTlsFailure = isTlsFailure;
      for (final route in alternateRoutes) {
        commonPrint.log(
          'Subscription download via $currentProxy failed (${firstError.type}); retrying via $route',
          logLevel: LogLevel.warning,
        );
        final altDio = _buildFallbackSubscriptionDio(
          proxyRule: route,
          allowUntrustedCert: false,
        );
        try {
          return await _downloadWithDio<T>(
            altDio,
            target,
            url,
            responseType,
          );
        } on DioException catch (altError) {
          if (_isTlsError(altError)) {
            sawTlsFailure = true;
          } else if (!isNetworkOrTimeout && !sawTlsFailure) {
            rethrow;
          }
        } finally {
          altDio.close(force: true);
        }
      }

      // If TLS verification failed (missing intermediate CA or self-signed subscription endpoint),
      // retry once with certificate verification relaxed (subscription import only; releaseDio stays strictly verified).
      if (sawTlsFailure) {
        final tlsRoute = alternateRoutes.isNotEmpty
            ? alternateRoutes.first
            : currentProxy;
        commonPrint.log(
          'Subscription TLS handshake failed for ${target.uri.host}; retrying with relaxed certificate check via $tlsRoute',
          logLevel: LogLevel.warning,
        );
        final relaxedDio = _buildFallbackSubscriptionDio(
          proxyRule: tlsRoute,
          allowUntrustedCert: true,
        );
        try {
          return await _downloadWithDio<T>(
            relaxedDio,
            target,
            url,
            responseType,
          );
        } finally {
          relaxedDio.close(force: true);
        }
      }
      rethrow;
    }
  }

  Future<Response<T>> _downloadWithDio<T>(
    Dio client,
    ({Uri uri, Map<String, Object> headers}) target,
    String rawUrl,
    ResponseType responseType,
  ) {
    final cancelToken = CancelToken();
    return client
        .getUri<T>(
          target.uri,
          options: Options(
            responseType: responseType,
            headers: {
              'Accept': '*/*',
              ...target.headers,
            },
          ),
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (received > maxSubscriptionDownloadBytes ||
                total > maxSubscriptionDownloadBytes) {
              cancelToken.cancel('response exceeds download size limit');
            }
          },
        )
        .timeout(
          downloadTimeoutDuration,
          onTimeout: () {
            cancelToken.cancel();
            throw DioException.receiveTimeout(
              timeout: downloadTimeoutDuration,
              requestOptions: RequestOptions(path: rawUrl),
            );
          },
        );
  }

  bool _isTlsError(DioException e) {
    if (e.type == DioExceptionType.badCertificate) return true;
    final err = e.error;
    return err is TlsException || err is HandshakeException;
  }

  bool _isLoopbackHost(Uri uri) {
    final host = uri.host.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1' || host == '::1';
  }

  bool _shouldRetrySubscriptionError(DioException e, Uri uri) {
    if (_isLoopbackHost(uri)) return false;
    if (_isTlsError(e)) return true;
    if (e.type == DioExceptionType.badResponse &&
        e.response?.statusCode == HttpStatus.proxyAuthenticationRequired) {
      return true;
    }
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
  }

  Dio _buildFallbackSubscriptionDio({
    required String proxyRule,
    required bool allowUntrustedCert,
  }) {
    final fallback = Dio();
    fallback.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.connectionTimeout = const Duration(seconds: 12);
        if (_userAgent case final userAgent?) {
          client.userAgent = userAgent();
        }
        client.findProxy = (_) => proxyRule;
        if (allowUntrustedCert) {
          client.badCertificateCallback = (_, _, _) => true;
        }
        return client;
      },
    );
    return fallback;
  }

  /// Detects an already-running external system proxy (native Win32 Registry or env vars — zero reg.exe)
  /// so first-time subscription import works even before Veil's own core is started.
  String? _readEnvProxyOnly() {
    for (final key in const [
      'HTTPS_PROXY',
      'https_proxy',
      'HTTP_PROXY',
      'http_proxy',
    ]) {
      final raw = Platform.environment[key]?.trim() ?? '';
      if (raw.isNotEmpty) {
        final cleaned = raw
            .replaceFirst(RegExp(r'^https?://'), '')
            .replaceAll('/', '');
        if (cleaned.contains(':')) return 'PROXY $cleaned; DIRECT';
      }
    }
    return null;
  }

  String? _readExternalSystemProxy() {
    final envProxy = _readEnvProxyOnly();
    if (envProxy != null) return envProxy;
    if (!Platform.isWindows) return null;
    try {
      return Win32NativeEnv.readWindowsSystemProxy();
    } catch (_) {
      return null;
    }
  }

  Future<Response<Uint8List>> getFileResponseForUrl(String url) async =>
      _download<Uint8List>(url, ResponseType.bytes);

  Future<Response<String>> getTextResponseForUrl(String url) async {
    try {
      return await _download<String>(url, ResponseType.plain);
    } catch (e) {
      commonPrint.log(
        'getTextResponseForUrl error ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      rethrow;
    }
  }

  /// Null when this build is current; throws when GitHub cannot be asked.
  Future<Map<String, dynamic>?> checkForUpdate(
    UpdateChannel channel, {
    required String installedVersion,
  }) async {
    final release = await newestRelease(channel);
    final remote = ReleaseVersion.tryParse(release['tag_name'] as String);
    final installed = installedReleaseVersion(installedVersion);
    return remote != null && remote > installed ? release : null;
  }

  Future<Map<String, dynamic>> newestRelease(UpdateChannel channel) {
    return switch (channel) {
      UpdateChannel.stable => latestRelease(),
      UpdateChannel.pre => newestOfAllReleases(),
    };
  }

  /// `releases/latest` never names a prerelease, so this reads the list. The
  /// feed answers without the hourly API quota but carries no release body,
  /// and holds only GitHub's ten newest entries, so each can be probed.
  Future<Map<String, dynamic>> newestOfAllReleases() async {
    try {
      for (var page = 1; page <= _releasePages; page++) {
        final response = await dio.get<List<dynamic>>(
          'https://api.github.com/repos/$repository/releases',
          queryParameters: {'per_page': _releasesPerPage, 'page': page},
          options: Options(responseType: ResponseType.json),
        );
        final listed = response.data!;
        final releases = {
          for (final release in listed)
            if (release case {'draft': false, 'tag_name': final String tag})
              tag: release as Map<String, dynamic>,
        };
        for (final tag in _candidates(releases.keys)) {
          if (releases[tag] case {
            'assets': final List<dynamic> assets,
          } when _namesChecksums(assets, tag)) {
            return releases[tag]!;
          }
        }
        if (listed.length < _releasesPerPage) {
          break;
        }
      }
      throw const FormatException('No release in the list');
    } on DioException catch (error) {
      commonPrint.log(
        'release list API failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    final response = await dio.get<String>(
      'https://github.com/$repository/releases.atom',
      options: Options(responseType: ResponseType.plain),
    );
    for (final tag in _candidates(releaseTagsOfFeed(response.data ?? ''))) {
      if (await _hasChecksums(tag)) return {'tag_name': tag};
    }
    throw const FormatException('No release in the feed');
  }

  Iterable<String> _candidates(Iterable<String> tags) =>
      releaseTagsNewestFirst(tags).where(namesReleaseFiles);

  bool _namesChecksums(List<dynamic> assets, String tag) {
    final name = updateChecksumsName(tag);
    return assets.any((asset) => asset is Map && asset['name'] == name);
  }

  /// The feed lists bare tags too, such as one whose release is still building.
  Future<bool> _hasChecksums(String tag) async {
    try {
      await dio.headUri<void>(
        releaseAssetUri(tag, updateChecksumsName(tag)),
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status != null && status < 400,
        ),
      );
      return true;
    } on DioException catch (error) {
      if (error.response?.statusCode == HttpStatus.notFound) return false;
      rethrow;
    }
  }

  /// The release page redirect still answers once the hourly API quota is spent.
  Future<Map<String, dynamic>> latestRelease() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        'https://api.github.com/repos/$repository/releases/latest',
        options: Options(responseType: ResponseType.json),
      );
      return response.data!;
    } on DioException catch (error) {
      commonPrint.log(
        'latest release API failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    final response = await dio.get<void>(
      'https://github.com/$repository/releases/latest',
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status != null && status < 400,
      ),
    );
    final location = response.headers.firstValue(HttpHeaders.locationHeader);
    final segments = Uri.tryParse(location ?? '')?.pathSegments ?? const [];
    final tagIndex = segments.indexOf('tag') + 1;
    if (tagIndex == 0 || tagIndex >= segments.length) {
      throw FormatException('No release tag in the redirect', location);
    }
    return {'tag_name': segments[tagIndex]};
  }

  Future<String> downloadVerifiedRelease({
    required String tag,
    required String name,
    required String directory,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    final checksums = updateChecksumsName(tag);
    final sums = await _releaseFile(
      checksums,
      () => releaseDio.getUri<String>(
        releaseAssetUri(tag, checksums),
        options: Options(responseType: ResponseType.plain),
        cancelToken: cancelToken,
      ),
    );
    final expected = releaseChecksum(sums.data ?? '', name);
    if (expected == null) {
      throw ReleaseFileMissingException(name);
    }
    final path = join(directory, name);
    final uri = releaseAssetUri(tag, name);
    await _releaseFile(name, () async {
      if (app case final android?) {
        await android.downloadFile(
          uri,
          path,
          title: name,
          onReceiveProgress: onReceiveProgress ?? (_, _) {},
          cancelToken: cancelToken ?? CancelToken(),
        );
      } else {
        await releaseDio.downloadUri(
          uri,
          path,
          onReceiveProgress: onReceiveProgress,
          cancelToken: cancelToken,
        );
      }
    });
    if (await fileSha256(path) != expected) {
      throw ReleaseNotVerifiedException(name);
    }
    return path;
  }
}

// DownloadManager reports an HTTP failure by its status code.
Future<T> _releaseFile<T>(String name, Future<T> Function() fetch) async {
  try {
    return await fetch();
  } on DioException catch (error) {
    if (error.response?.statusCode == HttpStatus.notFound) {
      throw ReleaseFileMissingException(name);
    }
    rethrow;
  } on SystemDownloadException catch (error) {
    if (error.reason == HttpStatus.notFound) {
      throw ReleaseFileMissingException(name);
    }
    rethrow;
  }
}

final request = Request();

class _OverridesAwareAdapter implements HttpClientAdapter {
  _OverridesAwareAdapter([this._createHttpClient]);

  final HttpClient Function()? _createHttpClient;
  HttpOverrides? _overrides;
  IOHttpClientAdapter? _inner;
  var _closed = false;

  IOHttpClientAdapter _adapter() {
    final current = HttpOverrides.current;
    final existing = _inner;
    if (existing != null && identical(_overrides, current)) {
      return existing;
    }
    existing?.close();
    _overrides = current;
    return _inner = IOHttpClientAdapter(createHttpClient: _createHttpClient);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    if (_closed) {
      throw StateError(
        "Can't establish connection after the adapter was closed.",
      );
    }
    return _adapter().fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) {
    _closed = true;
    _inner?.close(force: force);
    _inner = null;
  }
}

final _feedLink = RegExp(r'<link\b[^>]*\bhref="([^"]+)"');

@visibleForTesting
Iterable<String> releaseTagsOfFeed(String feed) sync* {
  for (final match in _feedLink.allMatches(feed)) {
    final segments = Uri.tryParse(match[1]!)?.pathSegments ?? const [];
    final tagIndex = segments.indexOf('tag') + 1;
    if (tagIndex > 0 && tagIndex < segments.length) {
      yield segments[tagIndex];
    }
  }
}

const maxSubscriptionDownloadBytes = 128 * 1024 * 1024;

final class _DecompressionOverflow implements Exception {
  const _DecompressionOverflow();
}

final class _BoundedBytesSink implements Sink<List<int>> {
  _BoundedBytesSink(this.maxBytes);

  final int maxBytes;
  final BytesBuilder _builder = BytesBuilder(copy: false);

  Uint8List takeBytes() => _builder.takeBytes();

  @override
  void add(List<int> data) {
    if (_builder.length + data.length > maxBytes) {
      throw const _DecompressionOverflow();
    }
    _builder.add(data);
  }

  @override
  void close() {}
}

/// Some subscription servers send a gzip or zlib body without saying so in
/// Content-Encoding, which is the only signal dart:io decompresses on.
Uint8List decompressUnlabeled(Uint8List bytes) {
  final codec = switch (bytes) {
    [0x1f, 0x8b, ...] => gzip,
    [0x78, final flags, ...] when (0x78 << 8 | flags) % 31 == 0 => zlib,
    _ => null,
  };
  if (codec == null) {
    return bytes;
  }
  final sink = _BoundedBytesSink(maxSubscriptionDownloadBytes);
  try {
    codec.decoder.startChunkedConversion(sink)
      ..add(bytes)
      ..close();
    return sink.takeBytes();
  } on _DecompressionOverflow {
    throw const FormatException('Decompressed payload is too large');
  } on FormatException {
    return bytes;
  }
}

/// dart:io turns [Uri.userInfo] into Basic credentials still percent-encoded.
@visibleForTesting
({Uri uri, Map<String, Object> headers}) downloadTarget(String url) {
  final uri = url.webUri ?? Uri.parse(url);
  if (uri.userInfo.isEmpty) {
    return (uri: uri, headers: const {});
  }
  final credentials = uri.userInfo.split(':').map(_decodeUserInfo).join(':');
  return (
    uri: uri.replace(userInfo: ''),
    headers: {
      HttpHeaders.authorizationHeader:
          'Basic ${base64.encode(utf8.encode(credentials))}',
    },
  );
}

/// A stray `%` throws [ArgumentError]; a valid escape of bytes that are not
/// UTF-8, such as `%FF`, throws [FormatException].
String? _tryDecodeComponent(String value) {
  try {
    return Uri.decodeComponent(value);
  } on ArgumentError {
    return null;
  } on FormatException {
    return null;
  }
}

String _decodeUserInfo(String value) => _tryDecodeComponent(value) ?? value;

String? getFileNameForDisposition(String? disposition) {
  if (disposition == null) return null;
  final Map<String, String?> parameters;
  try {
    parameters = HeaderValue.parse(disposition).parameters;
  } on HttpException {
    return null;
  }
  final fileNamePointKey = parameters.keys.firstWhere(
    (key) => key == 'filename*',
    orElse: () => '',
  );
  if (fileNamePointKey.isNotEmpty) {
    final res = parameters[fileNamePointKey]?.split("''") ?? [];
    // RFC 6266 §3: a field that does not decode is ignored.
    final decoded = res.length >= 2 ? _tryDecodeComponent(res[1]) : null;
    if (decoded != null) {
      return decoded;
    }
  }
  final fileNameKey = parameters.keys.firstWhere(
    (key) => key == 'filename',
    orElse: () => '',
  );
  if (fileNameKey.isEmpty) return null;
  return parameters[fileNameKey];
}
