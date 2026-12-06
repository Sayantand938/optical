import '../../../core/core.dart';

/// How a prescription cell is picked and shown.
enum RxKind { power, axis, acuity, nearAcuity, addition }

/// One cell of an eye's grid.
enum RxField {
  sph(RxKind.power, 'SPH'),
  cyl(RxKind.power, 'CYL'),
  axis(RxKind.axis, 'AXIS'),
  va(RxKind.acuity, 'VA'),
  nearVa(RxKind.nearAcuity, 'VA'),
  addition(RxKind.addition, 'ADD'),
  clSph(RxKind.power, 'SPH'),
  clCyl(RxKind.power, 'CYL'),
  clAxis(RxKind.axis, 'AXIS'),
  clVa(RxKind.acuity, 'VA');

  const RxField(this.kind, this.label);
  final RxKind kind;
  final String label;
}

/// Distance acuities offered, best first.
const distanceAcuities = [
  '6/5',
  '6/6',
  '6/9',
  '6/12',
  '6/18',
  '6/24',
  '6/36',
  '6/60',
  'CF',
];

/// Near acuities offered, best first.
const nearAcuities = ['N5', 'N6', 'N8', 'N10', 'N12', 'N18', 'N24', 'N36'];

/// A power in hundredths of a dioptre as people write it: `+1.25`, `-2.50`,
/// `0.00`.
String formatPower(int hundredths) {
  final abs = hundredths.abs();
  final text = '${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
  return hundredths > 0
      ? '+$text'
      : hundredths < 0
      ? '-$text'
      : text;
}

/// Whole degrees, e.g. `90`.
String formatAxis(int degrees) => '$degrees';

/// Tenths of a millimetre: `63` or `31.5`.
String formatPd(int tenths) =>
    tenths % 10 == 0 ? '${tenths ~/ 10}' : (tenths / 10).toStringAsFixed(1);

/// One eye: distance, near (acuity only; the rest follows from the
/// addition), and contact lens.
class EyePrescription {
  const EyePrescription({
    this.sph,
    this.cyl,
    this.axis,
    this.va,
    this.nearVa,
    this.addition,
    this.clSph,
    this.clCyl,
    this.clAxis,
    this.clVa,
  });

  /// Hundredths of a dioptre.
  final int? sph;
  final int? cyl;

  /// Degrees.
  final int? axis;
  final String? va;
  final String? nearVa;

  /// Hundredths of a dioptre, added to the distance sphere for near.
  final int? addition;
  final int? clSph;
  final int? clCyl;
  final int? clAxis;
  final String? clVa;

  /// Near sphere: distance + addition. Null until both are known.
  int? get nearSph => sph == null || addition == null ? null : sph! + addition!;

  /// Near cylinder and axis are the distance ones once there is an addition.
  int? get nearCyl => addition == null ? null : cyl;
  int? get nearAxis => addition == null ? null : axis;

  bool get isEmpty => RxField.values.every((f) => this[f] == null);

  /// The value of [field]: an `int` or a `String`, or null.
  Object? operator [](RxField field) => switch (field) {
    RxField.sph => sph,
    RxField.cyl => cyl,
    RxField.axis => axis,
    RxField.va => va,
    RxField.nearVa => nearVa,
    RxField.addition => addition,
    RxField.clSph => clSph,
    RxField.clCyl => clCyl,
    RxField.clAxis => clAxis,
    RxField.clVa => clVa,
  };

  /// A copy with [field] set to [value] (null clears it).
  EyePrescription set(RxField field, Object? value) {
    int? n(RxField f) => f == field ? value as int? : this[f] as int?;
    String? t(RxField f) => f == field ? value as String? : this[f] as String?;
    return EyePrescription(
      sph: n(RxField.sph),
      cyl: n(RxField.cyl),
      axis: n(RxField.axis),
      va: t(RxField.va),
      nearVa: t(RxField.nearVa),
      addition: n(RxField.addition),
      clSph: n(RxField.clSph),
      clCyl: n(RxField.clCyl),
      clAxis: n(RxField.clAxis),
      clVa: t(RxField.clVa),
    );
  }

  /// How [field] reads in a cell, or null when empty.
  String? text(RxField field) {
    final v = this[field];
    if (v == null) return null;
    return switch (field.kind) {
      RxKind.power || RxKind.addition => formatPower(v as int),
      RxKind.axis => formatAxis(v as int),
      RxKind.acuity || RxKind.nearAcuity => v as String,
    };
  }

