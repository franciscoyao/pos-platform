import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

class _HourRow {
  _HourRow(this.day, this.service, this.opens, this.closes, this.closed);
  final int day;
  final String service;
  TextEditingController opens;
  TextEditingController closes;
  bool closed;
}

const _weekdayOrder = [1, 2, 3, 4, 5, 6, 0];
const _dayNames = {
  0: 'Domingo',
  1: 'Segunda',
  2: 'Terça',
  3: 'Quarta',
  4: 'Quinta',
  5: 'Sexta',
  6: 'Sábado',
};

/// First-run wizard shown when the database has no organization yet.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.session});

  final AdminSession session;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _orgName = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPin = TextEditingController();
  final _restName = TextEditingController();
  final _restAddress = TextEditingController();
  final _restPhone = TextEditingController();
  final _restEmail = TextEditingController();
  final _currency = TextEditingController(text: 'EUR');
  final _timezone = TextEditingController(text: 'Europe/Lisbon');
  bool _takeaway = true;
  bool _reservations = true;
  bool _qrOrdering = true;
  bool _saving = false;
  String? _error;

  late final List<_HourRow> _hours;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _hours = [
      for (final day in _weekdayOrder) ...[
        _HourRow(
          day,
          'lunch',
          TextEditingController(text: '12:00'),
          TextEditingController(text: '15:00'),
          day == 0,
        ),
        _HourRow(
          day,
          'dinner',
          TextEditingController(text: '19:00'),
          TextEditingController(text: '23:00'),
          day == 0,
        ),
      ],
    ];
  }

  @override
  void dispose() {
    for (final c in [
      _orgName,
      _ownerName,
      _ownerEmail,
      _ownerPin,
      _restName,
      _restAddress,
      _restPhone,
      _restEmail,
      _currency,
      _timezone,
    ]) {
      c.dispose();
    }
    for (final h in _hours) {
      h.opens.dispose();
      h.closes.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final timeRegExp = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    final hours = <Map<String, dynamic>>[];
    for (final h in _hours) {
      if (!timeRegExp.hasMatch(h.opens.text.trim()) ||
          !timeRegExp.hasMatch(h.closes.text.trim())) {
        setState(
          () => _error =
              'Horas inválidas para ${_dayNames[h.day] ?? 'Dia ${h.day}'} (${h.service == 'lunch' ? 'almoço' : 'jantar'}). Use HH:MM.',
        );
        _step = 1;
        return;
      }
      hours.add({
        'day_of_week': h.day,
        'service': h.service,
        'opens_at': h.opens.text.trim(),
        'closes_at': h.closes.text.trim(),
        'closed': h.closed,
      });
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final resp = jsonMap(
        await widget.session.api.postJson(
          '/api/v1/setup',
          body: {
            'organization_name': _orgName.text.trim(),
            'owner_name': _ownerName.text.trim(),
            'owner_email': _ownerEmail.text.trim(),
            'owner_pin': _ownerPin.text.trim(),
            'restaurant': {
              'name': _restName.text.trim(),
              'address': _restAddress.text.trim(),
              'phone': _restPhone.text.trim(),
              'email': _restEmail.text.trim(),
              'currency': _currency.text.trim().toUpperCase(),
              'timezone': _timezone.text.trim().isEmpty
                  ? 'Europe/Lisbon'
                  : _timezone.text.trim(),
              'takeaway_enabled': _takeaway,
              'reservations_enabled': _reservations,
              'qr_ordering_enabled': _qrOrdering,
              'opening_hours': hours,
            },
          },
        ),
      );
      await widget.session.completeAuthentication(resp);
    } on PosApiException catch (error) {
      setState(() => _error = error.message);
    } catch (error) {
      setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PosColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: PosCard(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          color: PosColors.blue,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Configuração inicial',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        PosStatusBadge(
                          label: 'Passo ${_step + 1} de 2',
                          tone: PosBadgeTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sem dados de demonstração. Crie a sua organização, proprietário e primeiro restaurante.',
                      style: TextStyle(color: PosColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    if (_error != null) ...[
                      PosErrorMessage(message: _error!),
                      const SizedBox(height: 12),
                    ],
                    if (_step == 0)
                      ..._buildAccountStep()
                    else
                      ..._buildRestaurantStep(),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (_step == 1)
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => setState(() => _step = 0),
                            child: const Text('Voltar'),
                          ),
                        const SizedBox(width: 8),
                        if (_step == 0)
                          FilledButton(
                            onPressed: () {
                              if (_formKey.currentState?.validate() ?? false) {
                                setState(() => _step = 1);
                              }
                            },
                            child: const Text('Continuar'),
                          )
                        else
                          PosButton(
                            label: 'Criar restaurante e concluir',
                            icon: Icons.check_rounded,
                            isLoading: _saving,
                            onPressed: _saving ? null : _submit,
                          ),
                      ],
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

  List<Widget> _buildAccountStep() {
    return [
      Text(
        'Organização e proprietário',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      labeledField(label: 'Nome da organização', controller: _orgName),
      labeledField(label: 'Nome do proprietário', controller: _ownerName),
      labeledField(
        label: 'Email do proprietário',
        controller: _ownerEmail,
        hint: 'owner@example.com',
      ),
      labeledField(
        label: 'PIN do proprietário',
        controller: _ownerPin,
        obscure: true,
        helper: 'Usado para iniciar sessão. Mínimo 4 dígitos.',
      ),
    ];
  }

  List<Widget> _buildRestaurantStep() {
    return [
      Text(
        'Primeiro restaurante',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      labeledField(label: 'Nome do restaurante', controller: _restName),
      labeledField(label: 'Endereço', controller: _restAddress),
      Row(
        children: [
          Expanded(
            child: labeledField(label: 'Telefone', controller: _restPhone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: labeledField(
              label: 'Email do restaurante',
              controller: _restEmail,
            ),
          ),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: labeledField(label: 'Moeda', controller: _currency),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: labeledField(label: 'Fuso horário', controller: _timezone),
          ),
        ],
      ),
      Wrap(
        spacing: 16,
        children: [
          FilterChip(
            label: const Text('Takeaway'),
            selected: _takeaway,
            onSelected: (v) => setState(() => _takeaway = v),
          ),
          FilterChip(
            label: const Text('Reservas'),
            selected: _reservations,
            onSelected: (v) => setState(() => _reservations = v),
          ),
          FilterChip(
            label: const Text('Pedidos por QR'),
            selected: _qrOrdering,
            onSelected: (v) => setState(() => _qrOrdering = v),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Horário de funcionamento (almoço e jantar)',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 8),
      for (final day in _weekdayOrder) _dayHoursRow(day),
    ];
  }

  Widget _dayHoursRow(int day) {
    final rows = _hours.where((h) => h.day == day).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_dayNames[day] ?? 'Dia $day'),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 64,
                          child: Text(
                            row.service == 'lunch' ? 'Almoço' : 'Jantar',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        SizedBox(
                          width: 78,
                          child: TextField(
                            controller: row.opens,
                            decoration: const InputDecoration(
                              labelText: 'Abre',
                              isDense: true,
                            ),
                            enabled: !row.closed,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 78,
                          child: TextField(
                            controller: row.closes,
                            decoration: const InputDecoration(
                              labelText: 'Fecha',
                              isDense: true,
                            ),
                            enabled: !row.closed,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Checkbox(
                          value: row.closed,
                          onChanged: (v) =>
                              setState(() => row.closed = v ?? false),
                        ),
                        const Text('Fechado', style: TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
