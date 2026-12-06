import '../../../core/core.dart';
import '../../people/people.dart';

class Consultant extends Person {
  const Consultant({
    required super.id,
    required super.salutation,
    required super.fullName,
    required super.phone1,
    super.phone2,
    super.address,
    super.gender,
    required this.role,
  });

  final ConsultantRole role;

  @override
  List<Object?> get props => [...super.props, role];
}
