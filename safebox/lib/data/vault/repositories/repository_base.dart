import 'package:flutter/foundation.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';
import 'package:safebox/data/storage/storage_base.dart';
import 'package:safebox/data/sync/merge/items_merger.dart';
import 'package:safebox/data/vault/version_history_service.dart';

abstract class RepositoryBase<T extends StorableItem<T>>
    extends ChangeNotifier {
  final StorageBase<T> _storage;
  final VersionHistoryService<T> _history;

  List<T> _items = [];
  bool __isLoading = false;

  RepositoryBase({
    required StorageBase<T> storage,
    required VersionHistoryService<T> history,
  }) : _storage = storage,
       _history = history;

  List<T> get all => List.unmodifiable(_items);
  List<T> get active => _items.where((i) => !i.isDeleted).toList();
  bool get isLoading => __isLoading;
  set _isLoading(bool value) {
    if (__isLoading != value) {
      __isLoading = value;
      notifyListeners();
    }
  }

  VersionHistoryService<T> get history => _history;

  Future<void> _notifyAndSave() async {
    await _storage.save(_items);
    notifyListeners();
  }

  bool _addInternal(T item) {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index == -1) {
      _items.add(item);
    }
    return index == -1;
  }

  Future<void> init() async {
    _isLoading = true;
    _items = await _storage.load();
    _isLoading = false;
  }

  T? find(String id) {
    return _items.where((i) => i.id == id).firstOrNull;
  }

  Future<bool> add(T item) async {
    bool success = _addInternal(item);
    if (success) {
      await _notifyAndSave();
    }
    return success;
  }

  Future<void> addAll(Iterable<T> items) async {
    for (final item in items) {
      _addInternal(item);
    }
    await _notifyAndSave();
  }

  Future<void> replaceAll(Iterable<T> items) async {
    _items = items.toList();
    await _notifyAndSave();
  }

  Future<bool> update(T item, {bool trackHistory = true}) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      if (trackHistory) {
        _history.saveVersion(_items[index]);
      }
      _items[index] = item;
      await _notifyAndSave();
    }
    return index != -1;
  }

  Future<void> addOrUpdate(T item, {bool trackHistory = true}) async {
    final index = _items.indexWhere((e) => e.id == item.id);

    if (index != -1) {
      if (trackHistory) {
        _history.saveVersion(_items[index]);
      }
      _items[index] = item;
    } else {
      _items.add(item);
    }

    await _notifyAndSave();
  }

  Future<void> clear() async {
    _items.clear();
    await _history.clear();
    await _storage.clear();
    notifyListeners();
  }

  void tempHide(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void restoreItem(T item) {
    if (!_items.any((i) => i.id == item.id)) {
      _items.add(item);
      _items.sort((a, b) => a.lastUpdate.compareTo(b.lastUpdate));
      notifyListeners();
    }
  }

  Future<void> confirmDelete(T item) async {
    final now = DateTime.now().toUtc();

    final deleted = item.copyWith(deletedAt: now, updatedAt: now);
    await addOrUpdate(deleted);
  }

  Future<void> undoDeletion(T item) async {
    if (item.isDeleted) {
      final newItem = item.copyWith(
        deletedAt: null,
        nullAsValue: true,
        updatedAt: DateTime.now().toUtc(),
      );
      await update(newItem);
    }
  }

  Future<void> updateFromSync(List<T> remoteItems) async {
    ItemsMerger.sync(_items, remoteItems, _history);
    await _notifyAndSave();
  }
}
