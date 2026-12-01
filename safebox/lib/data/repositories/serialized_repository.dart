/// Сериализация мутаций: защита от interleaved read-modify-write.
mixin SerializedRepository {
  Future<void> _queue = Future.value();

  Future<void> serialized(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    // Ошибка не должна ломать очередь — она уходит только вызывающему.
    _queue = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }
}
