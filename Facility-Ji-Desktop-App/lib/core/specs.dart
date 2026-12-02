import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tLocation = 'location';
const tAsset = 'asset';
const tPm = 'pm';
const tWorkOrder = 'work_order';
const tMeter = 'meter';
const tContract = 'contract';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tLocation, tAsset, tPm, tWorkOrder, tMeter, tContract, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tLocation, tAsset};

// ====================================================================== field model
enum FT { text, multiline, number, money, date, time, choice, ref, multiref, flag, phone, email }

class Fld {
  final String key, label;
  final FT t;
  final List<String> opts;
  final String? ref; // record type this field points to
  final bool req;
  final String? hint;
  final String? def;
  const Fld(this.key, this.label, this.t, {this.opts = const [], this.ref, this.req = false, this.hint, this.def});
}

/// A one-tap workflow button on a record (Approve, Resolve, Check out ...): sets fields and saves.
class RecAction {
  final String label;
  final IconData icon;
  final Set<String>? roles; // null = anyone who may edit the record
  final bool Function(Rec) visible;
  final Map<String, dynamic> Function(Rec) apply;
  final String? confirm;
  const RecAction(this.label, this.icon, this.visible, this.apply, {this.roles, this.confirm});
}

/// Records of another type that point to this one (replies of a ticket, movements of an item ...), shown on the detail screen.
class ChildDef {
  final String type, refKey, label;
  const ChildDef(this.type, this.refKey, this.label);
}

typedef SpecBefore = Future<Map<String, dynamic>?> Function(Map<String, dynamic> data, Rec? existing);
typedef SpecAfter = Future<void> Function(Rec rec);

/// 0 = none, 1 = fine (green), 2 = soon (orange), 3 = overdue / expired (light red).
Color? alertTint(int level) => switch (level) { 3 => const Color(0xFFFFDADA), 2 => const Color(0xFFFFE8CC), 1 => const Color(0xFFDDF3E1), _ => null };
Color alertColor(int level) => switch (level) { 3 => const Color(0xFFE5484D), 2 => const Color(0xFFF08A24), _ => const Color(0xFF2EA66B) };

class Spec {
  final String type, title, plural;
  final IconData icon;
  final Color color;
  final List<Fld> fields;
  final String Function(Rec) titleOf;
  final String Function(Rec) subtitleOf;
  final String? statusKey; // field shown as a coloured chip
  final String? numberPrefix; // e.g. 'TKT' -> TKT-2026-001 in field `no`
  final String? dateKey; // used to sort
  final bool descending;
  final int Function(Rec)? alert; // colour coding of a row (see alertTint)
  final List<RecAction> actions;
  final List<ChildDef> children;
  final SpecBefore? beforeSave;
  final SpecAfter? afterSave;
  final int? alertRecent; // the Alerts screen only lists records of the last N days (history types)
  final String? privType; // (not used by the generated apps)
  final List<Fld> privFields;
  const Spec({
    required this.type, required this.title, required this.plural, required this.icon, required this.color, required this.fields,
    required this.titleOf, required this.subtitleOf, this.statusKey, this.numberPrefix, this.dateKey, this.descending = false,
    this.alert, this.actions = const [], this.children = const [], this.beforeSave, this.afterSave, this.alertRecent, this.privType, this.privFields = const [],
  });

  Fld? field(String k) {
    for (final f in [...fields, ...privFields]) {
      if (f.key == k) return f;
    }
    return null;
  }
}

String _s(Rec r, String k) => r.s(k);

/// 1234567.5 -> "12,34,567.50" (Indian digit grouping).
String money(num v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var i = parts[0];
  if (i.length > 3) {
    final last3 = i.substring(i.length - 3);
    var rest = i.substring(0, i.length - 3);
    final g = <String>[];
    while (rest.length > 2) {
      g.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) g.insert(0, rest);
    i = '${g.join(',')},$last3';
  }
  return '${neg ? '-' : ''}$i.${parts[1]}';
}

