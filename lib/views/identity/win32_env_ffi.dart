import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// Win32 Registry & Process constants
const int _hkeyCurrentUser = 0x80000001;
const int _hkeyLocalMachine = 0x80000002;
const int _keyRead = 0x20019;
const int _keyWrite = 0x20006;
const int _regSz = 1;
const int _regDword = 4;
const int _regMultiSz = 7;
const int _errorSuccess = 0;
const int _createNoWindow = 0x08000000;
const int _infiniteWait = 0xFFFFFFFF;
const int _hwndBroadcast = 0xFFFF;
const int _wmSettingChange = 0x001A;
const int _smtoAbortIfHung = 0x0002;

final class _StartupInfoW extends Struct {
  @Uint32()
  external int cb;
  external Pointer<Utf16> lpReserved;
  external Pointer<Utf16> lpDesktop;
  external Pointer<Utf16> lpTitle;
  @Uint32()
  external int dwX;
  @Uint32()
  external int dwY;
  @Uint32()
  external int dwXSize;
  @Uint32()
  external int dwYSize;
  @Uint32()
  external int dwXCountChars;
  @Uint32()
  external int dwYCountChars;
  @Uint32()
  external int dwFillAttribute;
  @Uint32()
  external int dwFlags;
  @Uint16()
  external int wShowWindow;
  @Uint16()
  external int cbReserved2;
  external Pointer<Uint8> lpReserved2;
  @IntPtr()
  external int hStdInput;
  @IntPtr()
  external int hStdOutput;
  @IntPtr()
  external int hStdError;
}

final class _ProcessInformation extends Struct {
  @IntPtr()
  external int hProcess;
  @IntPtr()
  external int hThread;
  @Uint32()
  external int dwProcessId;
  @Uint32()
  external int dwThreadId;
}

/// Pure in-process Win32 FFI utilities.
/// Eliminates all cmd.exe / powershell.exe / reg.exe / ipconfig.exe console spawns.
class Win32NativeEnv {
  Win32NativeEnv._();

  static DynamicLibrary? _advapi32;
  static DynamicLibrary? _kernel32;
  static DynamicLibrary? _user32;
  static DynamicLibrary? _dnsapi;

  static DynamicLibrary get _advapi =>
      _advapi32 ??= DynamicLibrary.open('advapi32.dll');
  static DynamicLibrary get _kernel =>
      _kernel32 ??= DynamicLibrary.open('kernel32.dll');
  static DynamicLibrary get _user =>
      _user32 ??= DynamicLibrary.open('user32.dll');
  static DynamicLibrary get _dns =>
      _dnsapi ??= DynamicLibrary.open('dnsapi.dll');

  static int? _openKey(int root, String subKey, int access) {
    if (!Platform.isWindows) return null;
    final fn = _advapi.lookupFunction<
      Int32 Function(IntPtr, Pointer<Utf16>, Uint32, Uint32, Pointer<IntPtr>),
      int Function(int, Pointer<Utf16>, int, int, Pointer<IntPtr>)
    >('RegOpenKeyExW');
    final subPtr = subKey.toNativeUtf16();
    final hKeyOut = calloc<IntPtr>();
    try {
      final rc = fn(root, subPtr, 0, access, hKeyOut);
      return rc == _errorSuccess ? hKeyOut.value : null;
    } finally {
      calloc.free(subPtr);
      calloc.free(hKeyOut);
    }
  }

  static void _closeKey(int hKey) {
    final fn = _advapi.lookupFunction<
      Int32 Function(IntPtr),
      int Function(int)
    >('RegCloseKey');
    fn(hKey);
  }

