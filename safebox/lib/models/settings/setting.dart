// ignore_for_file: unnecessary_this

import 'package:flutter/foundation.dart';

final class Setting<T extends Object> extends ChangeNotifier {
  final String _key;
  final Future<T?> Function(String key) _getFn;
  final Future<void> Function(String key, T value) _setFn;
  final T _defaultValue;

  Setting({
    required String key,
    required Future<T?> Function(String key) getFn,
    required Future<void> Function(String key, T value) setFn,
    required T defaultValue,
  }) : _key = key,
       _getFn = getFn,
       _setFn = setFn,
       _defaultValue = defaultValue;

  late T _cachedValue = _defaultValue;
  bool _isChanged = false;

  Future<void> reCache() {
    _isChanged = true;
    return get();
  }

  T get cached => _cachedValue;

  Future<T> get() async {
    if (_isChanged) {
      _isChanged = false;
      _cachedValue = await _getFn(_key) ?? _defaultValue;
    }
    return _cachedValue;
  }

  Future<void> set(T value, {bool updateCache = true}) {
    _isChanged = !updateCache;
    final setFuture = _setFn(_key, value);
    if (updateCache) {
      return setFuture.then((_) => _cachedValue = value).then((_) => notifyListeners());
    } else {
      return setFuture.then((_) => notifyListeners());
    }
  }

  Future<void> clear() => set(_defaultValue);

  @override
  int get hashCode => this._key.hashCode;

  @override
  bool operator ==(Object other){
    if (other is Setting) {
      return other._key == this._key;
    }
    return false;
  }
}
