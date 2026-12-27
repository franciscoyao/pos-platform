import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../ops_helpers.dart';

class BasketItem {
  BasketItem({
    required this.productId,
    required this.name,
    required this.station,
    required this.unitBaseCents,
    required this.modifiersCents,
    required this.quantity,
    required this.course,
    required this.notes,
    required this.optionIds,
    required this.modifierNames,
  });

  final String productId;
  final String name;
  final String station;
  final int unitBaseCents;
  final int modifiersCents;
  int quantity;
  String course;
  String notes;
  final List<String> optionIds;
  final List<String> modifierNames;

  int get unitCents => unitBaseCents + modifiersCents;
  int get lineTotal => unitCents * quantity;
  bool get isPlain =>
      modifierNames.isEmpty &&
      optionIds.isEmpty &&
      notes.isEmpty &&
      course.isEmpty;

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'name': name,
    'station': station,
    'unit_base_cents': unitBaseCents,
    'modifiers_cents': modifiersCents,
    'quantity': quantity,
    'course': course,
    'notes': notes,
    'option_ids': optionIds,
    'modifier_names': modifierNames,
  };

  static BasketItem fromJson(Map<String, dynamic> map) => BasketItem(
    productId: jsonString(map, 'product_id'),
    name: jsonString(map, 'name'),
    station: jsonString(map, 'station', 'kitchen'),
    unitBaseCents: jsonInt(map, 'unit_base_cents'),
    modifiersCents: jsonInt(map, 'modifiers_cents'),
    quantity: jsonInt(map, 'quantity', 1),
    course: jsonString(map, 'course'),
    notes: jsonString(map, 'notes'),
    optionIds: jsonStringList(map['option_ids']),
    modifierNames: jsonStringList(map['modifier_names']),
  );
}

const List<(String, String)> kCourseOptions = [
  ('', 'Sem fase'),
  ('starter', 'Entrada'),
  ('main', 'Prato'),
  ('dessert', 'Sobremesa'),
  ('drink', 'Bebida'),
];

const List<String> kQuickOrderNotes = [
  'Sem cebola',
  'Bem passado',
  'Mal passado',
  'Ao ponto',
  'Sem gelo',
  'Para partilhar',
  'Sem sal',
  'Urgente',
];

String tableLookupKey(String raw) {
  var value = raw.trim().toLowerCase();
  if (value.isEmpty) return '';
  value = value.replaceFirst(RegExp(r'^(mesa|table)\s*'), '');
  value = value.replaceFirst(RegExp(r'^#\s*'), '');
  value = value.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  return value.replaceAll(RegExp(r'\s+'), ' ').trim();
}

int tableFilterBucket(Map<String, dynamic> t) {
  if (jsonBool(t, 'disabled')) return -1;
  final status = jsonString(t, 'status', 'free');
  if (status == 'merged' &&
      jsonString(t, 'merged_into_session_id').isNotEmpty) {
    return 4;
  }
  if (status == 'bill_requested') return 3;
  if (status == 'occupied') return 2;
  if (status == 'free') return 1;
  return 0;
}

String waiterRoleLabel(String role) => switch (role) {
  'owner' => 'Responsável',
  'manager' => 'Gerente',
  'waiter' => 'Empregado',
  'cashier' => 'Caixa',
  'kitchen' => 'Cozinha',
  'bar' => 'Bar',
  'kiosk' => 'Kiosk',
  '' => 'Sem função',
  _ => role,
};

String compactElapsed(dynamic raw) {
  final since = parseTime(raw);
  if (since == null) return '';
  final diff = DateTime.now().difference(since);
  if (diff.isNegative) return '';
  final mins = diff.inMinutes;
  if (mins < 1) return 'agora';
  if (mins < 60) return '${mins}m';
  final hours = diff.inHours;
  final rem = mins % 60;
  return rem == 0 ? '${hours}h' : '${hours}h${rem}m';
}

Color tableAccentColor(Map<String, dynamic> t) {
  final disabled = jsonBool(t, 'disabled');
  final status = jsonString(t, 'status', 'free');
  final isMerged =
      status == 'merged' && jsonString(t, 'merged_into_session_id').isNotEmpty;
  if (disabled) return PosColors.border;
  if (isMerged) return PosColors.textMuted;
  if (status == 'bill_requested') return PosColors.warning;
  if (status == 'occupied') return PosColors.blue;
  return PosColors.success;
}

Color tableSurfaceColor(Map<String, dynamic> t) {
  final disabled = jsonBool(t, 'disabled');
  final status = jsonString(t, 'status', 'free');
  final isMerged =
      status == 'merged' && jsonString(t, 'merged_into_session_id').isNotEmpty;
  if (disabled || isMerged) return PosColors.background;
  if (status == 'bill_requested') return const Color(0xFFFFFBEB);
  if (status == 'occupied') return const Color(0xFFF0F6FF);
  return PosColors.white;
}

/// Toggles a preset note token inside a comma-separated notes controller.
void toggleQuickNote(TextEditingController controller, String note) {
  final current = controller.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final matchIndex = current.indexWhere(
    (s) => s.toLowerCase() == note.toLowerCase(),
  );
  if (matchIndex >= 0) {
    current.removeAt(matchIndex);
  } else {
    current.add(note);
  }
  final next = current.join(', ');
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: next.length),
  );
}

bool hasQuickNote(String text, String note) {
  return text
      .split(',')
      .map((s) => s.trim().toLowerCase())
      .contains(note.toLowerCase());
}

Widget stationDot(String station, {double size = 8}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: station == 'bar' ? PosColors.warning : PosColors.blue,
      shape: BoxShape.circle,
    ),
  );
}

String shortStationLabel(String station) =>
    station == 'bar' ? 'Bar' : 'Cozinha';
