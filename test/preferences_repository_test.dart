import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/repositories/preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PreferencesFake extends Fake implements SharedPreferences {
  final writes = <String>[];
  final firstWrite = Completer<bool>();

  @override
  Future<bool> setString(String key, String value) {
    writes.add('$key=$value');
    return firstWrite.future;
  }

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    writes.add('$key=${value.join(',')}');
    return true;
  }
}

void main() {
  test(
    'writes preferences in order and continues after plugin failure',
    () async {
      final preferences = _PreferencesFake();
      final repository = PreferencesRepository(preferences);
      final appearance = repository.writeString('appearance', 'dark');
      final bag = repository.writeStringList('bag', ['12:1']);
      await Future<void>.delayed(Duration.zero);
      expect(preferences.writes, ['appearance=dark']);

      preferences.firstWrite.completeError(MissingPluginException());
      expect(await appearance, isFalse);
      expect(await bag, isTrue);
      expect(preferences.writes, ['appearance=dark', 'bag=12:1']);
    },
  );
}
