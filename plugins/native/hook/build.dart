import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';
import 'package:path/path.dart' as p;
import 'package:setup_hooks/setup_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.userDefines['build_assets'] == false) {
      stdout.writeln('Skipping the Rust build: user-define build_assets=false');
      return;
    }
    if (input.config.buildCodeAssets) {
      final repoRoot = Directory.fromUri(input.packageRoot.resolve('../..')).path;
      final code = input.config.code;
      String? prebuiltSrc;
      String? outName;
      if (code.targetOS == OS.windows && code.targetArchitecture == Architecture.x64) {
        prebuiltSrc = p.join(repoRoot, '.prebuilt_windows', 'native.dll');
        outName = 'native.dll';
      } else if (code.targetOS == OS.android && code.targetArchitecture == Architecture.arm64) {
        prebuiltSrc = p.join(repoRoot, '.prebuilt_android', 'lib', 'arm64-v8a', 'libnative.so');
        outName = 'libnative.so';
      }
      if (prebuiltSrc != null && outName != null && File(prebuiltSrc).existsSync()) {
        final outDir = Directory.fromUri(input.outputDirectory);
        await outDir.create(recursive: true);
        final outFile = File(p.join(outDir.path, outName));
        await File(prebuiltSrc).copy(outFile.path);
        output.dependencies.add(Uri.file(prebuiltSrc));
        output.assets.code.add(
          CodeAsset(
            package: input.packageName,
            name: 'src/rust/frb_generated.io.dart',
            linkMode: DynamicLoadingBundled(),
            file: outFile.uri,
          ),
          routing: const ToAppBundle(),
        );
        return;
      }
    }
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: _cratePath,
      extraCargoEnvironmentVariables: {..._trimmedPathEnvironment(input)},
    ).run(input: input, output: output);
  });
}

const _cratePath = 'rust';

Map<String, String> _trimmedPathEnvironment(BuildInput input) {
  if (!input.config.buildCodeAssets) return const {};
  return trimmedPathEnvironment(
    checkoutDir: Directory.fromUri(input.packageRoot.resolve('../..')).path,
    toolchainDir: Directory.fromUri(input.packageRoot.resolve(_cratePath)).path,
    targetTriple: rustTargetTriple(input.config.code),
  );
}
