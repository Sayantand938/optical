/// Fixed dropdown lists. Stored in the database as the enum `name` (text key).
library;

enum UserRole {
  owner('Owner'),
  staff('Staff');

  const UserRole(this.label);
  final String label;
}

enum Salutation {
  mr('Mr'),
  mrs('Mrs'),
  ms('Ms'),
  miss('Miss'),
  master('Master'),
  dr('Dr');

  const Salutation(this.label);
  final String label;
}

enum Gender {
  male('Male'),
  female('Female'),
  other('Other');

  const Gender(this.label);
  final String label;
}

enum AgeGroup {
  child('Child (0–12)'),
  teen('Teen (13–19)'),
  adult('Adult (20–39)'),
  middleAged('Middle-aged (40–59)'),
  senior('Senior (60+)');

  const AgeGroup(this.label);
  final String label;
}

enum ConsultantRole {
  optometrist('Optometrist'),
  ophthalmologist('Ophthalmologist');

  const ConsultantRole(this.label);
  final String label;
}

enum PaymentMethod {
  cash('Cash'),
  upi('UPI'),
  card('Card'),
  bankTransfer('Bank Transfer');

  const PaymentMethod(this.label);
  final String label;
}

enum OrderStatus {
  ordered('Ordered'),
  inLab('In Lab/Fitting'),
  ready('Ready'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.label);
  final String label;

  /// The statuses that no longer block archiving of a customer or consultant.
  static const closed = [delivered, cancelled];

  /// Delivered and Cancelled orders no longer block archiving of their
  /// customer or consultant.
  bool get isClosed => this == delivered || this == cancelled;
}
