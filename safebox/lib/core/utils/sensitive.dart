class Sensitive<T> {
  final T _value;

  const Sensitive(this._value);

  T get value => _value;

  @override
  String toString() => 'Sensitive(***)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sensitive<T> && other._value == _value);

  @override
  int get hashCode => Object.hash(runtimeType, _value);
}
