import 'package:material_ui/material_ui.dart';

class NavDestination {
  const NavDestination(
    this.branch,
    this.label,
    this.icon,
    this.selectedIcon, {
    this.onPhone = true,
  });
  final int branch; // index of the router branch
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Whether it gets its own tab in the phone bar. Users and Backup do not:
  /// on a phone they are reached from Settings.
  final bool onPhone;
}

/// Branch indexes, in the order the router declares them.
abstract final class Branch {
  static const orders = 0;
  static const customers = 1;
  static const consultants = 2;
  static const users = 3;
  static const backup = 4;
  static const settings = 5;
}

const navDestinations = [
  NavDestination(
    Branch.orders,
    'Orders',
    Icons.receipt_long_outlined,
    Icons.receipt_long_rounded,
  ),
  NavDestination(
    Branch.customers,
    'Customers',
    Icons.people_outline_rounded,
    Icons.people_rounded,
  ),
  NavDestination(
    Branch.consultants,
    'Consultants',
    Icons.medical_services_outlined,
    Icons.medical_services_rounded,
  ),
  NavDestination(
    Branch.users,
    'Users',
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings_rounded,
    onPhone: false,
  ),
  NavDestination(
    Branch.backup,
    'Backup',
    Icons.cloud_upload_outlined,
    Icons.cloud_upload_rounded,
    onPhone: false,
  ),
  NavDestination(
    Branch.settings,
    'Settings',
    Icons.tune_rounded,
    Icons.tune_rounded,
  ),
];
