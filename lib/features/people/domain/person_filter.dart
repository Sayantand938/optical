import '../../../core/core.dart';
import 'person.dart';

/// The filters on the customers and consultants lists: the one field each
/// kind adds (age group or role, matched by its label) and gender. Each
/// filter is off when null; both on means a person must match both.
class PersonFilter {
  const PersonFilter({this.detail, this.gender});

  final String? detail;
  final Gender? gender;

  bool get active => detail != null || gender != null;

  /// How many filters are on, for a badge.
  int get count => (detail != null ? 1 : 0) + (gender != null ? 1 : 0);

  PersonFilter withDetail(String? v) => PersonFilter(detail: v, gender: gender);
  PersonFilter withGender(Gender? v) => PersonFilter(detail: detail, gender: v);

  /// [people] kept by this filter; [detailOf] gives a person's detail label.
  List<T> apply<T extends Person>(
    List<T> people,
    String Function(T person) detailOf,
  ) => active
      ? [
          for (final p in people)
            if ((detail == null || detailOf(p) == detail) &&
                (gender == null || p.gender == gender))
              p,
        ]
      : people;
}