/// Colour of a status chip.
Color statusColor(String s) {
  const green = {'Active', 'Approved', 'Completed', 'Resolved', 'Closed', 'Done', 'Present', 'Received', 'Valid', 'Delivered', 'Paid', 'Available', 'Verified', 'Passed', 'Fixed'};
  const orange = {'Pending', 'Planned', 'Requested', 'Submitted', 'New', 'Open', 'In progress', 'In Progress', 'On hold', 'On Hold', 'Assigned', 'Waiting', 'Late', 'Half day', 'Draft', 'Scheduled', 'Due soon', 'Low stock'};
  const red = {'Rejected', 'Cancelled', 'Inactive', 'Absent', 'Overdue', 'Expired', 'Breached', 'Urgent', 'Failed', 'Out of stock', 'Suspended'};
  if (green.contains(s)) return const Color(0xFF2E9E5B);
  if (orange.contains(s)) return const Color(0xFFE08A00);
  if (red.contains(s)) return const Color(0xFFD64545);
  return const Color(0xFF3F7FEA);
}

double num_(Rec r, String k) => double.tryParse(r.s(k)) ?? 0;
String _joinNonEmpty(Iterable<String> a, [String sep = ' · ']) => a.where((x) => x.trim().isNotEmpty).join(sep);
int daysTo(String? date) {
  final d = parseDate(date);
  return d == null ? 99999 : d.difference(today()).inDays;
}
/// Light red when the date has passed, orange when it is within [soon] days, green otherwise (0 when there is no date).
int dateAlert(String? date, [int soon = 10]) {
  if (date == null || date.isEmpty) return 0;
  final n = daysTo(date);
  return n < 0 ? 3 : (n <= soon ? 2 : 1);
}

// ====================================================================== choices
const locationKinds = ['Building', 'Floor', 'Room', 'Area', 'Outdoor'];
const assetCategories = ['Air conditioner', 'Electrical', 'Plumbing', 'Lift / elevator', 'Generator / UPS', 'Fire safety', 'IT / network', 'Furniture', 'Vehicle', 'Other'];
const assetStatuses = ['In service', 'Under repair', 'Out of service', 'Retired'];
const pmStatuses = ['Active', 'Paused'];
const priorities = ['Low', 'Medium', 'High', 'Urgent'];
const woTypes = ['Repair', 'Preventive', 'Inspection', 'Installation', 'Cleaning', 'Other'];
const woStatuses = ['New', 'Assigned', 'In progress', 'On hold', 'Completed', 'Cancelled'];
const meterKinds = ['Electricity', 'Water', 'Generator (diesel)', 'Gas', 'Other'];
const contractStatuses = ['Active', 'Expired', 'Terminated'];

final specUnit = Spec(
  type: tUnit, title: 'Branch', plural: 'Branches', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specLocation = Spec(
  type: tLocation, title: 'Location', plural: 'Locations', icon: Icons.meeting_room_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('kind', 'Type', FT.choice, opts: locationKinds, def: 'Room'),
    Fld('parent', 'Building / floor', FT.text),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
    Fld('notes', 'Notes', FT.multiline),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('parent')]),
  children: [ChildDef(tAsset, 'locationId', 'Assets here'), ChildDef(tWorkOrder, 'locationId', 'Work orders here')],
);

final specAsset = Spec(
  type: tAsset, title: 'Asset', plural: 'Assets & equipment', icon: Icons.precision_manufacturing_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('name', 'Asset name', FT.text, req: true),
    Fld('tag', 'Asset tag', FT.text),
    Fld('category', 'Category', FT.choice, opts: assetCategories),
    Fld('locationId', 'Location', FT.ref, ref: tLocation),
    Fld('make', 'Make', FT.text),
    Fld('model', 'Model', FT.text),
    Fld('serial', 'Serial number', FT.text),
    Fld('installDate', 'Installation date', FT.date),
    Fld('warrantyEnd', 'Warranty ends', FT.date),
    Fld('vendor', 'AMC / service vendor', FT.text),
    Fld('status', 'Status', FT.choice, opts: assetStatuses, def: 'In service'),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('tag'), r.s('category'), r.s('locationName'), r.s('warrantyEnd').isEmpty ? '' : 'warranty ' + fmtDate(r.s('warrantyEnd'))]),
  statusKey: 'status',
  alert: (r) => r.s('status') == 'Retired' ? 0 : dateAlert(r.s('warrantyEnd'), 30),
  children: [ChildDef(tWorkOrder, 'assetId', 'Work orders'), ChildDef(tPm, 'assetId', 'Preventive maintenance'), ChildDef(tContract, 'assetId', 'Service contracts')],
);

