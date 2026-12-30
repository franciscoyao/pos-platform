import 'package:material_ui/material_ui.dart';

/// Navigation sections of the Admin app.
enum AdminSection {
  overview(label: 'Dashboard', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded),
  waiter(label: 'Sala & Caixa', icon: Icons.room_service_outlined, selectedIcon: Icons.room_service_rounded),
  kitchen(label: 'Cozinha', icon: Icons.soup_kitchen_outlined, selectedIcon: Icons.soup_kitchen_rounded),
  bar(label: 'Bar', icon: Icons.local_bar_outlined, selectedIcon: Icons.local_bar_rounded),
  restaurants(label: 'Restaurantes', icon: Icons.storefront_outlined, selectedIcon: Icons.storefront_rounded),
  menus(label: 'Menus', icon: Icons.restaurant_menu_outlined, selectedIcon: Icons.restaurant_menu_rounded),
  inventory(label: 'Inventário', icon: Icons.inventory_2_outlined, selectedIcon: Icons.inventory_2_rounded),
  tables(label: 'Mesas e QR', icon: Icons.table_restaurant_outlined, selectedIcon: Icons.table_restaurant_rounded),
  reservations(label: 'Reservas', icon: Icons.event_seat_outlined, selectedIcon: Icons.event_seat_rounded),
  staff(label: 'Equipa', icon: Icons.badge_outlined, selectedIcon: Icons.badge_rounded),
  printers(label: 'Impressoras', icon: Icons.print_outlined, selectedIcon: Icons.print_rounded),
  shifts(label: 'Turnos', icon: Icons.payments_outlined, selectedIcon: Icons.payments_rounded),
  reports(label: 'Relatórios', icon: Icons.insights_outlined, selectedIcon: Icons.insights_rounded),
  aiIntelligence(label: 'IA & Dados', icon: Icons.psychology_outlined, selectedIcon: Icons.psychology_rounded),
  settings(label: 'Definições', icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded);

  const AdminSection({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
