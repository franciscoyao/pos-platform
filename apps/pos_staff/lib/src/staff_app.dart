import 'package:material_ui/material_ui.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

import 'pages/login_page.dart';
import 'staff_shell.dart';

class PosStaffApp extends StatefulWidget {
  const PosStaffApp({super.key, this.api, this.database, this.pollInterval});

  final PosApi? api;
  final AppDatabase? database;
  final Duration? pollInterval;

  @override
  State<PosStaffApp> createState() => _PosStaffAppState();
}

class _PosStaffAppState extends State<PosStaffApp> {
  late final PosApi _api;
  late final AppDatabase _database;
  late final bool _ownsApi;
  late final bool _ownsDatabase;
  late final ApiConnectionMonitor _monitor;
  late final StaffSession _session;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _ownsDatabase = widget.database == null;
    _api = widget.api ?? PosApi(config: PosApiConfig.fromEnvironment());
    _database = widget.database ?? openAppDatabase(name: 'pos_staff');
    _monitor = ApiConnectionMonitor(api: _api, pollInterval: widget.pollInterval);
    _monitor.start();
    _session = StaffSession(api: _api, database: _database);
    _session.initialize();
  }

  @override
  void dispose() {
    _monitor.dispose();
    _session.dispose();
    if (_ownsApi) _api.close();
    if (_ownsDatabase) _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Platform Staff',
      debugShowCheckedModeBanner: false,
      theme: PosTheme.light(),
      home: ListenableBuilder(
        listenable: _session,
        builder: (context, _) {
          if (!_session.ready) {
            return const Scaffold(
              backgroundColor: PosColors.background,
              body: Center(child: PosLoadingIndicator(label: 'A iniciar terminal…')),
            );
          }
          if (_session.startupError != null && !_session.authenticated) {
            return Scaffold(
              backgroundColor: PosColors.background,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: PosErrorMessage(
                    message: _session.startupError!,
                    onRetry: _session.initialize,
                  ),
                ),
              ),
            );
          }
          if (!_session.authenticated) {
            return StaffLoginPage(session: _session);
          }
          return StaffShell(session: _session, monitor: _monitor);
        },
      ),
    );
  }
}