final specPm = Spec(
  type: tPm, title: 'Maintenance plan', plural: 'Preventive maintenance', icon: Icons.event_repeat_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('name', 'Task', FT.text, req: true),
    Fld('assetId', 'Asset', FT.ref, ref: tAsset, req: true),
    Fld('frequencyDays', 'Repeat every (days)', FT.number, req: true, def: '30'),
    Fld('lastDone', 'Last done', FT.date),
    Fld('nextDue', 'Next due', FT.date, req: true),
    Fld('assignedTo', 'Assigned technician', FT.text),
    Fld('checklist', 'Checklist', FT.multiline),
    Fld('status', 'Status', FT.choice, opts: pmStatuses, def: 'Active'),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('assetName'), 'due ' + fmtDate(r.s('nextDue')), 'every ${r.s('frequencyDays')} days']),
  statusKey: 'status',
  dateKey: 'nextDue',
  alert: (r) => r.s('status') == 'Paused' ? 0 : dateAlert(r.s('nextDue'), 7),
  actions: [
      RecAction('Mark done', Icons.task_alt, (r) => r.s('status') == 'Active', (r) => {'lastDone': dateStr(today()), 'nextDue': dateStr(today().add(Duration(days: int.tryParse(r.s('frequencyDays')) ?? 30)))}, roles: {'org_admin', 'manager', 'technician'}, confirm: 'Mark this maintenance as done today? The next due date moves forward.', ),
    ],
);

final specWorkOrder = Spec(
  type: tWorkOrder, title: 'Work order', plural: 'Work orders', icon: Icons.build_circle_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('title', 'Problem / job', FT.text, req: true),
    Fld('type', 'Type', FT.choice, opts: woTypes, def: 'Repair'),
    Fld('priority', 'Priority', FT.choice, opts: priorities, def: 'Medium'),
    Fld('locationId', 'Location', FT.ref, ref: tLocation),
    Fld('assetId', 'Asset', FT.ref, ref: tAsset),
    Fld('raisedOn', 'Raised on', FT.date, def: ''),
    Fld('dueDate', 'Due date', FT.date),
    Fld('assignedTo', 'Assigned to', FT.text),
    Fld('status', 'Status', FT.choice, opts: woStatuses, def: 'New'),
    Fld('completedOn', 'Completed on', FT.date),
    Fld('cost', 'Cost', FT.money),
    Fld('description', 'Details', FT.multiline),
    Fld('completionNote', 'Completion note', FT.multiline),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('title'),
  subtitleOf: (r) => _joinNonEmpty([r.s('no'), r.s('priority'), r.s('locationName').isEmpty ? r.s('assetName') : r.s('locationName'), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'WO',
  dateKey: 'raisedOn',
  descending: true,
  alert: (r) => r.s('status') == 'Completed' ? 1 : (r.s('status') == 'Cancelled' ? 0 : dateAlert(r.s('dueDate'), 2)),
  beforeSave: workOrderBefore,
  actions: [
      RecAction('Start work', Icons.play_arrow_rounded, (r) => r.s('status') == 'New' || r.s('status') == 'Assigned' || r.s('status') == 'On hold', (r) => {'status': 'In progress'}, roles: {'org_admin', 'manager', 'technician'}, ),
      RecAction('Put on hold', Icons.pause_circle_outline, (r) => r.s('status') == 'In progress', (r) => {'status': 'On hold'}, roles: {'org_admin', 'manager', 'technician'}, ),
      RecAction('Complete', Icons.task_alt, (r) => r.s('status') != 'Completed' && r.s('status') != 'Cancelled', (r) => {'status': 'Completed', 'completedOn': dateStr(today())}, roles: {'org_admin', 'manager', 'technician'}, confirm: 'Mark this work order as completed?', ),
      RecAction('Cancel', Icons.cancel_outlined, (r) => r.s('status') == 'New' || r.s('status') == 'Assigned', (r) => {'status': 'Cancelled'}, confirm: 'Cancel this work order?', ),
    ],
);

final specMeter = Spec(
  type: tMeter, title: 'Meter reading', plural: 'Meter readings', icon: Icons.speed_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('date', 'Date', FT.date, req: true),
    Fld('kind', 'Meter type', FT.choice, opts: meterKinds, req: true, def: 'Electricity'),
    Fld('meter', 'Meter / location', FT.text, req: true),
    Fld('reading', 'Reading', FT.number, req: true),
    Fld('consumption', 'Consumption', FT.number, hint: 'Calculated from the previous reading'),
    Fld('notes', 'Notes', FT.text),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('meter')]),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('date')), 'reading ${r.s('reading')}', r.s('consumption').isEmpty ? '' : 'used ${r.s('consumption')}']),
  dateKey: 'date',
  descending: true,
  beforeSave: meterBefore,
);

