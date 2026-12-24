import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'pages/cashier_page.dart';
import 'pages/kds_page.dart';
import 'pages/kiosk_page.dart';
import 'pages/waiter_page.dart';
import 'staff_sections.dart';
import 'state/staff_session.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({super.key, required this.session, required this.monitor});

  final StaffSession session;
  final ApiConnectionMonitor monitor;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final session = widget.session;
        final rest = session.selectedRestaurantId;
        final modes = session.availableModes;
        final current = StaffMode.fromId(session.mode);
        if (rest == null || current == null || !modes.contains(current.id)) {
          return Scaffold(
            backgroundColor: PosColors.background,
            appBar: AppBar(
              title: const Text('POS Staff'),
              actions: [
                TextButton(
                  onPressed: session.logout,
                  child: const Text('Sair'),
                ),
              ],
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: PosCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.storefront_outlined, size: 40, color: PosColors.textMuted),
                      const SizedBox(height: 12),
                      Text(
                        rest == null
                            ? 'Sem restaurante atribuído'
                            : 'Sem permissões ativas neste restaurante',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Peça a um responsável para atribuir o seu utilizador a um restaurante ativo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: PosColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      PosButton(
                        label: 'Atualizar',
                        icon: Icons.refresh,
                        variant: PosButtonVariant.secondary,
                        onPressed: session.refreshRestaurants,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        if (current == StaffMode.kiosk) {
          return Scaffold(
            backgroundColor: const Color(0xFFF6F7FB),
            body: SafeArea(
              child: _buildBody(current, rest),
            ),
          );
        }
        return Scaffold(
          backgroundColor: current == StaffMode.kitchen || current == StaffMode.bar
              ? const Color(0xFF0B1724)
              : PosColors.background,
          body: SafeArea(
            child: Column(
              children: [
                _StaffTopBar(session: session, monitor: widget.monitor),
                Expanded(child: _buildBody(current, rest)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(StaffMode mode, String restaurantId) {
    final session = widget.session;
    switch (mode) {
      case StaffMode.waiter:
        return WaiterPage(key: ValueKey('waiter-$restaurantId'), session: session, monitor: widget.monitor);
      case StaffMode.cashier:
        return CashierPage(key: ValueKey('cashier-$restaurantId'), session: session, monitor: widget.monitor);
      case StaffMode.kitchen:
        return KdsPage(
          key: ValueKey('kitchen-$restaurantId'),
          session: session,
          monitor: widget.monitor,
          station: 'kitchen',
        );
      case StaffMode.bar:
        return KdsPage(
          key: ValueKey('bar-$restaurantId'),
          session: session,
          monitor: widget.monitor,
          station: 'bar',
        );
      case StaffMode.kiosk:
        return KioskPage(
          key: ValueKey('kiosk-$restaurantId'),
          session: session,
          monitor: widget.monitor,
        );
    }
  }
}

class _StaffTopBar extends StatelessWidget {
  const _StaffTopBar({required this.session, required this.monitor});

  final StaffSession session;
  final ApiConnectionMonitor monitor;

  @override
  Widget build(BuildContext context) {
    final modes = session.availableModes;
    final current = StaffMode.fromId(session.mode);
    final user = session.user ?? const <String, dynamic>{};
    final restaurant = session.selectedRestaurant;
    return Container(
      decoration: const BoxDecoration(
        color: PosColors.darkNavy,
        boxShadow: [
          BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 820;
          final brand = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.point_of_sale_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                compact ? 'POS' : 'POS Platform · Staff',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ],
          );
          Widget restaurantPicker({required bool expanded}) => Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: PosColors.secondaryNavy,
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: session.selectedRestaurantId,
                isExpanded: expanded,
                dropdownColor: PosColors.secondaryNavy,
                iconEnabledColor: Colors.white,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                items: [
                  for (final r in session.restaurants)
                    if (session.roleFor(jsonString(r, 'id')).isNotEmpty)
                      DropdownMenuItem(
                        value: jsonString(r, 'id'),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 200),
                          child: Text(jsonString(r, 'name'), overflow: TextOverflow.ellipsis),
                        ),
                      ),
                ],
                onChanged: (v) {
                  if (v != null) session.selectRestaurant(v);
                },
              ),
            ),
          );
          final modeBar = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final m in modes)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => session.selectMode(m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: current?.id == m
                              ? PosColors.blue
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(StaffMode.fromId(m)?.icon ?? Icons.circle, size: 16, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              StaffMode.fromId(m)?.label ?? m,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
          final trailing = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListenableBuilder(
                listenable: monitor,
                builder: (context, _) => PosConnectionIndicator(
                  status: monitor.status,
                  compact: true,
                  onDark: true,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Atualizar dados do terminal',
                color: Colors.white,
                icon: const Icon(Icons.refresh, size: 19),
                onPressed: session.refreshRestaurants,
              ),
              IconButton(
                tooltip: 'Terminar sessão',
                color: Colors.white,
                icon: const Icon(Icons.logout, size: 19),
                onPressed: session.logout,
              ),
            ],
          );
          if (!compact) {
            return SizedBox(
              height: 44,
              child: Row(
                children: [
                  brand,
                  const SizedBox(width: 14),
                  Expanded(
                    child: Row(
                      children: [
                        restaurantPicker(expanded: false),
                        const SizedBox(width: 12),
                        Expanded(child: modeBar),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Text(
                      jsonString(user, 'name').isEmpty ? jsonString(restaurant ?? {}, 'name') : '${jsonString(user, 'name')} · ${jsonString(restaurant ?? {}, 'name')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: PosColors.textOnNavyMuted, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing,
                ],
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  brand,
                  const Spacer(),
                  trailing,
                ],
              ),
              const SizedBox(height: 8),
              restaurantPicker(expanded: true),
              const SizedBox(height: 8),
              modeBar,
            ],
          );
        },
      ),
    );
  }
}
