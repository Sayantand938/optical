import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../domain/consultant.dart';

final consultantsProvider = StreamProvider.autoDispose
    .family<List<Consultant>, String>(
      (ref, query) =>
          ref.watch(consultantRepositoryProvider).watchAll(query: query),
    );

/// How many orders each consultant has, for the consultants table.
final consultantOrderCountsProvider =
    StreamProvider.autoDispose<Map<String, int>>(
      (ref) => ref.watch(consultantRepositoryProvider).watchOrderCounts(),
    );

final consultantByIdProvider = StreamProvider.autoDispose
    .family<Consultant?, String>(
      (ref, id) => ref.watch(consultantRepositoryProvider).watchById(id),
    );
