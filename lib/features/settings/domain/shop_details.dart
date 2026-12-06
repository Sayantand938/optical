import '../../../core/core.dart';

/// Who the shop is: shown to staff in Settings, and the place to take them
/// from when something printed needs the shop's name and address. Every field
/// is optional text; a blank one is simply not set.
class ShopDetails {
  const ShopDetails({
    this.name = '',
    this.description = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.gstin = '',
  });

  final String name;
  final String description;
  final String phone;
  final String email;
  final String address;

  /// Tax registration number, upper case.
  final String gstin;

  bool get isEmpty =>
      name.isEmpty &&
      description.isEmpty &&
      phone.isEmpty &&
      email.isEmpty &&
      address.isEmpty &&
      gstin.isEmpty;

  /// The name to show people: the shop's own, or the app's if none is set.
  String get displayName => name.isEmpty ? AppConfig.name : name;

  /// Trims every field and upper-cases the GSTIN.
  ShopDetails tidy() => ShopDetails(
    name: name.trim(),
    description: description.trim(),
    phone: phone.trim(),
    email: email.trim(),
    address: address.trim(),
    gstin: gstin.trim().toUpperCase(),
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'description': description,
    'phone': phone,
    'email': email,
    'address': address,
    'gstin': gstin,
  };

  /// Missing or mistyped fields are left blank rather than failing.
  factory ShopDetails.fromJson(Map<String, Object?> json) {
    String text(String key) => json[key] is String ? json[key] as String : '';
    return ShopDetails(
      name: text('name'),
      description: text('description'),
      phone: text('phone'),
      email: text('email'),
      address: text('address'),
      gstin: text('gstin'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ShopDetails &&
      other.name == name &&
      other.description == description &&
      other.phone == phone &&
      other.email == email &&
      other.address == address &&
      other.gstin == gstin;

  @override
  int get hashCode =>
      Object.hash(name, description, phone, email, address, gstin);
}
