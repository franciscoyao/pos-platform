import 'package:pos_core/pos_core.dart';

/// Client for the local Python FastAPI workstation service (127.0.0.1:8765).
/// Reuses [PosApi] so no duplicate HTTP dependency or timeout logic is needed.
class LocalAiClient {
  LocalAiClient({String? baseUrl, String? token})
      : _api = PosApi(
          config: PosApiConfig(
            baseUrl: baseUrl ??
                const String.fromEnvironment(
                  'AI_LOCAL_BASE_URL',
                  defaultValue: 'http://127.0.0.1:8765',
                ),
            requestTimeout: const Duration(seconds: 20),
          ),
        ) {
    final envToken = token ?? const String.fromEnvironment('AI_LOCAL_TOKEN');
    if (envToken.isNotEmpty) {
      _api.authToken = envToken;
    }
  }

  final PosApi _api;

  String get baseUrl => _api.config.baseUrl;

  Future<Map<String, dynamic>> health() async =>
      jsonMap(await _api.getJson('/local/v1/health'));

  Future<Map<String, dynamic>> aiQuery({
    required String prompt,
    String? providerId,
    bool allowExternal = false,
    Map<String, dynamic>? contextData,
  }) async =>
      jsonMap(await _api.postJson('/local/v1/ai/query', body: {
        'prompt': prompt,
        if (providerId != null && providerId.isNotEmpty) 'provider_id': providerId,
        'allow_external': allowExternal,
        'context_data': contextData ?? const <String, dynamic>{},
      }));

  Future<List<Map<String, dynamic>>> listProviders() async =>
      jsonMapList(await _api.getJson('/local/v1/ai/providers'));

  Future<Map<String, dynamic>> saveProvider(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/ai/providers', body: body));

  Future<void> deleteProvider(String id) async {
    await _api.deleteJson('/local/v1/ai/providers/$id');
  }

  Future<Map<String, dynamic>> listToolsAndAgents() async =>
      jsonMap(await _api.getJson('/local/v1/ai/tools'));

  Future<Map<String, dynamic>> runAnalysis({
    required String analysisType,
    String restaurantId = '',
    Map<String, dynamic> payload = const {},
  }) async =>
      jsonMap(await _api.postJson('/local/v1/analysis/run', body: {
        'analysis_type': analysisType,
        'restaurant_id': restaurantId,
        'payload': payload,
      }));

  Future<List<Map<String, dynamic>>> listAnalysisResults() async =>
      jsonMapList(await _api.getJson('/local/v1/analysis/results'));

  Future<Map<String, dynamic>> validateSql({
    required String sql,
    required String restaurantId,
    String? fromDate,
    String? toDate,
  }) async =>
      jsonMap(await _api.postJson('/local/v1/analysis/sql', body: {
        'sql': sql,
        'restaurant_id': restaurantId,
        if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
        if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
      }));

  Future<List<Map<String, dynamic>>> listFormulas() async =>
      jsonMapList(await _api.getJson('/local/v1/formulas'));

  Future<Map<String, dynamic>> createFormula(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/formulas/create', body: body));

  Future<Map<String, dynamic>> testFormula({
    required String versionId,
    required List<double> series,
    int minTrainWindow = 4,
    int leadTimeDays = 1,
  }) async =>
      jsonMap(await _api.postJson('/local/v1/formulas/test', body: {
        'version_id': versionId,
        'series': series,
        'min_train_window': minTrainWindow,
        'lead_time_days': leadTimeDays,
      }));

  Future<Map<String, dynamic>> activateFormula({
    required String versionId,
    bool approved = false,
  }) async =>
      jsonMap(await _api.postJson('/local/v1/formulas/activate', body: {
        'version_id': versionId,
        'approved': approved,
      }));

  Future<Map<String, dynamic>> rollbackFormula(String formulaId) async =>
      jsonMap(await _api.postJson('/local/v1/formulas/rollback', body: {
        'formula_id': formulaId,
      }));

  Future<Map<String, dynamic>> listModels() async =>
      jsonMap(await _api.getJson('/local/v1/models/versions'));

  Future<Map<String, dynamic>> trainModel(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/models/train', body: body));

  Future<Map<String, dynamic>> listTasksAndAgents() async =>
      jsonMap(await _api.getJson('/local/v1/automation/tasks'));

  Future<Map<String, dynamic>> pauseTask(String taskId, bool paused) async =>
      jsonMap(await _api.postJson('/local/v1/automation/pause', body: {
        'task_id': taskId,
        'paused': paused,
      }));

  Future<List<Map<String, dynamic>>> listApprovals() async =>
      jsonMapList(await _api.getJson('/local/v1/automation/approvals'));

  Future<Map<String, dynamic>> resolveApproval(String id, bool approve) async =>
      jsonMap(await _api.postJson('/local/v1/automation/approvals/$id/resolve', body: {
        'approve': approve,
        'resolved_by': 'admin',
      }));

  Future<List<Map<String, dynamic>>> listWorkbooks() async =>
      jsonMapList(await _api.getJson('/local/v1/excel/workbooks'));

  Future<Map<String, dynamic>> createWorkbook(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/excel/create', body: body));

  Future<Map<String, dynamic>> validateWorkbook(String path) async =>
      jsonMap(await _api.postJson('/local/v1/excel/validate', body: {'path': path}));

  Future<Map<String, dynamic>> comparePrices(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/price-intelligence/compare', body: body));

  Future<Map<String, dynamic>> optimisePurchasing(Map<String, dynamic> body) async =>
      jsonMap(await _api.postJson('/local/v1/purchasing/optimise', body: body));

  Future<Map<String, dynamic>> syncPull({
    required String restaurantId,
    required String posApiBaseUrl,
    String? posApiToken,
    String? fromDate,
    String? toDate,
  }) async =>
      jsonMap(await _api.postJson('/local/v1/sync/pull', body: {
        'restaurant_id': restaurantId,
        'pos_api_base_url': posApiBaseUrl,
        'pos_api_token': ?posApiToken,
        'from_date': ?fromDate,
        'to_date': ?toDate,
      }));

  Future<Map<String, dynamic>> syncPush({
    required String posApiBaseUrl,
    String? posApiToken,
  }) async {
    final query = <String, String>{'pos_api_base_url': posApiBaseUrl};
    if (posApiToken != null && posApiToken.isNotEmpty) {
      query['pos_api_token'] = posApiToken;
    }
    return jsonMap(await _api.request('POST', '/local/v1/sync/push', query: query, body: const <String, dynamic>{}));
  }

  Future<Map<String, dynamic>> syncStatus() async =>
      jsonMap(await _api.getJson('/local/v1/sync/status'));

  Future<List<Map<String, dynamic>>> listPendingCommands() async =>
      jsonMapList(await _api.getJson('/local/v1/app-control/commands'));

  Future<void> ackCommand(String id, {required bool ok, Map<String, dynamic>? result}) async {
    await _api.postJson('/local/v1/app-control/commands/$id/ack', body: {
      'ok': ok,
      'result': result ?? const <String, dynamic>{},
    });
  }

  Future<List<Map<String, dynamic>>> listAudit({int limit = 100}) async =>
      jsonMapList(await _api.getJson('/local/v1/audit', query: {'limit': '$limit'}));

  void close() => _api.close();
}
