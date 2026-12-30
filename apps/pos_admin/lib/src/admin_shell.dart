import 'package:material_ui/material_ui.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

import '../features/ai_intelligence/admin_control_bridge.dart';
import '../features/ai_intelligence/ai_intelligence_page.dart';
import '../features/ai_intelligence/local_ai_client.dart';
import 'admin_sections.dart';
import 'pages/inventory_page.dart';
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
  late final LocalAiClient _aiClient;
  late final AdminControlBridge _controlBridge;

  @override
  void initState() {
    super.initState();
    _aiClient = LocalAiClient();
    _controlBridge = AdminControlBridge(
      client: _aiClient,
      session: widget.session,
      getCurrentSection: () => AdminSection.values[_selectedIndex],
      navigateTo: (section) {
        if (mounted) setState(() => _selectedIndex = section.index);
      },
    );
  }

  @override
  void dispose() {
    _aiClient.close();
    super.dispose();
  }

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
    final restaurants = session.restaurants
        .where((r) => !jsonBool(r, 'archived'))
        .toList();
    final firstName = session.user == null
        ? ''
        : jsonString(session.user!, 'name');
    final selectedRestaurantValue =
        restaurants.any((r) => r['id'] == session.selectedRestaurantId)
        ? session.selectedRestaurantId!
        : (restaurants.isEmpty ? null : jsonString(restaurants.first, 'id'));
    return PosAppShell(
      brandTitle: 'POS Platform',
      brandSubtitle: 'Admin',
      brandIcon: Icons.storefront_rounded,
      destinations: _destinations,
      selectedIndex: _selectedIndex,
      onSelected: (index) => setState(() => _selectedIndex = index),
      appBarTitle: section.label,
      sidebarHeader: restaurants.length > 1
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Restaurante',
                  style: TextStyle(
                    color: PosColors.textOnNavyMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: PosColors.secondaryNavy,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: PosColors.navyBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedRestaurantValue,
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: PosColors.secondaryNavy,
                      iconEnabledColor: PosColors.white,
                      style: const TextStyle(
                        color: PosColors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        for (final r in restaurants)
                          DropdownMenuItem(
                            value: jsonString(r, 'id'),
                            child: Text(
                              jsonString(r, 'name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) session.selectRestaurant(value);
                      },
                    ),
                  ),
                ),
              ],
            )
          : null,
      actions: [
        if (restaurants.isNotEmpty)
          SizedBox(
            width: 210,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedRestaurantValue,
                isExpanded: true,
                dropdownColor: PosColors.white,
                items: [
                  for (final r in restaurants)
                    DropdownMenuItem(
                      value: jsonString(r, 'id'),
                      child: Text(
                        jsonString(r, 'name'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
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
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            firstName.isEmpty ? 'Sessão iniciada' : firstName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PosColors.textOnNavy,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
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
          for (final (index, page) in <Widget>[
            OverviewPage(session: session, monitor: widget.monitor),
            WaiterPage(
              key: ValueKey('admin-waiter-${session.selectedRestaurantId}'),
              session: session,
              monitor: widget.monitor,
            ),
            KdsPage(
              key: ValueKey('admin-kitchen-${session.selectedRestaurantId}'),
              session: session,
              monitor: widget.monitor,
              station: 'kitchen',
            ),
            KdsPage(
              key: ValueKey('admin-bar-${session.selectedRestaurantId}'),
              session: session,
              monitor: widget.monitor,
              station: 'bar',
            ),
            RestaurantsPage(session: session),
            MenusPage(session: session),
            InventoryPage(session: session),
            TablesPage(session: session),
            ReservationsPage(session: session),
            StaffPage(session: session),
            PrintersPage(session: session, monitor: widget.monitor),
            ShiftsPage(session: session),
            ReportsPage(session: session),
            AiIntelligencePage(
              session: session,
              client: _aiClient,
              onProcessCommands: _controlBridge.processPendingCommands,
            ),
            SettingsPage(session: session, monitor: widget.monitor),
          ].indexed)
            TickerMode(enabled: index == _selectedIndex, child: page),
        ],
      ),
    );
  }
}
