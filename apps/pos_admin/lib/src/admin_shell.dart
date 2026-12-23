import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'admin_sections.dart';
import 'pages/menus_page.dart';
import 'pages/overview_page.dart';
import 'pages/printers_page.dart';
import 'pages/reports_page.dart';
import 'pages/reservations_page.dart';
import 'pages/restaurants_page.dart';
import 'pages/settings_page.dart';
import 'pages/shifts_page.dart';
import 'pages/staff_page.dart';
import 'pages/tables_page.dart';
import 'state/admin_session.dart';

/// Admin workspace frame with responsive navigation and restaurant switcher.
class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.api,
    required this.monitor,
    required this.session,
  });

  final PosApi api;
  final ApiConnectionMonitor monitor;
  final AdminSession session;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  static final List<PosNavDestination> _destinations = [
    for (final section in AdminSection.values)
      PosNavDestination(
        label: section.label,
        icon: section.icon,
        selectedIcon: section.selectedIcon,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final section = AdminSection.values[_selectedIndex];
    final session = widget.session;
    final restaurants = session.restaurants.where((r) => !jsonBool(r, 'archived')).toList();
    final firstName = session.user == null ? '' : jsonString(session.user!, 'name');
    return PosAppShell(
      brandTitle: 'POS Platform',
      brandSubtitle: 'Admin',
      brandIcon: Icons.storefront_rounded,
      destinations: _destinations,
      selectedIndex: _selectedIndex,
      onSelected: (index) => setState(() => _selectedIndex = index),
      appBarTitle: section.label,
      actions: [
        if (restaurants.isNotEmpty)
          SizedBox(
            width: 210,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: restaurants.any((r) => r['id'] == session.selectedRestaurantId)
                    ? session.selectedRestaurantId
                    : jsonString(restaurants.first, 'id'),
                isExpanded: true,
                dropdownColor: PosColors.white,
                items: [
                  for (final r in restaurants)
                    DropdownMenuItem(value: jsonString(r, 'id'), child: Text(jsonString(r, 'name'), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (value) {
                  if (value != null) session.selectRestaurant(value);
                },
              ),
            ),
          ),
        const SizedBox(width: 8),
        ListenableBuilder(
          listenable: widget.monitor,
          builder: (context, _) => PosConnectionIndicator(
            status: widget.monitor.status,
            compact: true,
          ),
        ),
        IconButton(
          tooltip: 'Atualizar',
          onPressed: () {
            widget.monitor.refresh();
            session.refreshRestaurants();
            setState(() {});
          },
          icon: const Icon(Icons.refresh),
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(firstName.isEmpty ? 'Sessão iniciada' : firstName,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PosColors.textOnNavy, fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 6),
          ListenableBuilder(
            listenable: widget.monitor,
            builder: (context, _) => PosConnectionIndicator(
              status: widget.monitor.status,
              compact: true,
              onDark: true,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          OverviewPage(session: session, monitor: widget.monitor),
          RestaurantsPage(session: session),
          MenusPage(session: session),
          TablesPage(session: session),
          ReservationsPage(session: session),
          StaffPage(session: session),
          PrintersPage(session: session, monitor: widget.monitor),
          ShiftsPage(session: session),
          ReportsPage(session: session),
          SettingsPage(session: session, monitor: widget.monitor),
        ],
      ),
    );
  }
}
