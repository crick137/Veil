import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:path/path.dart' as p;
import 'package:setup_hooks/setup_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.config.buildCodeAssets &&
        input.config.code.targetOS == OS.windows &&
        input.config.code.targetArchitecture == Architecture.x64) {
      final rootDir = p.normalize(p.join(p.fromUri(input.packageRoot), '..', '..'));
      final prebuiltDir = p.join(rootDir, 'libclash', 'windows-x64', 'prebuilt');
      final manifest = File(p.join(prebuiltDir, 'manifest.json'));
      final current = File(p.join(rootDir, 'libclash', 'windows-x64', 'current'));
      if (manifest.existsSync()) {
        if (!current.existsSync() || current.readAsStringSync().trim() != 'prebuilt') {
          await current.writeAsString('prebuilt\n');
        }
        output.dependencies.addAll([
          manifest.uri,
          current.uri,
          Directory(prebuiltDir).uri,
        ]);
        return;
      }
    }
    await const CoreBuilder().run(input: input, output: output);
  });
}