  static String? readRegString({
    required bool localMachine,
    required String subKey,
    required String valueName,
  }) {
    final hKey = _openKey(
      localMachine ? _hkeyLocalMachine : _hkeyCurrentUser,
      subKey,
      _keyRead,
    );
    if (hKey == null) return null;
    final fn = _advapi.lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      )
    >('RegQueryValueExW');
    final namePtr = valueName.toNativeUtf16();
    final typePtr = calloc<Uint32>();
    final sizePtr = calloc<Uint32>();
    Pointer<Uint8>? buf;
    try {
      if (fn(hKey, namePtr, nullptr, typePtr, nullptr, sizePtr) !=
              _errorSuccess ||
          sizePtr.value <= 0) {
        return null;
      }
      buf = calloc<Uint8>(sizePtr.value + 4);
      if (fn(hKey, namePtr, nullptr, typePtr, buf, sizePtr) != _errorSuccess) {
        return null;
      }
      if (typePtr.value == _regDword && sizePtr.value >= 4) {
        return buf.cast<Uint32>().value.toString();
      }
      return buf.cast<Utf16>().toDartString();
    } finally {
      if (buf != null) calloc.free(buf);
      calloc.free(namePtr);
      calloc.free(typePtr);
      calloc.free(sizePtr);
      _closeKey(hKey);
    }
  }

  static int? readRegDword({
    required bool localMachine,
    required String subKey,
    required String valueName,
  }) {
    final hKey = _openKey(
      localMachine ? _hkeyLocalMachine : _hkeyCurrentUser,
      subKey,
      _keyRead,
    );
    if (hKey == null) return null;
    final fn = _advapi.lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      )
    >('RegQueryValueExW');
    final namePtr = valueName.toNativeUtf16();
    final typePtr = calloc<Uint32>();
    final sizePtr = calloc<Uint32>()..value = 4;
    final dataPtr = calloc<Uint32>();
    try {
      final rc = fn(
        hKey,
        namePtr,
        nullptr,
        typePtr,
        dataPtr.cast<Uint8>(),
        sizePtr,
      );
      if (rc == _errorSuccess && typePtr.value == _regDword) {
        return dataPtr.value;
      }
      return null;
    } finally {
      calloc.free(namePtr);
      calloc.free(typePtr);
      calloc.free(sizePtr);
      calloc.free(dataPtr);
      _closeKey(hKey);
    }
  }

  static List<String> readRegMultiSz({
    required bool localMachine,
    required String subKey,
    required String valueName,
  }) {
    final hKey = _openKey(
      localMachine ? _hkeyLocalMachine : _hkeyCurrentUser,
      subKey,
      _keyRead,
    );
    if (hKey == null) return const [];
    final fn = _advapi.lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Uint32>,
        Pointer<Uint32>,
        Pointer<Uint8>,
        Pointer<Uint32>,
      )
    >('RegQueryValueExW');
    final namePtr = valueName.toNativeUtf16();
    final typePtr = calloc<Uint32>();
    final sizePtr = calloc<Uint32>();
    Pointer<Uint8>? buf;
    try {
      if (fn(hKey, namePtr, nullptr, typePtr, nullptr, sizePtr) !=
              _errorSuccess ||
          sizePtr.value <= 2) {
        return const [];
      }
      buf = calloc<Uint8>(sizePtr.value + 4);
      if (fn(hKey, namePtr, nullptr, typePtr, buf, sizePtr) != _errorSuccess) {
        return const [];
      }
      final units = buf.cast<Uint16>().asTypedList(sizePtr.value ~/ 2);
      final out = <String>[];
      var start = 0;
      for (var i = 0; i < units.length; i++) {
        if (units[i] == 0) {
          if (i > start) {
            out.add(String.fromCharCodes(units.sublist(start, i)));
          }
          start = i + 1;
        }
      }
      return out;
    } finally {
      if (buf != null) calloc.free(buf);
      calloc.free(namePtr);
      calloc.free(typePtr);
      calloc.free(sizePtr);
      _closeKey(hKey);
    }
  }

  static bool writeRegString({
    required String subKey,
    required String valueName,
    required String value,
  }) {
    final hKey = _openKey(_hkeyCurrentUser, subKey, _keyWrite);
    if (hKey == null) return false;
    final fn = _advapi.lookupFunction<
      Int32 Function(IntPtr, Pointer<Utf16>, Uint32, Uint32, Pointer<Uint8>, Uint32),
      int Function(int, Pointer<Utf16>, int, int, Pointer<Uint8>, int)
    >('RegSetValueExW');
    final namePtr = valueName.toNativeUtf16();
    final valPtr = value.toNativeUtf16();
    try {
      final byteLen = (value.length + 1) * 2;
      return fn(hKey, namePtr, 0, _regSz, valPtr.cast<Uint8>(), byteLen) ==
          _errorSuccess;
    } finally {
      calloc.free(namePtr);
      calloc.free(valPtr);
      _closeKey(hKey);
    }
  }

  static bool writeRegMultiSz({
    required String subKey,
    required String valueName,
    required List<String> values,
  }) {
    final hKey = _openKey(_hkeyCurrentUser, subKey, _keyWrite);
    if (hKey == null) return false;
    final fn = _advapi.lookupFunction<
      Int32 Function(IntPtr, Pointer<Utf16>, Uint32, Uint32, Pointer<Uint8>, Uint32),
      int Function(int, Pointer<Utf16>, int, int, Pointer<Uint8>, int)
    >('RegSetValueExW');
    final namePtr = valueName.toNativeUtf16();
    final units = <int>[];
    for (final v in values) {
      if (v.isEmpty) continue;
      units.addAll(v.codeUnits);
      units.add(0);
    }
    units.add(0);
    final dataPtr = calloc<Uint16>(units.length);
    try {
      for (var i = 0; i < units.length; i++) {
        dataPtr[i] = units[i];
      }
      return fn(
            hKey,
            namePtr,
            0,
            _regMultiSz,
            dataPtr.cast<Uint8>(),
            units.length * 2,
          ) ==
          _errorSuccess;
    } finally {
      calloc.free(namePtr);
      calloc.free(dataPtr);
      _closeKey(hKey);
    }
  }

  static bool deleteRegValue({
    required String subKey,
    required String valueName,
  }) {
    final hKey = _openKey(_hkeyCurrentUser, subKey, _keyWrite);
    if (hKey == null) return false;
    final fn = _advapi.lookupFunction<
      Int32 Function(IntPtr, Pointer<Utf16>),
      int Function(int, Pointer<Utf16>)
    >('RegDeleteValueW');
    final namePtr = valueName.toNativeUtf16();
    try {
      final rc = fn(hKey, namePtr);
      return rc == _errorSuccess || rc == 2; // ERROR_FILE_NOT_FOUND is fine
    } finally {
      calloc.free(namePtr);
      _closeKey(hKey);
    }
  }

  /// Sets the Windows user GeoID natively via kernel32!SetUserGeoID (no subprocess).
  static bool setUserGeoId(int geoId) {
    if (!Platform.isWindows || geoId <= 0) return false;
    try {
      final fn = _kernel.lookupFunction<
        Int32 Function(Int32),
        int Function(int)
      >('SetUserGeoID');
      return fn(geoId) != 0;
    } catch (_) {
      return false;
    }
  }

  /// Flushes the Windows DNS resolver cache natively via dnsapi!DnsFlushResolverCache (no ipconfig).
  static bool flushDnsCache() {
    if (!Platform.isWindows) return false;
    try {
      final fn = _dns.lookupFunction<Int32 Function(), int Function()>(
        'DnsFlushResolverCache',
      );
      return fn() != 0;
    } catch (_) {
      return false;
    }
  }

  /// Broadcasts WM_SETTINGCHANGE asynchronously via SendNotifyMessageW (0 ms return, never blocks UI).
  /// Falls back to SendMessageTimeoutW (150 ms) only if SendNotifyMessageW is unavailable.
  static void broadcastSettingChange(String area) {
    if (!Platform.isWindows) return;
    final areaPtr = area.toNativeUtf16();
    try {
      try {
        final notify = _user.lookupFunction<
          Int32 Function(IntPtr, Uint32, IntPtr, Pointer<Utf16>),
          int Function(int, int, int, Pointer<Utf16>)
        >('SendNotifyMessageW');
        notify(_hwndBroadcast, _wmSettingChange, 0, areaPtr);
        return;
      } catch (_) {}

      final fn = _user.lookupFunction<
        IntPtr Function(
          IntPtr,
          Uint32,
          IntPtr,
          Pointer<Utf16>,
          Uint32,
          Uint32,
          Pointer<IntPtr>,
        ),
        int Function(
          int,
          int,
          int,
          Pointer<Utf16>,
          int,
          int,
          Pointer<IntPtr>,
        )
      >('SendMessageTimeoutW');
      final resultPtr = calloc<IntPtr>();
      try {
        fn(
          _hwndBroadcast,
          _wmSettingChange,
          0,
          areaPtr,
          _smtoAbortIfHung,
          150,
          resultPtr,
        );
      } finally {
        calloc.free(resultPtr);
      }
    } catch (_) {
    } finally {
      calloc.free(areaPtr);
    }
  }

  /// Launches a system executable completely invisibly using Win32 CreateProcessW + CREATE_NO_WINDOW.
  /// Guarantees zero cmd/conhost window flicker.
  static int? runHiddenExecutable(
    String commandLine, {
    int timeoutMs = 5000,
  }) {
    if (!Platform.isWindows) return null;
    final createProc = _kernel.lookupFunction<
      Int32 Function(
        Pointer<Utf16>,
        Pointer<Utf16>,
        Pointer<Void>,
        Pointer<Void>,
        Int32,
        Uint32,
        Pointer<Void>,
        Pointer<Utf16>,
        Pointer<_StartupInfoW>,
        Pointer<_ProcessInformation>,
      ),
      int Function(
        Pointer<Utf16>,
        Pointer<Utf16>,
        Pointer<Void>,
        Pointer<Void>,
        int,
        int,
        Pointer<Void>,
        Pointer<Utf16>,
        Pointer<_StartupInfoW>,
        Pointer<_ProcessInformation>,
      )
    >('CreateProcessW');
    final waitSingle = _kernel.lookupFunction<
      Uint32 Function(IntPtr, Uint32),
      int Function(int, int)
    >('WaitForSingleObject');
    final getExit = _kernel.lookupFunction<
      Int32 Function(IntPtr, Pointer<Uint32>),
      int Function(int, Pointer<Uint32>)
    >('GetExitCodeProcess');
    final closeHandle = _kernel.lookupFunction<
      Int32 Function(IntPtr),
      int Function(int)
    >('CloseHandle');

    final cmdPtr = commandLine.toNativeUtf16();
    final si = calloc<_StartupInfoW>();
    final pi = calloc<_ProcessInformation>();
    final exitPtr = calloc<Uint32>();
    try {
      si.ref.cb = sizeOf<_StartupInfoW>();
      final ok = createProc(
        nullptr,
        cmdPtr,
        nullptr,
        nullptr,
        0,
        _createNoWindow,
        nullptr,
        nullptr,
        si,
        pi,
      );
      if (ok == 0) return null;
      try {
        final waitMs = timeoutMs <= 0 ? _infiniteWait : timeoutMs;
        final waitRes = waitSingle(pi.ref.hProcess, waitMs);
        if (waitRes == 0 && getExit(pi.ref.hProcess, exitPtr) != 0) {
          return exitPtr.value;
        }
        return null;
      } finally {
        closeHandle(pi.ref.hThread);
        closeHandle(pi.ref.hProcess);
      }
    } finally {
      calloc.free(cmdPtr);
      calloc.free(si);
      calloc.free(pi);
      calloc.free(exitPtr);
    }
  }

  /// Reads the active Windows Internet Settings system proxy directly from HKCU (zero reg.exe).
  static String? readWindowsSystemProxy() {
    if (!Platform.isWindows) return null;
    const key = r'Software\Microsoft\Windows\CurrentVersion\Internet Settings';
    final enabled = readRegDword(
      localMachine: false,
      subKey: key,
      valueName: 'ProxyEnable',
    );
    if (enabled != 1) return null;
    var server = readRegString(
      localMachine: false,
      subKey: key,
      valueName: 'ProxyServer',
    )?.trim() ?? '';
    if (server.isEmpty) return null;
    if (server.contains('=')) {
      final httpsM =
          RegExp(r'https=([^;]+)', caseSensitive: false).firstMatch(server);
      final httpM =
          RegExp(r'http=([^;]+)', caseSensitive: false).firstMatch(server);
      server = (httpsM?.group(1) ?? httpM?.group(1) ?? '').trim();
    }
    server = server.replaceFirst(RegExp(r'^https?://'), '').replaceAll('/', '');
    return server.contains(':') ? 'PROXY $server; DIRECT' : null;
  }
}
