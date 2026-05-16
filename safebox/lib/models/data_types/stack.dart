class Stack<T> {
  final List<T> _storage = [];

  /// Add an element to the top of the stack
  void push(T element) => _storage.add(element);

  /// Remove and return the top element. Throws an error if empty.
  T pop() {
    if (isEmpty) throw StateError('Cannot pop from an empty stack');
    return _storage.removeLast();
  }

  /// Look at the top element without removing it
  T get peek {
    if (isEmpty) throw StateError('Stack is empty');
    return _storage.last;
  }

  bool get isEmpty => _storage.isEmpty;
  bool get isNotEmpty => _storage.isNotEmpty;
  int get length => _storage.length;

  @override
  String toString() => 'Stack: ${_storage.reversed.toList()}';
}