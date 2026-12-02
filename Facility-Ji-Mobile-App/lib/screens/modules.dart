import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.build_circle_rounded, 'Work orders', const Color(0xFFE5484D), () => Perms.canRead(tWorkOrder), () => EntityListScreen(spec: specWorkOrder, prefill: {'raisedOn': dateStr(today()), 'status': 'New'})),
      Module(Icons.precision_manufacturing_rounded, 'Assets', const Color(0xFF2F6AE0), () => Perms.canRead(tAsset), () => EntityListScreen(spec: specAsset)),
      Module(Icons.event_repeat_rounded, 'Maintenance', const Color(0xFF2EA66B), () => Perms.canRead(tPm), () => EntityListScreen(spec: specPm)),
      Module(Icons.meeting_room_rounded, 'Locations', const Color(0xFFF08A24), () => Perms.canRead(tLocation), () => EntityListScreen(spec: specLocation)),
      Module(Icons.speed_rounded, 'Meters', const Color(0xFF8B6CF0), () => Perms.canRead(tMeter), () => EntityListScreen(spec: specMeter, prefill: {'date': dateStr(today())})),
      Module(Icons.handshake_rounded, 'Contracts', const Color(0xFFF0668F), () => Perms.canRead(tContract), () => EntityListScreen(spec: specContract)),

      Module(Icons.apartment_rounded, 'Branches', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tWorkOrder)) (Icons.build_circle_rounded, 'Raise a facility request', const Color(0xFFE5484D), () => EntityEditScreen(spec: specWorkOrder, prefill: {'raisedOn': dateStr(today()), 'status': 'New'})),
      if (Perms.canWrite(tMeter)) (Icons.speed_rounded, 'Enter a meter reading', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specMeter, prefill: {'date': dateStr(today())})),
      if (Perms.canWrite(tAsset)) (Icons.precision_manufacturing_rounded, 'Add an asset', const Color(0xFF2F6AE0), () => EntityEditScreen(spec: specAsset)),
      if (Perms.canWrite(tPm)) (Icons.event_repeat_rounded, 'Add a maintenance plan', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specPm)),
      if (Perms.canWrite(tContract)) (Icons.handshake_rounded, 'Add a service contract', const Color(0xFFF0668F), () => EntityEditScreen(spec: specContract)),
      if (Perms.canWrite(tLocation)) (Icons.meeting_room_rounded, 'Add a location', const Color(0xFFF08A24), () => EntityEditScreen(spec: specLocation)),

    ];
