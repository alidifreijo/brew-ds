import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Load real fonts before any test, so golden images show real text and icons
/// instead of the grey boxes Flutter draws by default in tests.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('packages/brew_ui/Inter', [
    'fonts/Inter-Regular.otf',
    'fonts/Inter-Medium.otf',
  ]);

  // Material icons ship with the Flutter SDK: <flutter>/bin/cache/artifacts/material_fonts.
  final exe = Platform.resolvedExecutable;
  final cache = exe.substring(
    0,
    exe.indexOf('${Platform.pathSeparator}cache${Platform.pathSeparator}') + 6,
  );
  final icons =
      '$cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts${Platform.pathSeparator}MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);

  await testMain();
}
