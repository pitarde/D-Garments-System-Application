import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';

/// Ken's M4-10 note (2026-12-21): a red count on every tab – the number of
/// new things on that tab since the person last opened it. Opening the tab
/// clears it. Counts come from the server (my_badges / mark_seen), so they
/// are the same on every phone and belong to one person only.
///
/// Tab names: employee `record`, `output`, `history`, `profile`;
/// admin (Dina) `home`, `requests`, `employees`, `profile`.
abstract class BadgeRepository {
  Future<Map<String, int>> load();
  Future<void> markSeen(String page);
}

class SupabaseBadgeRepository implements BadgeRepository {
  SupabaseBadgeRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<Map<String, int>> load() async {
    final j = await _db.rpc('my_badges').timeout(const Duration(seconds: 15));
    return {
      for (final MapEntry(:key, :value) in (j as Map).entries)
        key as String: (value as num).toInt(),
    };
  }

  @override
  Future<void> markSeen(String page) => _db
      .rpc('mark_seen', params: {'p_page': page})
      .timeout(const Duration(seconds: 15));
}

/// In-memory counts for tests (and sample data).
class SampleBadgeRepository implements BadgeRepository {
  final counts = <String, int>{};
  final seen = <String>[];

  @override
  Future<Map<String, int>> load() async => {...counts};

  @override
  Future<void> markSeen(String page) async {
    seen.add(page);
    counts[page] = 0;
  }
}

/// One repository per signed-in person (Ken's M4-09 security rule).
final badgeRepositoryProvider = Provider<BadgeRepository>((ref) {
  ref.watch(signedInUserIdProvider);
  return SupabaseBadgeRepository(Supabase.instance.client);
});

final badgesProvider = NotifierProvider<BadgesController, Map<String, int>>(
  BadgesController.new,
);

class BadgesController extends Notifier<Map<String, int>> {
  late BadgeRepository _repo;
  int _gen = 0;

  /// The tab on screen: its count is cleared as soon as it would show.
  String? _current;

  /// The generation whose read is running (-1 = none).
  int _loading = -1;
  bool _again = false;

  @override
  Map<String, int> build() {
    // Another account on this phone starts from nothing (M4-09).
    ref.watch(signedInUserIdProvider);
    _repo = ref.watch(badgeRepositoryProvider);
    _gen++;
    _current = null;
    Future.microtask(refresh);
    return const {};
  }

  int count(String page) => state[page] ?? 0;

  /// The person opened [page]: it is seen now (its count goes to 0).
  Future<void> open(String page) async {
    _current = page;
    if ((state[page] ?? 0) > 0) state = {...state, page: 0};
    final gen = _gen;
    try {
      await _repo.markSeen(page);
    } catch (_) {
      // Offline: marked next time; the count is already hidden here.
    }
    if (gen != _gen) return;
  }

  /// A tab without counts (Analytics) is on screen: nothing new on the other
  /// tabs counts as seen.
  void leave() => _current = null;

  /// Reads the counts again (after any change arrives). Calls that come in
  /// while one is running are grouped into one more read.
  Future<void> refresh() async {
    final gen = _gen;
    if (_loading == gen) {
      _again = true;
      return;
    }
    _loading = gen;
    try {
      do {
        _again = false;
        final counts = await _repo.load();
        if (gen != _gen) return;
        final current = _current;
        if (current != null && (counts[current] ?? 0) > 0) {
          // New things on the tab that is open: the person sees them now.
          counts[current] = 0;
          _repo.markSeen(current).ignore();
        }
        state = counts;
      } while (_again && gen == _gen);
    } catch (_) {
      // Offline: keep the last counts.
    } finally {
      if (_loading == gen) _loading = -1;
    }
  }
}
