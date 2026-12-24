import 'package:flutter/foundation.dart';

import '../repositories/preferences_repository.dart';
import '../utils/app_constants.dart';

class SavedProducts extends ChangeNotifier {
  SavedProducts(this._preferences) {
    for (final entry in _preferences.readStringList(AppConstants.bagKey)) {
      final parts = entry.split(AppConstants.bagEntrySeparator);
      if (parts.length != 2) continue;
      final id = int.tryParse(parts.first);
      final quantity = int.tryParse(parts.last);
      if (id != null && quantity != null && quantity > 0) {
        _bag[id] = quantity;
      }
    }
    _favourites.addAll(
      _preferences
          .readStringList(AppConstants.favouritesKey)
          .map(int.tryParse)
          .whereType<int>(),
    );
  }

  final PreferencesRepository _preferences;
  final _bag = <int, int>{};
  final _favourites = <int>{};

  Iterable<int> get bagProductIds => _bag.keys;

  int quantity(int id) => _bag[id] ?? 0;
  int get itemCount => _bag.values.fold(0, (sum, quantity) => sum + quantity);
  bool isFavourite(int id) => _favourites.contains(id);

  Future<bool> setQuantity(int id, int quantity) {
    if (quantity <= 0) {
      _bag.remove(id);
    } else {
      _bag[id] = quantity;
    }
    notifyListeners();
    return _preferences.writeStringList(AppConstants.bagKey, [
      for (final entry in _bag.entries)
        '${entry.key}${AppConstants.bagEntrySeparator}${entry.value}',
    ]);
  }

  Future<bool> toggleFavourite(int id) {
    if (!_favourites.remove(id)) _favourites.add(id);
    notifyListeners();
    return _preferences.writeStringList(AppConstants.favouritesKey, [
      for (final id in _favourites) '$id',
    ]);
  }
}
