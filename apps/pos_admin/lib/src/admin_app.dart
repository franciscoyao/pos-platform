import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import 'admin_shell.dart';
import 'pages/login_page.dart';
import 'pages/setup_page.dart';
import 'state/admin_session.dart';

/// Root widget of the POS Platform Admin app.
///
/// Runs the first-time setup wizard when the database is empty, otherwise
/// requires owner/staff email+PIN login. All data comes from the Go API.
class PosAdminApp extends StatefulWidget {
  const PosAdminApp({
    super.key,
    this.api,
    this.database,
    this.pollInterval,
  });

  final PosApi? api;
  final AppDatabase? database;
  final Duration? pollInterval;

  @override
  State<PosAdminApp> createState() => _PosAdminAppState();
}

class _PosAdminAppState extends State<PosAdminApp> {
  late final PosApi _api;
  late final bool _ownsApi;
  late final AppDatabase _database;
  late final bool _ownsDatabase;
  late final ApiConnectionMonitor _monitor;
  late final AdminSession _session;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? PosApi(config: PosApiConfig.fromEnvironment());
    _ownsDatabase = widget.database == null;
    _database = widget.database ?? openAppDatabase(name: 'pos_admin');
    _monitor = ApiConnectionMonitor(api: _api, pollInterval: widget.pollInterval);
    _monitor.start();
    _session = AdminSession(api: _api, database: _database);
    _session.initialize();
  }

  @override
  void dispose() {
    _session.dispose();
    _monitor.dispose();
    if (_ownsApi) _api.close();
    if (_ownsDatabase) _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Platform Admin',
      debugShowCheckedModeBanner: false,
      theme: PosTheme.light(),
      home: ListenableBuilder(
        listenable: _session,
        builder: (context, _) {
          final session = _session;
          if (!session.ready) {
            return const Scaffold(
              backgroundColor: PosColors.background,
              body: Center(child: PosLoadingIndicator(label: 'A carregar…')),
            );
          }
          if (session.startupError != null && !session.isAuthenticated) {
            return Scaffold(
              backgroundColor: PosColors.background,
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: PosErrorMessage(
                    title: 'Não foi possível ligar à API',
                    message: session.startupError!,
                    onRetry: session.initialize,
                    retryLabel: 'Tentar novamente',
                  ),
                ),
              ),
            );
          }
          if (session.needsSetup) return SetupPage(session: session);
          if (!session.isAuthenticated) return LoginPage(session: session);
          return AdminShell(api: _api, monitor: _monitor, session: session);
        },
      ),
    );
  }
}
