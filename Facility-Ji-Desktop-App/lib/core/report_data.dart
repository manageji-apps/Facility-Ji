import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Work orders', 'Open and overdue work orders', 'Preventive maintenance due', 'Asset register', 'Warranty and contract expiry', 'Maintenance cost by asset', 'Utility consumption'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Work orders':
      final rows = [for (final x in await Store.sorted(tWorkOrder)) if (r.has(x.s('raisedOn'))) [x.s('no'), d(x, 'raisedOn'), x.s('title'), x.s('priority'), x.s('locationName'), x.s('assetName'), x.s('assignedTo'), x.s('status'), x.s('cost')]];
      return ReportTable(name, ['No', 'Raised', 'Job', 'Priority', 'Location', 'Asset', 'Assigned to', 'Status', 'Cost'], rows, notes: []);
    case 'Open and overdue work orders':
      final rows = [for (final x in await Store.sorted(tWorkOrder)) if ((x.s('status') != 'Completed' && x.s('status') != 'Cancelled')) [x.s('no'), x.s('title'), x.s('priority'), d(x, 'dueDate'), x.s('dueDate').isEmpty || daysTo(x.s('dueDate')) >= 0 ? '' : '${-daysTo(x.s('dueDate'))}', x.s('assignedTo'), x.s('status')]];
      return ReportTable(name, ['No', 'Job', 'Priority', 'Due', 'Overdue by (days)', 'Assigned to', 'Status'], rows, notes: []);
    case 'Preventive maintenance due':
      final rows = [for (final x in await Store.sorted(tPm)) if ((x.s('status') == 'Active')) [x.s('name'), x.s('assetName'), d(x, 'lastDone'), d(x, 'nextDue'), '${daysTo(x.s('nextDue'))}', x.s('assignedTo')]];
      return ReportTable(name, ['Task', 'Asset', 'Last done', 'Next due', 'Days left', 'Technician'], rows, notes: []);
    case 'Asset register':
      final rows = [for (final x in await Store.sorted(tAsset)) if (true) [x.s('tag'), x.s('name'), x.s('category'), x.s('locationName'), [x.s('make'), x.s('model')].where((e) => e.isNotEmpty).join(' '), d(x, 'warrantyEnd'), x.s('status')]];
      return ReportTable(name, ['Tag', 'Asset', 'Category', 'Location', 'Make / model', 'Warranty ends', 'Status'], rows, notes: []);
    case 'Warranty and contract expiry':
      final rows = [for (final x in await Store.sorted(tContract)) if ((x.s('status') == 'Active')) [x.s('vendor'), x.s('scope'), x.s('assetName'), d(x, 'endDate'), '${daysTo(x.s('endDate'))}', x.s('amount')]];
      return ReportTable(name, ['Vendor', 'Scope', 'Asset', 'Ends', 'Days left', 'Amount'], rows, notes: ['Asset warranties are in the Asset register.']);
    case 'Maintenance cost by asset':
      final wos = [for (final x in await Store.list(tWorkOrder)) if (r.has(x.s('raisedOn')) && x.s('status') != 'Cancelled') x];
      final by = <String, List<Rec>>{};
      for (final x in wos) {
        by.putIfAbsent(x.s('assetName').isEmpty ? '(no asset)' : x.s('assetName'), () => []).add(x);
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value.length}', _n(e.value.fold<double>(0, (a, x) => a + num_(x, 'cost')))]];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Asset', 'Work orders', 'Cost'], rows, notes: [r.label]);
    case 'Utility consumption':
      final rows = [for (final x in await Store.sorted(tMeter)) if (r.has(x.s('date'))) [d(x, 'date'), x.s('kind'), x.s('meter'), x.s('reading'), x.s('consumption')]];
      return ReportTable(name, ['Date', 'Type', 'Meter', 'Reading', 'Consumption'], rows, notes: []);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
