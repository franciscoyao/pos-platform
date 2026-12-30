import 'package:pos_core/pos_core.dart';

import '../../src/admin_sections.dart';
import '../../src/state/admin_session.dart';
import 'local_ai_client.dart';

/// Native Admin Control Gateway dispatcher.
/// Executes approved commands directly against Flutter app state instead of
/// simulating mouse clicks or keyboard events.
class AdminControlBridge {
  AdminControlBridge({
    required this.client,
    required this.session,
    required this.getCurrentSection,
    required this.navigateTo,
    this.onDateRangeChanged,
  });

  final LocalAiClient client;
  final AdminSession session;
  final AdminSection Function() getCurrentSection;
  final void Function(AdminSection section) navigateTo;
  final void Function(String? from, String? to)? onDateRangeChanged;

  Future<int> processPendingCommands() async {
    final pending = await client.listPendingCommands();
    var handled = 0;
    for (final cmd in pending) {
      final id = jsonString(cmd, 'id');
      final name = jsonString(cmd, 'command_name');
      final args = jsonMap(cmd['args']);
      try {
        final result = await execute(name, args);
        await client.ackCommand(id, ok: true, result: result);
        handled++;
      } catch (error) {
        await client.ackCommand(id, ok: false, result: {'error': error.toString()});
      }
    }
    return handled;
  }

  Future<Map<String, dynamic>> execute(String name, Map<String, dynamic> args) async {
    switch (name) {
      case 'get_current_screen':
        return {'screen': getCurrentSection().name, 'label': getCurrentSection().label};
      case 'navigate_to':
        final raw = jsonString(args, 'section');
        final target = AdminSection.values.firstWhere(
          (s) => s.name.toLowerCase() == raw.toLowerCase() || s.label.toLowerCase() == raw.toLowerCase(),
          orElse: () => throw ArgumentError('Unknown admin section: $raw'),
        );
        navigateTo(target);
        return {'navigated_to': target.name};
      case 'select_restaurant':
        final restId = jsonString(args, 'restaurant_id');
        if (restId.isEmpty) throw ArgumentError('restaurant_id is required');
        await session.selectRestaurant(restId);
        return {'selected_restaurant_id': restId};
      case 'set_date_range':
        onDateRangeChanged?.call(args['from']?.toString(), args['to']?.toString());
        return {'from': args['from'], 'to': args['to']};
      case 'get_dashboard_data':
        final restId = session.selectedRestaurantId;
        final data = await session.api.getJson(
          '/api/v1/dashboard',
          query: restId == null ? null : {'restaurantId': restId},
        );
        return jsonMap(data);
      case 'run_python_analysis':
        return client.runAnalysis(
          analysisType: jsonString(args, 'analysis_type', 'reconcile_sales'),
          restaurantId: session.selectedRestaurantId ?? '',
          payload: jsonMap(args['payload']),
        );
      case 'create_excel_report':
        return client.createWorkbook({
          'title': jsonString(args, 'title', 'POS Analysis Report'),
          if (args['summary_rows'] is List) 'summary_rows': args['summary_rows'],
          if (args['supplier_rows'] is List) 'supplier_rows': args['supplier_rows'],
        });
      case 'preview_formula_change':
        return {'formulas': await client.listFormulas()};
      case 'preview_shopping_list':
        return {'sync': await client.syncStatus()};
      case 'apply_shopping_list_update':
        return client.syncPush(posApiBaseUrl: session.api.config.baseUrl, posApiToken: session.api.authToken);
      default:
        throw UnsupportedError('Unsupported admin control command: $name');
    }
  }
}
