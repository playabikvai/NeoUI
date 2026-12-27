// The glass engine (adapted from Liquidum, MIT) ships its shaders inside
// neoui: every shader it loads is declared in neoui's pubspec, exists on
// disk, and loads under the package's own asset key.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/src/engine/shader_program.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every engine shader is declared in the pubspec and on disk', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final name in ShaderProgram.names) {
      expect(pubspec, contains('- shaders/$name'), reason: name);
      expect(File('shaders/$name').existsSync(), isTrue, reason: name);
    }
  });

  test('neoui depends on no separate liquidum package', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('liquidum:')));
  });

  test('the shaders load', () async {
    for (final name in ShaderProgram.names) {
      await ShaderProgram(name).load();
      expect(ShaderProgram(name).program, isNotNull, reason: name);
    }
  });
}
