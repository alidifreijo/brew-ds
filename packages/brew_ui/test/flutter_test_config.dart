import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Load the real Inter font before any test, so golden images show real text
/// instead of the grey boxes Flutter uses by default in tests.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final loader = FontLoader('packages/brew_ui/Inter');
  for (final file in ['fonts/Inter-Regular.otf', 'fonts/Inter-Medium.otf']) {
    loader.addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())));
  }
  await loader.load();
  await testMain();
}
