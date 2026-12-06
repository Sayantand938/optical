import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../domain/prescription.dart';

/// Row <-> domain mapping shared by the prescription and order repositories.

String? _blankToNull(String s) => s.trim().isEmpty ? null : s.trim();

Prescription toPrescription(PrescriptionRow r) => Prescription(
  date: r.prescribedOn,
  right: EyePrescription(
    sph: r.rightSph,
    cyl: r.rightCyl,
    axis: r.rightAxis,
    va: r.rightVa,
    nearVa: r.rightNearVa,
    addition: r.rightAddition,
    clSph: r.rightClSph,
    clCyl: r.rightClCyl,
    clAxis: r.rightClAxis,
    clVa: r.rightClVa,
  ),
  left: EyePrescription(
    sph: r.leftSph,
    cyl: r.leftCyl,
    axis: r.leftAxis,
    va: r.leftVa,
    nearVa: r.leftNearVa,
    addition: r.leftAddition,
    clSph: r.leftClSph,
    clCyl: r.leftClCyl,
    clAxis: r.leftClAxis,
    clVa: r.leftClVa,
  ),
  pdRight: r.pdRight,
  pdLeft: r.pdLeft,
  pdTotal: r.pdTotal,
  medicine: r.medicine ?? '',
  notes: r.notes ?? '',
);

/// The columns of [p] (normalised first), for an insert or an update.
PrescriptionsCompanion prescriptionValues(Prescription p) {
  final n = p.normalized();
  final r = n.right;
  final l = n.left;
  return PrescriptionsCompanion(
    prescribedOn: Value(n.date),
    rightSph: Value(r.sph),
    rightCyl: Value(r.cyl),
    rightAxis: Value(r.axis),
    rightVa: Value(r.va),
    rightNearVa: Value(r.nearVa),
    rightAddition: Value(r.addition),
    rightClSph: Value(r.clSph),
    rightClCyl: Value(r.clCyl),
    rightClAxis: Value(r.clAxis),
    rightClVa: Value(r.clVa),
    leftSph: Value(l.sph),
    leftCyl: Value(l.cyl),
    leftAxis: Value(l.axis),
    leftVa: Value(l.va),
    leftNearVa: Value(l.nearVa),
    leftAddition: Value(l.addition),
    leftClSph: Value(l.clSph),
    leftClCyl: Value(l.clCyl),
    leftClAxis: Value(l.clAxis),
    leftClVa: Value(l.clVa),
    pdRight: Value(n.pdRight),
    pdLeft: Value(n.pdLeft),
    pdTotal: Value(n.pdTotal),
    medicine: Value(_blankToNull(n.medicine)),
    notes: Value(_blankToNull(n.notes)),
  );
}
