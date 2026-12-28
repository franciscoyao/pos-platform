import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/pos_core.dart';
import 'package:pos_core/src/ops/waiter/waiter_models.dart';

void main() {
  group('BasketItem', () {
    test('unit, line totals and plain flag', () {
      final item = BasketItem(
        productId: 'p1',
        name: 'Picanha',
        station: 'kitchen',
        unitBaseCents: 2500,
        modifiersCents: 150,
        quantity: 2,
        course: '',
        notes: '',
        optionIds: const [],
        modifierNames: const [],
      );
      expect(item.unitCents, 2650);
      expect(item.lineTotal, 5300);
      expect(item.isPlain, isTrue);

      item.course = 'main';
      expect(item.isPlain, isFalse);
      item.course = '';
      item.notes = 'Mal passado';
      expect(item.isPlain, isFalse);
    });

    test('JSON round-trip preserves fields and defaults', () {
      final item = BasketItem(
        productId: 'p1',
        name: 'Vinho',
        station: 'bar',
        unitBaseCents: 500,
        modifiersCents: 0,
        quantity: 3,
        course: 'drink',
        notes: 'Sem gelo',
        optionIds: const ['o1'],
        modifierNames: const ['Chilled'],
      );
      final decoded = BasketItem.fromJson(item.toJson());
      expect(decoded.productId, 'p1');
      expect(decoded.name, 'Vinho');
      expect(decoded.station, 'bar');
      expect(decoded.unitBaseCents, 500);
      expect(decoded.modifiersCents, 0);
      expect(decoded.quantity, 3);
      expect(decoded.course, 'drink');
      expect(decoded.notes, 'Sem gelo');
      expect(decoded.optionIds, ['o1']);
      expect(decoded.modifierNames, ['Chilled']);

      final minimal = BasketItem.fromJson({'product_id': 'p2'});
      expect(minimal.station, 'kitchen');
      expect(minimal.quantity, 1);
      expect(minimal.optionIds, isEmpty);
      expect(minimal.modifierNames, isEmpty);
    });
  });

  group('tableLookupKey', () {
    test('normalizes prefixes, zeros and whitespace', () {
      expect(tableLookupKey(' Mesa 07 '), '7');
      expect(tableLookupKey('TABLE #05'), '5');
      expect(tableLookupKey('table   12'), '12');
      expect(tableLookupKey('#003'), '3');
      expect(tableLookupKey('0'), '0');
      expect(tableLookupKey('   '), '');
      expect(tableLookupKey('Sala 2'), 'sala 2');
      expect(tableLookupKey('Mesa A1'), 'a1');
    });
  });

  group('tableFilterBucket', () {
    test('orders bucket priority and defaults', () {
      expect(tableFilterBucket({'disabled': true, 'status': 'free'}), -1);
      expect(
        tableFilterBucket({
          'status': 'merged',
          'merged_into_session_id': 's1',
        }),
        4,
      );
      expect(tableFilterBucket({'status': 'merged'}), 0);
      expect(tableFilterBucket({'status': 'bill_requested'}), 3);
      expect(tableFilterBucket({'status': 'occupied'}), 2);
      expect(tableFilterBucket({'status': 'free'}), 1);
      expect(tableFilterBucket({}), 1);
      expect(tableFilterBucket({'status': 'unknown'}), 0);
    });
  });

  group('labels and colors', () {
    test('waiterRoleLabel maps known roles and passes through unknown', () {
      expect(waiterRoleLabel('owner'), 'Responsável');
      expect(waiterRoleLabel('manager'), 'Gerente');
      expect(waiterRoleLabel('waiter'), 'Empregado');
      expect(waiterRoleLabel('cashier'), 'Caixa');
      expect(waiterRoleLabel('kitchen'), 'Cozinha');
      expect(waiterRoleLabel('bar'), 'Bar');
      expect(waiterRoleLabel('kiosk'), 'Kiosk');
      expect(waiterRoleLabel(''), 'Sem função');
      expect(waiterRoleLabel('runner'), 'runner');
    });

    test('shortStationLabel and stationDot', () {
      expect(shortStationLabel('bar'), 'Bar');
      expect(shortStationLabel('kitchen'), 'Cozinha');
      expect(shortStationLabel(''), 'Cozinha');

      final barDot = stationDot('bar') as Container;
      final decoration = barDot.decoration! as BoxDecoration;
      expect(decoration.color, PosColors.warning);
      expect(decoration.shape, BoxShape.circle);
      expect(barDot.constraints!.maxWidth, 8);
      expect(barDot.constraints!.maxHeight, 8);

      final kitchenDot = stationDot('kitchen', size: 12) as Container;
      final kitchenDecoration = kitchenDot.decoration! as BoxDecoration;
      expect(kitchenDecoration.color, PosColors.blue);
      expect(kitchenDot.constraints!.maxWidth, 12);
    });

    test('table accent and surface colors follow status', () {
      expect(tableAccentColor({'status': 'free'}), PosColors.success);
      expect(tableAccentColor({'status': 'occupied'}), PosColors.blue);
      expect(tableAccentColor({'status': 'bill_requested'}), PosColors.warning);
      expect(
        tableAccentColor({'status': 'merged', 'merged_into_session_id': 's'}),
        PosColors.textMuted,
      );
      expect(tableAccentColor({'disabled': true}), PosColors.border);
      expect(tableSurfaceColor({'status': 'free'}), PosColors.white);
      expect(
        tableSurfaceColor({'status': 'occupied'}),
        const Color(0xFFF0F6FF),
      );
      expect(
        tableSurfaceColor({'status': 'bill_requested'}),
        const Color(0xFFFFFBEB),
      );
      expect(
        tableSurfaceColor({'status': 'merged', 'merged_into_session_id': 's'}),
        PosColors.background,
      );
      expect(tableSurfaceColor({'disabled': true}), PosColors.background);
    });
  });

  group('quick notes', () {
    test('toggleQuickNote adds, removes case-insensitively and moves cursor', () {
      final controller = TextEditingController();
      toggleQuickNote(controller, 'Sem cebola');
      expect(controller.text, 'Sem cebola');
      expect(controller.selection.baseOffset, controller.text.length);

      toggleQuickNote(controller, 'Mal passado');
      expect(controller.text, 'Sem cebola, Mal passado');

      toggleQuickNote(controller, 'sem cebola');
      expect(controller.text, 'Mal passado');

      toggleQuickNote(controller, 'Mal passado');
      expect(controller.text, '');
      expect(controller.selection.baseOffset, 0);
      controller.dispose();
    });

    test('toggleQuickNote normalizes existing whitespace', () {
      final controller = TextEditingController(text: '  Sem sal ,  Urgente ');
      toggleQuickNote(controller, 'Urgente');
      expect(controller.text, 'Sem sal');
      controller.dispose();
    });

    test('hasQuickNote matches trimmed comma-separated tokens', () {
      expect(hasQuickNote('Sem cebola, Mal passado', 'mal passado'), isTrue);
      expect(hasQuickNote('Sem cebola', 'Urgente'), isFalse);
      expect(hasQuickNote('', 'Sem sal'), isFalse);
    });
  });

  group('compactElapsed', () {
    String ago(Duration d) =>
        DateTime.now().toUtc().subtract(d).toIso8601String();

    test('formats recent, minute and hour durations', () {
      expect(compactElapsed(null), '');
      expect(compactElapsed('not-a-date'), '');
      expect(compactElapsed(DateTime.now().add(const Duration(minutes: 5))), '');
      expect(compactElapsed(DateTime.now()), 'agora');
      expect(compactElapsed(ago(const Duration(minutes: 5))), '5m');
      expect(compactElapsed(ago(const Duration(hours: 2))), '2h');
      expect(compactElapsed(ago(const Duration(hours: 2, minutes: 5))), '2h5m');
    });
  });
}
