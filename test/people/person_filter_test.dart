import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/people/people.dart';

Customer c(String id, AgeGroup age, Gender? gender) => Customer(
  id: id,
  salutation: Salutation.mr,
  fullName: id,
  phone1: '9000000000',
  ageGroup: age,
  gender: gender,
);

void main() {
  final people = [
    c('a', AgeGroup.adult, Gender.male),
    c('b', AgeGroup.adult, Gender.female),
    c('c', AgeGroup.senior, Gender.female),
    c('d', AgeGroup.senior, null),
  ];
  String detail(Customer p) => p.ageGroup.label;
  List<String> ids(PersonFilter f) => [
    for (final p in f.apply(people, detail)) p.id,
  ];

  test('no filter keeps everyone', () {
    const f = PersonFilter();
    expect(f.active, isFalse);
    expect(ids(f), ['a', 'b', 'c', 'd']);
  });

  test('detail and gender filters narrow the list, and combine', () {
    final adult = const PersonFilter().withDetail(AgeGroup.adult.label);
    expect(ids(adult), ['a', 'b']);
    expect(ids(const PersonFilter().withGender(Gender.female)), ['b', 'c']);
    final both = adult.withGender(Gender.female);
    expect(ids(both), ['b']);
    expect(both.count, 2);
    expect(ids(both.withDetail(null).withGender(null)), ['a', 'b', 'c', 'd']);
  });
}
