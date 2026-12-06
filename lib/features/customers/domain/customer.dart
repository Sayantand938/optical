import '../../../core/core.dart';
import '../../people/people.dart';

class Customer extends Person {
  const Customer({
    required super.id,
    required super.salutation,
    required super.fullName,
    required super.phone1,
    super.phone2,
    super.address,
    super.gender,
    required this.ageGroup,
  });

  final AgeGroup ageGroup;

  @override
  List<Object?> get props => [...super.props, ageGroup];
}