final specContract = Spec(
  type: tContract, title: 'Service contract', plural: 'Service contracts', icon: Icons.handshake_rounded, color: const Color(0xFFF0668F),
  fields: [
    Fld('vendor', 'Vendor', FT.text, req: true),
    Fld('scope', 'Scope of service', FT.text),
    Fld('assetId', 'Asset (if for one asset)', FT.ref, ref: tAsset),
    Fld('startDate', 'Starts', FT.date),
    Fld('endDate', 'Ends', FT.date, req: true),
    Fld('amount', 'Amount', FT.money),
    Fld('contact', 'Contact', FT.text),
    Fld('status', 'Status', FT.choice, opts: contractStatuses, def: 'Active'),
    Fld('notes', 'Renewal notes', FT.multiline),
    Fld('unitId', 'Branch / department', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('vendor'),
  subtitleOf: (r) => _joinNonEmpty([r.s('scope'), 'ends ' + fmtDate(r.s('endDate')), r.s('status')]),
  statusKey: 'status',
  dateKey: 'endDate',
  alert: (r) => r.s('status') == 'Terminated' ? 0 : dateAlert(r.s('endDate'), 30),
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tLocation: specLocation,
  tAsset: specAsset,
  tPm: specPm,
  tWorkOrder: specWorkOrder,
  tMeter: specMeter,
  tContract: specContract,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  if (spec.type == tWorkOrder && f.key == 'status' && !Perms.hasAny({'org_admin', 'manager', 'technician'})) return [for (final o in f.opts) if (o != 'Completed') o];
  if (spec.type == tWorkOrder && f.key == 'status' && !Perms.hasAny({'org_admin', 'manager', 'technician'})) return [for (final o in f.opts) if (o != 'In progress') o];
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}


// ====================================================================== facility rules
Future<Map<String, dynamic>?> workOrderBefore(Map<String, dynamic> data, Rec? existing) async {
  data['mobile'] = existing?.s('mobile').isNotEmpty == true ? existing!.s('mobile') : AppState.instance.mobile;
  data['requestedBy'] = existing?.s('requestedBy').isNotEmpty == true ? existing!.s('requestedBy') : AppState.instance.userName;
  if ('${data['raisedOn'] ?? ''}'.isEmpty) data['raisedOn'] = dateStr(today());
  final due = '${data['dueDate'] ?? ''}';
  if (due.isNotEmpty && due.compareTo('${data['raisedOn']}') < 0) {
    final c = navKey.currentContext;
    if (c != null) toast(c, 'The due date is before the day the work order was raised.');
    return null;
  }
  if (data['status'] == 'Completed' && '${data['completedOn'] ?? ''}'.isEmpty) data['completedOn'] = dateStr(today());
  return data;
}

/// Consumption = this reading - the previous reading of the same meter.
Future<Map<String, dynamic>?> meterBefore(Map<String, dynamic> data, Rec? existing) async {
  final reading = double.tryParse('${data['reading'] ?? ''}');
  if (reading == null) return data;
  final date = '${data['date'] ?? ''}';
  Rec? prev;
  for (final m in await Store.list(tMeter)) {
    if (m.id == existing?.id || m.s('kind') != '${data['kind']}' || m.s('meter').toLowerCase() != '${data['meter']}'.toLowerCase()) continue;
    if (m.s('date').compareTo(date) > 0) continue;
    if (prev == null || m.s('date').compareTo(prev.s('date')) > 0 || (m.s('date') == prev.s('date') && num_(m, 'reading') > num_(prev, 'reading'))) prev = m;
  }
  if (prev != null) {
    final used = reading - num_(prev, 'reading');
    if (used < 0) {
      final c = navKey.currentContext;
      if (c != null) toast(c, 'This reading is lower than the previous one (${prev.s('reading')}). Check the meter.');
      return null;
    }
    data['consumption'] = double.parse(used.toStringAsFixed(2));
  }
  return data;
}
