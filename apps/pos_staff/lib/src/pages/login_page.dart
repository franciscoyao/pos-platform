import 'package:material_ui/material_ui.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

class StaffLoginPage extends StatefulWidget {
  const StaffLoginPage({super.key, required this.session});
  final StaffSession session;

  @override
  State<StaffLoginPage> createState() => _StaffLoginPageState();
}

class _StaffLoginPageState extends State<StaffLoginPage> {
  final _email = TextEditingController();
  final _pin = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _pin.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Indique o email e o PIN.')));
      return;
    }
    await widget.session.login(_email.text, _pin.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PosColors.darkNavy,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: PosCard(
              padding: const EdgeInsets.all(28),
              child: ListenableBuilder(
                listenable: widget.session,
                builder: (context, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.point_of_sale_rounded, size: 42, color: PosColors.blue),
                    const SizedBox(height: 12),
                    Text('POS Staff', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    const Text('Entre com o email e PIN fornecidos pelo responsável.', textAlign: TextAlign.center, style: TextStyle(color: PosColors.textSecondary)),
                    const SizedBox(height: 20),
                    if (widget.session.loginError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PosErrorMessage(
                          title: widget.session.loginError == StaffSession.managerLoginError ? 'Acesso restrito' : 'Não foi possível entrar',
                          message: widget.session.loginError!,
                        ),
                      ),
                    labeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
                    labeledField(label: 'PIN', controller: _pin, keyboardType: TextInputType.number),
                    const SizedBox(height: 8),
                    PosButton(
                      label: 'Entrar',
                      icon: Icons.login_rounded,
                      expand: true,
                      size: PosButtonSize.large,
                      isLoading: widget.session.busy,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

