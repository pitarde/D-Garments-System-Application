// Styles and operations that were switched off or deleted while there is
// still work with them (Ken, 2026-12-26). The real repositories, with a
// pretend server.
import 'package:d_garments_app/features/admin/admin_controller.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin_test.dart' as a;
import 'audit_fixes_test.dart' show server;
import 'output_test.dart' as o;

class _Employee extends SupabaseOutputRepository {
  _Employee(super.db, super.prefs, super.owner);
  @override
  void Function() listen(void Function() onChange) => () {};
}

class _Dina extends SupabaseAdminRepository {
  _Dina(super.db, super.owner);
  @override
  void Function() listen(void Function() onChange) => () {};
}

Map<String, dynamic> op(String id, String name, [num? rate = 2]) => {
  'style': 'Polo Straight',
  'operation_id': id,
  'operation': name,
  'rate': rate,
};

Map<String, dynamic> line(String id, String opId, String name, int pieces) => {
  ...op(opId, name),
  'id': id,
  'pieces': pieces,
  'removed': false,
};

Map<String, dynamic> day(
  String id,
  String date,
  String status,
  List<Object> lines,
) => {
  'id': id,
  'work_date': date,
  'session_no': 1,
  'status': status,
  'time_in': '${date}T00:00:00Z',
  'lines': lines,
};

void main() {
  group('Employee, today still recording', () {
    late List<Map<String, dynamic>> sent;
    Future<OutputController> open() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      sent = [];
      final date =
          '${o.now.year}-${'${o.now.month}'.padLeft(2, '0')}-'
          '${'${o.now.day}'.padLeft(2, '0')}';
      final db = server((path, body) {
        if (path == 'save_line') sent.add(body);
        if (path != 'employee_snapshot') return null;
        return {
          'today': date,
          'catalog': [op('new-trim', 'Trim', 9), op('hem', 'Hemming')],
          'requests': <Object>[],
          'notices': <Object>[],
          'days': [
            day('d1', date, 'recording', [
              line('l1', 'off-pocket', 'Pocket', 100),
              line('l2', 'old-trim', 'Trim', 40),
            ]),
          ],
        };
      });
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => o.now),
          outputRepositoryProvider.overrideWith(
            (ref) => _Employee(db, prefs, 'me'),
          ),
          authControllerProvider.overrideWith(() => o.SignedInAs(o.maria)),
        ],
      );
      addTearDown(c.dispose);
      final ctrl = c.read(outputControllerProvider.notifier);
      await ctrl.refresh();
      expect(c.read(outputControllerProvider).today.entries, hasLength(2));
      expect(
        c
            .read(outputControllerProvider)
            .pickable
            .operationsFor('Polo Straight'),
        ['Hemming', 'Trim'],
      );
      return ctrl;
    }

    test(
      'A line of a switched-off operation: the pieces can be corrected',
      () async {
        final ctrl = await open();
        await ctrl.saveEntry(
          id: 'l1',
          style: 'Polo Straight',
          operation: 'Pocket',
          pieces: 10,
        );
        expect(sent.single['p_id'], 'l1');
        expect(sent.single['p_operation'], 'off-pocket');
        expect(sent.single['p_pieces'], 10);
      },
    );

    test(
      'A new operation named like a deleted one gets its own line',
      () async {
        final ctrl = await open();
        await ctrl.saveEntry(
          style: 'Polo Straight',
          operation: 'Trim',
          pieces: 5,
        );
        expect(sent.single['p_id'], isNot('l2'));
        expect(sent.single['p_operation'], 'new-trim');
        expect(sent.single['p_pieces'], 5);
      },
    );
  });

  test(
    'Dina adds a missing line only to a day from before the switch-off',
    () async {
      final sent = <Map<String, dynamic>>[];
      final db = server((path, body) {
        if (path == 'admin_save_line') sent.add(body);
        if (path != 'admin_snapshot') return null;
        return {
          'today': '2026-12-19',
          'employees': [
            {
              'id': 'e1',
              'name': 'Maria',
              'worker_type': 'inside',
              'job_role': 'All Around',
              'method': 'cash',
              'today': 'not_timed_in',
              'unrequested_days': <Object>[],
              'catalog': [op('hem', 'Hemming')],
              'catalog_off': [
                {
                  ...op('off-pocket', 'Pocket'),
                  'off_at': '2026-12-17T06:00:00Z',
                },
              ],
            },
          ],
          'requests': [
            {
              'id': 'r1',
              'employee_id': 'e1',
              'requested_at': '2026-12-18T10:00:00Z',
              'status': 'awaiting',
              'days': [
                day('after', '2026-12-18', 'awaiting', [
                  line('l1', 'hem', 'Hemming', 3),
                ]),
                day('before', '2026-12-17', 'awaiting', [
                  line('l2', 'hem', 'Hemming', 4),
                ]),
              ],
            },
          ],
        };
      });
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => a.now),
          adminRepositoryProvider.overrideWith((ref) => _Dina(db, 'dina')),
        ],
      );
      addTearDown(c.dispose);
      final ctrl = c.read(adminControllerProvider.notifier);
      await ctrl.refresh();
      final s = c.read(adminControllerProvider);
      final maria = s.employee('e1');
      List<String> choices(int i) => maria
          .catalogOn(s.request('r1').days[i])
          .operationsFor('Polo Straight');
      expect(choices(0), ['Hemming']);
      expect(choices(1), ['Hemming', 'Pocket']);
      expect(maria.copyWith().switchedOff, hasLength(1));
      // A day without a Time in (it can't be compared): only what is in use.
      expect(
        maria
            .catalogOn(
              WorkDay(date: DateTime(2026, 12, 1), status: DayStatus.awaiting),
            )
            .operationsFor('Polo Straight'),
        ['Hemming'],
      );
      final result = await ctrl.saveLine(
        requestId: 'r1',
        dayIndex: 1,
        style: 'Polo Straight',
        operation: 'Pocket',
        pieces: 7,
        me: 'Dina',
      );
      expect(result, AdminChange.ok);
      expect(sent.single['p_operation'], 'off-pocket');
      expect(sent.single['p_day'], 'before');
    },
  );
}
