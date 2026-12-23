import 'package:material_ui/material_ui.dart';

/// Operating modes available on the staff terminal.
enum StaffMode {
  waiter(id: 'waiter', label: 'Sala', icon: Icons.room_service_rounded),
  cashier(id: 'cashier', label: 'Caixa', icon: Icons.point_of_sale_rounded),
  kitchen(id: 'kitchen', label: 'Cozinha', icon: Icons.soup_kitchen_rounded),
  bar(id: 'bar', label: 'Bar', icon: Icons.local_bar_rounded),
  kiosk(id: 'kiosk', label: 'Quiosque', icon: Icons.touch_app_rounded);

  const StaffMode({required this.id, required this.label, required this.icon});
  final String id;
  final String label;
  final IconData icon;

  static StaffMode? fromId(String? id) {
    for (final m in StaffMode.values) {
      if (m.id == id) return m;
    }
    return null;
  }
}
