import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:facility_ji/core/app_state.dart';
import 'package:facility_ji/core/db.dart';
import 'package:facility_ji/core/report_data.dart';
import 'package:facility_ji/core/store.dart';
import 'package:facility_ji/core/util.dart';
import 'package:facility_ji/screens/dashboard.dart';
import 'package:facility_ji/screens/forms.dart';
import 'package:facility_ji/screens/notifications_screen.dart';
import 'package:facility_ji/screens/reports_screen.dart';
import 'package:facility_ji/ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final ids = <String, String>{};
final samples = <String, Map<String, dynamic>>{
    tLocation: {"name": "Block A - Room 101", "kind": "Room", "parent": "Block A, first floor"},
    tAsset: {"name": "Lobby AC", "tag": "AC-001", "category": "Air conditioner", "warrantyEnd": "2026-12-05", "status": "In service"},
    tPm: {"name": "Service filters", "assetName": "Lobby AC", "frequencyDays": 30, "nextDue": "2026-12-01", "status": "Active"},
    tWorkOrder: {"title": "Leaking tap in pantry", "type": "Repair", "priority": "High", "raisedOn": "2026-11-25", "dueDate": "2026-11-24", "status": "New"},
    tMeter: {"date": "2026-11-25", "kind": "Electricity", "meter": "Main meter", "reading": 12850, "consumption": 340},
    tContract: {"vendor": "CoolAir Services", "scope": "AC annual maintenance", "endDate": "2026-12-15", "amount": 48000, "status": "Active"},
};

Future<void> show(WidgetTester t, Widget w, {Size size = const Size(420, 900)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.runAsync(() async {
    await t.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), builder: (c, child) => SkyBackground(child: child!), home: KeyedSubtree(key: UniqueKey(), child: w)));
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 100));
    }
  });
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('ji_test');
    await databaseFactory.setDatabasesPath(dir.path);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => dir.path);
    final a = AppState.instance;
    a.session = {'mobile': '9000000001', 'name': 'Admin One', 'role': 'admin', 'status': 'approved', 'orgId': 'org1', 'local': true};
    a.org = {'id': 'org1', 'name': 'Grace Org', 'code': 'ABCDEFGH'};
    final u = await Store.save(tUnit, data: {'name': 'Main branch'});
    ids[tUnit] = u.id;
    for (final e in samples.entries) {
      final d = {...e.value};
      if (specs[e.key]!.field('unitId') != null) d['unitId'] = u.id;
      ids[e.key] = (await Store.save(e.key, data: d)).id;
    }
  });

  testWidgets('dashboard on a phone and on a wide window', (t) async {
    await show(t, Scaffold(body: DashboardBody(open: (_) {})));
    expect(find.text('At a Glance'), findsOneWidget);
    await show(t, Scaffold(body: DashboardBody(open: (_) {}, showTools: false)), size: const Size(1280, 800));
    expect(find.text('At a Glance'), findsOneWidget);
  });

  testWidgets('every list, detail and form renders', (t) async {
    for (final spec in specs.values) {
      await show(t, EntityListScreen(spec: spec));
      expect(find.byType(RecordRow), findsWidgets, reason: spec.plural);
      await show(t, EntityDetailScreen(id: ids[spec.type]!, spec: spec));
      expect(find.text(spec.title), findsWidgets, reason: spec.title);
      await show(t, EntityEditScreen(spec: spec, id: ids[spec.type]));
      expect(find.byType(TextFormField), findsWidgets, reason: spec.title);
    }
  });

  testWidgets('alerts and reports', (t) async {
    await show(t, const NotificationsScreen());
    await show(t, const ReportsScreen());
    for (final n in reportNames) {
      final r = await t.runAsync(() => buildReport(n, DateRange(DateTime(2000), DateTime(2100))));
      expect(r!.headers, isNotEmpty, reason: n);
    }
  });

  test('facility: meter consumption and maintenance done', () async {
    final a = await meterBefore({'date': '2026-11-01', 'kind': 'Water', 'meter': 'Tank', 'reading': 100}, null);
    expect(a!['consumption'], isNull);
    await Store.save(tMeter, data: a);
    final b = await meterBefore({'date': '2026-11-10', 'kind': 'Water', 'meter': 'tank', 'reading': 160}, null);
    expect(b!['consumption'], 60);
    final low = await meterBefore({'date': '2026-11-12', 'kind': 'Water', 'meter': 'Tank', 'reading': 90}, null);
    expect(low, isNull);
    final done = specPm.actions.first.apply(Rec(id: 'x', orgId: '', type: tPm, data: {'frequencyDays': 30, 'status': 'Active'}, updatedAt: ''));
    expect(done['nextDue'], dateStr(today().add(const Duration(days: 30))));
    expect(dateAlert(dateStr(today().subtract(const Duration(days: 1))), 7), 3);
    expect(dateAlert(dateStr(today().add(const Duration(days: 3))), 7), 2);
    expect(dateAlert(dateStr(today().add(const Duration(days: 30))), 7), 1);
  });
}
