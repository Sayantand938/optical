import 'package:drift/drift.dart';

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../../people/data/drift_person_repository.dart';
import '../domain/consultant.dart';
import '../domain/consultant_repository.dart';

class DriftConsultantRepository
    extends DriftPersonRepository<Consultant, $ConsultantsTable, ConsultantRow>
    implements ConsultantRepository {
  DriftConsultantRepository(super.db, {super.clock});

  @override
  TableInfo<$ConsultantsTable, ConsultantRow> get table => db.consultants;

  @override
  String get orderColumnName => 'consultant_id';

  @override
  String get noun => 'consultant';

  @override
  GeneratedColumn<String> Function($OrdersTable o) get orderColumn =>
      (o) => o.consultantId;

  @override
  Consultant toEntity(ConsultantRow r) => Consultant(
    id: r.id,
    salutation: r.salutation,
    fullName: r.fullName,
    phone1: r.phone1,
    phone2: r.phone2,
    address: r.address,
    gender: r.gender,
    role: r.role,
  );

  @override
  Insertable<ConsultantRow> upsertCompanion(Consultant c, DateTime at) =>
      ConsultantsCompanion(
        id: Value(c.id),
        salutation: Value(c.salutation),
        fullName: Value(c.fullName.trim()),
        phone1: Value(c.phone1.trim()),
        phone2: Value(blankToNull(c.phone2)),
        address: Value(blankToNull(c.address)),
        gender: Value(c.gender),
        role: Value(c.role),
        updatedAt: Value(at),
      );

  @override
  Insertable<ConsultantRow> archivedCompanion(DateTime at) =>
      ConsultantsCompanion(deletedAt: Value(at), updatedAt: Value(at));
}