  Map<String, Object?> toJson() => {
    for (final f in RxField.values)
      if (this[f] != null) f.name: this[f],
  };

  static EyePrescription fromJson(Map<String, Object?> json) {
    var eye = const EyePrescription();
    for (final f in RxField.values) {
      final v = json[f.name];
      if (v == null) continue;
      eye = eye.set(f, switch (f.kind) {
        RxKind.acuity || RxKind.nearAcuity => v as String,
        _ => v as int,
      });
    }
    return eye;
  }

  @override
  bool operator ==(Object other) =>
      other is EyePrescription &&
      RxField.values.every((f) => this[f] == other[f]);

  @override
  int get hashCode => Object.hashAll(RxField.values.map((f) => this[f]));
}

/// The eye test for one order. A prescription with nothing filled in
/// ([isEmpty]) is never saved.
class Prescription {
  const Prescription({
    required this.date,
    this.right = const EyePrescription(),
    this.left = const EyePrescription(),
    this.pdRight,
    this.pdLeft,
    this.pdTotal,
    this.medicine = '',
    this.notes = '',
  });

  /// Nothing filled in, dated [date].
  const Prescription.blank(this.date)
    : right = const EyePrescription(),
      left = const EyePrescription(),
      pdRight = null,
      pdLeft = null,
      pdTotal = null,
      medicine = '',
      notes = '';

  final DateTime date;
  final EyePrescription right;
  final EyePrescription left;

  /// Tenths of a millimetre.
  final int? pdRight;
  final int? pdLeft;
  final int? pdTotal;
  final String medicine;
  final String notes;

  /// The total PD: both eyes added up when both are set, else the total that
  /// was picked.
  int? get pdTotalShown =>
      pdRight != null && pdLeft != null ? pdRight! + pdLeft! : pdTotal;

  /// Whether the total is worked out from the eyes (so it is not picked).
  bool get pdTotalDerived => pdRight != null && pdLeft != null;

  bool get isEmpty =>
      right.isEmpty &&
      left.isEmpty &&
      pdRight == null &&
      pdLeft == null &&
      pdTotal == null &&
      medicine.trim().isEmpty &&
      notes.trim().isEmpty;

  Prescription copyWith({
    DateTime? date,
    EyePrescription? right,
    EyePrescription? left,
    int? Function()? pdRight,
    int? Function()? pdLeft,
    int? Function()? pdTotal,
    String? medicine,
    String? notes,
  }) => Prescription(
    date: date ?? this.date,
    right: right ?? this.right,
    left: left ?? this.left,
    pdRight: pdRight != null ? pdRight() : this.pdRight,
    pdLeft: pdLeft != null ? pdLeft() : this.pdLeft,
    pdTotal: pdTotal != null ? pdTotal() : this.pdTotal,
    medicine: medicine ?? this.medicine,
    notes: notes ?? this.notes,
  );

  /// What gets stored: dates without a time, the total filled in from the
  /// eyes, and text trimmed.
  Prescription normalized() => Prescription(
    date: dateOnly(date),
    right: right,
    left: left,
    pdRight: pdRight,
    pdLeft: pdLeft,
    pdTotal: pdTotalShown,
    medicine: medicine.trim(),
    notes: notes.trim(),
  );

  /// One line for tiles: the distance spheres, or null with none.
  String? get brief {
    final parts = [
      if (right.sph != null) 'R ${formatPower(right.sph!)}',
      if (left.sph != null) 'L ${formatPower(left.sph!)}',
    ];
    return parts.isEmpty ? null : parts.join('   ');
  }

  Map<String, Object?> toJson() => {
    'date': dateOnly(date).toIso8601String(),
    'right': right.toJson(),
    'left': left.toJson(),
    'pdRight': pdRight,
    'pdLeft': pdLeft,
    'pdTotal': pdTotal,
    'medicine': medicine,
    'notes': notes,
  };

  static Prescription fromJson(Map<String, Object?> json) => Prescription(
    date: DateTime.parse(json['date'] as String),
    right: EyePrescription.fromJson(
      (json['right'] as Map).cast<String, Object?>(),
    ),
    left: EyePrescription.fromJson(
      (json['left'] as Map).cast<String, Object?>(),
    ),
    pdRight: json['pdRight'] as int?,
    pdLeft: json['pdLeft'] as int?,
    pdTotal: json['pdTotal'] as int?,
    medicine: json['medicine'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
  );
}
