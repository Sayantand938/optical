/// A rule violation that is safe to show to the user as-is.
class DomainException implements Exception {
  const DomainException(this.message);
  final String message;

  @override
  String toString() => message;
}
