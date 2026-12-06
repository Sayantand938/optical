/// Value equality from a list of fields. A class that mixes this in lists the
/// fields that make two instances the same in [props]; `==` and `hashCode`
/// follow. Streams of equal data then don't rebuild the widgets watching them.
mixin ValueEquality {
  List<Object?> get props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is ValueEquality &&
          _same(props, other.props);

  @override
  int get hashCode => Object.hashAll(props);

  static bool _same(List<Object?> a, List<Object?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i], y = b[i];
      if (x is List && y is List) {
        if (!_same(x, y)) return false;
      } else if (x != y) {
        return false;
      }
    }
    return true;
  }
}
