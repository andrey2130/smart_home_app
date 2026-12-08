import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Статичні перевірки архітектурних обмежень Лаб. №6.
List<File> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .toList();

// StatefulWidget дозволено лише заради TextEditingController.
const Set<String> _allowedStateful = {
  'lib/ui/screens/login_screen.dart',
  'lib/ui/screens/registration_screen.dart',
  'lib/ui/widgets/device_form_sheet.dart',
  'lib/ui/widgets/edit_profile_sheet.dart',
};

void main() {
  test('no file is longer than 150 lines', () {
    for (final file in [..._dartFiles('lib'), ..._dartFiles('test')]) {
      final lines = file.readAsLinesSync().length;
      expect(lines, lessThanOrEqualTo(150), reason: file.path);
    }
  });

  test('UI does not know about data layer, repositories or services', () {
    final forbidden = RegExp(
      'smart_home_app/(data/|domain/repositories/|domain/services/)',
    );
    for (final file in _dartFiles('lib/ui')) {
      expect(
        forbidden.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('StatefulWidget only for TextEditingController, no setState', () {
    for (final file in _dartFiles('lib/ui')) {
      final source = file.readAsStringSync();
      expect(source.contains('setState('), isFalse, reason: file.path);
      if (!source.contains('extends StatefulWidget')) continue;
      expect(_allowedStateful, contains(file.path), reason: file.path);
      expect(source, contains('TextEditingController'), reason: file.path);
    }
  });

  test('repositories are created only in the DI module', () {
    final constructor = RegExp(
      r'(Remote\w*Repository|CachedDeviceRepository|Firestore'
      r'Api|FirebaseAuthApi)\(',
    );
    for (final file in _dartFiles('lib')) {
      if (file.path.startsWith('lib/di/')) continue;
      if (file.path.startsWith('lib/data/')) continue;
      expect(
        constructor.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('MethodChannel lives only in the plugin, not in the app', () {
    for (final file in _dartFiles('lib')) {
      final source = file.readAsStringSync();
      expect(source.contains('MethodChannel('), isFalse, reason: file.path);
      if (source.contains('package:flashlight_plugin/')) {
        expect(file.path, startsWith('lib/data/'), reason: file.path);
      }
    }
  });
}
