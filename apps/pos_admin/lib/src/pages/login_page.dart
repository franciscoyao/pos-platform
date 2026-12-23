import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.session});

  final AdminSession session;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pin = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _pin.text.trim().isEmpty) {
      setState(() => _error = 'Introduza o email e o PIN.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.session.login(_email.text, _pin.text);
    } on PosApiException catch (error) {
      setState(() => _error = error.message);
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final org = widget.session.organizationName;
    return Scaffold(
      backgroundColor: PosColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: PosCard(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.storefront_rounded, color: PosColors.blue, size: 34),
                  const SizedBox(height: 12),
                  Text('POS Platform Admin', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    org == null || org.isEmpty ? 'Inicie sessão com o seu email e PIN.' : '$org — inicie sessão com email e PIN.',
                    style: const TextStyle(color: PosColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) ...[PosErrorMessage(message: _error!), const SizedBox(height: 12)],
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pin,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'PIN'),
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: PosButton(
                      label: 'Entrar',
                      icon: Icons.login_rounded,
                      isLoading: _busy,
                      onPressed: _busy ? null : _login,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('API: ${widget.session.api.config.baseUrl}', style: const TextStyle(fontSize: 11.5, color: PosColors.textMuted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
