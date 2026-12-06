import '../../../core/core.dart';

/// What customers and consultants have in common: a named person with phone
/// numbers. Each adds one field of its own (age group, role).
abstract class Person with ValueEquality {
  const Person({
    required this.id,
    required this.salutation,
    required this.fullName,
    required this.phone1,
    this.phone2,
    this.address,
    this.gender,
  });

  final String id;
  final Salutation salutation;
  final String fullName;
  final String phone1;
  final String? phone2;
  final String? address;
  final Gender? gender;

  String get displayName => '${salutation.label} $fullName';

  @override
  List<Object?> get props => [
    id,
    salutation,
    fullName,
    phone1,
    phone2,
    address,
    gender,
  ];
}
