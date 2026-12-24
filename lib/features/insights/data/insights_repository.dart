import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../admin/admin_controller.dart';
import '../../auth/auth_controller.dart';
import '../../auth/data/repositories.dart';
import 'insights_models.dart';

/// Where analytics and reports come from (Supabase; tests use a stand-in).
/// The server only answers an Admin or the Super Admin.
abstract class InsightsRepository {
  Future<Analytics> analytics(DayRange r);
  Future<ReportData> report(DayRange r);
  Future<ArchiveList> archives();
  Future<ReportData> archive(String id);
}

class SupabaseInsightsRepository implements InsightsRepository {
  SupabaseInsightsRepository(this._db);
  final SupabaseClient _db;

  Future<T> _rpc<T>(String name, [Map<String, dynamic>? p]) async {
    try {
      final j = await _db
          .rpc(name, params: p)
          .timeout(const Duration(seconds: 30));
      return j as T;
    } catch (e) {
      throw mapError(e);
    }
  }

  static Map<String, dynamic> _range(DayRange r) => {
    'p_from': isoDay(r.from),
    'p_to': isoDay(r.to),
  };

  @override
  Future<Analytics> analytics(DayRange r) async {
    // Future.wait passes the first error on as it is (a plain message).
    final [all, styles] = await Future.wait([
      _rpc<Object>('analytics_snapshot', _range(r)),
      _rpc<Object>('style_snapshot', _range(r)),
    ]);
    return Analytics.fromJson(
      all as Map<String, dynamic>,
      styles: styles as List<dynamic>,
    );
  }

  @override
  Future<ReportData> report(DayRange r) async =>
      ReportData.fromJson(await _rpc('report_snapshot', _range(r)));

  @override
  Future<ArchiveList> archives() async =>
      ArchiveList.fromJson(await _rpc('archive_list'));

  @override
  Future<ReportData> archive(String id) async =>
      ReportData.fromJson(await _rpc('archive_get', {'p_id': id}));
}

/// SECURITY (Ken's M4-09 rule): one repository per signed-in person; another
/// account on the same phone starts from nothing. Nothing is kept on the
/// phone.
final insightsRepositoryProvider = Provider<InsightsRepository>((ref) {
  ref.watch(signedInUserIdProvider);
  return SupabaseInsightsRepository(Supabase.instance.client);
});

/// Reads again when output, requests or employees change (real time).
void _live(Ref ref) =>
    ref.watch(adminControllerProvider.select((s) => (s.requests, s.employees)));

/// The person is part of every key, so a reload can never show the numbers
/// that were read for another account.
typedef PersonRange = ({String? userId, DayRange range});

final analyticsProvider = FutureProvider.autoDispose
    .family<Analytics, PersonRange>((ref, k) {
      _live(ref);
      return ref.watch(insightsRepositoryProvider).analytics(k.range);
    });

final reportProvider = FutureProvider.autoDispose
    .family<ReportData, PersonRange>((ref, k) {
      _live(ref);
      return ref.watch(insightsRepositoryProvider).report(k.range);
    });

final archivesProvider = FutureProvider.autoDispose
    .family<ArchiveList, String?>(
      (ref, userId) => ref.watch(insightsRepositoryProvider).archives(),
    );
