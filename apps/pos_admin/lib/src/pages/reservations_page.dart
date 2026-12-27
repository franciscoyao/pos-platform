import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

const _statuses = [
  'pending',
  'confirmed',
  'seated',
  'completed',
  'cancelled',
  'no_show',
];

String _statusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'Pendente';
    case 'confirmed':
      return 'Confirmada';
    case 'seated':
      return 'Sentada';
    case 'completed':
      return 'Concluída';
    case 'cancelled':
      return 'Cancelada';
    case 'no_show':
      return 'Não compareceu';
    default:
      return status;
  }
}

PosBadgeTone _statusTone(String status) {
  switch (status) {
    case 'pending':
      return PosBadgeTone.warning;
    case 'confirmed':
      return PosBadgeTone.success;
    case 'seated':
      return PosBadgeTone.info;
    case 'cancelled':
    case 'no_show':
      return PosBadgeTone.error;
    default:
      return PosBadgeTone.neutral;
  }
}

String _todayString() {
  final n = DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

String _addDaysString(String date, int days) {
  final base = DateTime.tryParse(date) ?? DateTime.now();
  final next = base.add(Duration(days: days));
  return '${next.year.toString().padLeft(4, '0')}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}';
}

class ReservationsPage extends StatefulWidget {
  const ReservationsPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends State<ReservationsPage> with AutoRefreshMixin<ReservationsPage> {
  final _fromCtrl = TextEditingController(text: _todayString());
  final _toCtrl = TextEditingController(
    text: _addDaysString(_todayString(), 7),
  );
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  List<Map<String, dynamic>> _reservations = [];
  List<Map<String, dynamic>> _blocks = [];
  List<Map<String, dynamic>> _tables = [];
  bool _loading = true;
  String? _error;
  String _status = '';
  bool _calendarView = false;
  String? _lastRestaurantId;
  int _loadSeq = 0;

  AdminSession get _session => widget.session;
  PosApi get _api => widget.session.api;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
    _reload();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _session.removeListener(_onSession);
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSession() {
    if (mounted) _reload();
  }

  @override
  Future<void> autoRefresh() => _reload(silent: true);

  Future<void> _reload({bool silent = false}) async {
    final rest = _session.selectedRestaurantId;
    final seq = ++_loadSeq;
    if (rest == null) {
      if (mounted) {
        setState(() {
          _reservations = [];
          _blocks = [];
          _tables = [];
          _loading = false;
          _error = null;
        });
      }
      return;
    }
    if (_lastRestaurantId != rest) {
      _lastRestaurantId = rest;
      _fromCtrl.text = _todayString();
      _toCtrl.text = _addDaysString(_todayString(), 7);
      _status = '';
      _searchCtrl.clear();
    }
    if (mounted && !silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final query = <String, String>{
        'from': _fromCtrl.text.trim(),
        'to': _toCtrl.text.trim(),
      };
      if (_status.isNotEmpty) query['status'] = _status;
      if (_searchCtrl.text.trim().isNotEmpty) {
        query['search'] = _searchCtrl.text.trim();
      }
      final results = await Future.wait([
        _api.getJson('/api/v1/restaurants/$rest/reservations', query: query),
        _api.getJson('/api/v1/restaurants/$rest/reservation-blocks'),
        _api.getJson('/api/v1/restaurants/$rest/floor'),
      ]);
      if (!mounted || seq != _loadSeq) return;
      final floor = jsonMap(results[2]);
      setState(() {
        _reservations = jsonMapList(results[0]);
        _blocks = jsonMapList(results[1]);
        _tables = jsonMapList(floor['zones'])
            .expand((z) => jsonMapList(z['tables']))
            .toList();
        _error = null;
      });
    } on PosApiException catch (e) {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted && seq == _loadSeq && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () => _reload());
  }

  String _tableNames(Map<String, dynamic> r) {
    final tables = jsonMapList(r['tables']);
    if (tables.isEmpty) return 'Sem mesa';
    return tables.map((t) => jsonString(t, 'label')).join(', ');
  }

  String _localDate(Map<String, dynamic> r) {
    final d = jsonString(r, 'local_date');
    if (d.isNotEmpty) return d;
    return jsonString(r, 'starts_at').split('T').first;
  }

  String _localTime(Map<String, dynamic> r) {
    final t = jsonString(r, 'local_time');
    if (t.isNotEmpty) return t;
    final raw = jsonString(r, 'starts_at');
    final parts = raw.split('T');
    return parts.length > 1 ? parts[1].substring(0, 5) : '';
  }

  String _timeLabel(Map<String, dynamic> r) {
    final date = _localDate(r);
    final time = _localTime(r);
    return date.isEmpty ? time : '$date $time';
  }

  Future<void> _postAction(
    Map<String, dynamic> r,
    String action, {
    Map<String, dynamic>? body,
  }) async {
    try {
      await _api.postJson(
        '/api/v1/reservations/${r['id']}/$action',
        body: body ?? {},
      );
      await _reload();
      if (mounted) {
        showSnack(context, 'Reserva ${jsonString(r, 'reference')} atualizada.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _confirm(Map<String, dynamic> r) => _postAction(r, 'confirm');

  Future<void> _noShow(Map<String, dynamic> r) async {
    final ok = await confirmDialog(
      context,
      title: 'Marcar não compareceu',
      message:
          'Marcar a reserva ${jsonString(r, 'reference')} como não compareceu?',
      confirmLabel: 'Não compareceu',
    );
    if (!ok) return;
    await _postAction(r, 'no-show');
  }

  Future<void> _cancel(Map<String, dynamic> r) async {
    final reason = await promptText(
      context,
      title: 'Cancelar reserva',
      label: 'Motivo (opcional)',
    );
    if (reason == null) return;
    await _postAction(r, 'cancel', body: {'reason': reason});
  }

  Future<void> _complete(Map<String, dynamic> r) => _postAction(r, 'complete');

  String get _restaurantName {
    final name = jsonString(_session.selectedRestaurant ?? {}, 'name');
    return name.isEmpty ? 'Restaurante selecionado' : name;
  }

  Widget _restaurantCard(BuildContext context) {
    final activeRestaurants = _session.restaurants
        .where((r) => !jsonBool(r, 'archived'))
        .toList();
    final rest = _session.selectedRestaurantId;
    return PosCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final info = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PosColors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: PosColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RESTAURANTE ATUAL',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: PosColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _restaurantName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'As reservas, bloqueios e mesas abaixo pertencem a este restaurante.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: PosColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          if (activeRestaurants.isEmpty) return info;
          final selectedId = activeRestaurants.any(
            (r) => jsonString(r, 'id') == rest,
          )
              ? rest!
              : jsonString(activeRestaurants.first, 'id');
          final narrow = constraints.maxWidth < 640;
          final selector = SizedBox(
            width: narrow ? constraints.maxWidth : 260,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Restaurante',
                isDense: true,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const Key('reservations-restaurant-selector'),
                  value: selectedId,
                  isDense: true,
                  isExpanded: true,
                  items: [
                    for (final r in activeRestaurants)
                      DropdownMenuItem(
                        value: jsonString(r, 'id'),
                        child: Text(
                          jsonString(r, 'name'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null &&
                        value != _session.selectedRestaurantId) {
                      _session.selectRestaurant(value);
                    }
                  },
                ),
              ),
            ),
          );
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [info, const SizedBox(height: 12), selector],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: info),
              const SizedBox(width: 16),
              selector,
            ],
          );
        },
      ),
    );
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final rest = _session.selectedRestaurantId;
    if (rest == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ReservationEditorDialog(
        api: _api,
        restaurantId: rest,
        existing: existing,
        tables: _tables,
        defaultDate: _fromCtrl.text.trim().isEmpty
            ? _todayString()
            : _fromCtrl.text.trim(),
      ),
    );
    if (saved == true && mounted) {
      showSnack(
        context,
        existing == null ? 'Reserva criada.' : 'Reserva atualizada.',
      );
      await _reload();
    }
  }

  Future<void> _addBlock() async {
    final rest = _session.selectedRestaurantId;
    if (rest == null) return;
    final start = TextEditingController();
    final end = TextEditingController();
    final reason = TextEditingController();
    var tableId = '';
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Bloquear período'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  const Text(
                    'Use timestamps ISO 8601 com fuso horário. O bloqueio impede reservas nas mesas indicadas.',
                    style: TextStyle(
                      fontSize: 12,
                      color: PosColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  labeledField(
                    label: 'Início (RFC3339)',
                    controller: start,
                    hint: '2027-01-10T19:00:00+00:00',
                  ),
                  labeledField(
                    label: 'Fim (RFC3339)',
                    controller: end,
                    hint: '2027-01-10T21:00:00+00:00',
                  ),
                  labeledField(label: 'Motivo', controller: reason),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: tableId,
                    decoration: const InputDecoration(labelText: 'Mesa'),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Todas as mesas'),
                      ),
                      for (final t in _tables)
                        DropdownMenuItem(
                          value: jsonString(t, 'id'),
                          child: Text('Mesa ${jsonString(t, 'label')}'),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => tableId = v ?? ''),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (start.text.trim().isEmpty || end.text.trim().isEmpty) {
                  setLocal(
                    () => error = 'Indique o início e o fim do bloqueio.',
                  );
                  return;
                }
                try {
                  await _api.postJson(
                    '/api/v1/restaurants/$rest/reservation-blocks',
                    body: {
                      'table_id': tableId.isEmpty ? null : tableId,
                      'starts_at': start.text.trim(),
                      'ends_at': end.text.trim(),
                      'reason': reason.text.trim(),
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      showSnack(context, 'Período bloqueado.');
      await _reload();
    }
  }

  Future<void> _deleteBlock(Map<String, dynamic> block) async {
    try {
      await _api.deleteJson('/api/v1/reservation-blocks/${block['id']}');
      await _reload();
      if (mounted) showSnack(context, 'Bloqueio removido.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = _session.selectedRestaurantId;
    if (rest == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosEmptyState(
          icon: Icons.event_seat_outlined,
          title: 'Sem restaurante',
          message: 'Selecione um restaurante para gerir reservas.',
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Reservas',
            subtitle: 'Calendário, lista, atribuição de mesas e bloqueios.',
            trailing: Wrap(
              spacing: 8,
              children: [
                PosButton(
                  label: _calendarView ? 'Lista' : 'Calendário',
                  icon: _calendarView
                      ? Icons.view_list_rounded
                      : Icons.calendar_month_rounded,
                  variant: PosButtonVariant.secondary,
                  onPressed: () =>
                      setState(() => _calendarView = !_calendarView),
                ),
                PosButton(
                  label: 'Novo bloqueio',
                  icon: Icons.block_rounded,
                  variant: PosButtonVariant.secondary,
                  onPressed: _addBlock,
                ),
                PosButton(
                  label: 'Nova reserva',
                  icon: Icons.add_rounded,
                  onPressed: () => _openEditor(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _restaurantCard(context),
          const SizedBox(height: 16),
          PosCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 150,
                  child: TextField(
                    controller: _fromCtrl,
                    decoration: const InputDecoration(
                      labelText: 'De (AAAA-MM-DD)',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _reload(),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    controller: _toCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Até (AAAA-MM-DD)',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _reload(),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem(value: '', child: Text('Todos')),
                      for (final s in _statuses)
                        DropdownMenuItem(
                          value: s,
                          child: Text(_statusLabel(s)),
                        ),
                    ],
                    onChanged: (v) {
                      setState(() => _status = v ?? '');
                      _reload();
                    },
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      labelText:
                          'Pesquisar nome, telefone, email ou referência',
                      isDense: true,
                    ),
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) => _reload(),
                  ),
                ),
                PosButton(
                  label: 'Aplicar',
                  icon: Icons.filter_alt_rounded,
                  variant: PosButtonVariant.secondary,
                  onPressed: _reload,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            PosErrorMessage(message: _error!, onRetry: _reload),
          if (_loading && _reservations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: PosLoadingIndicator(label: 'A carregar reservas…'),
            ),
          if (!_loading && _error == null && _reservations.isEmpty)
            const PosEmptyState(
              icon: Icons.event_available_outlined,
              title: 'Sem reservas neste período',
              message:
                  'As reservas criadas online ou pela equipa aparecem aqui.',
            ),
          if (_reservations.isNotEmpty)
            _calendarView ? _calendarList() : _reservationList(),
          const SizedBox(height: 20),
          _blocksSection(),
        ],
      ),
    );
  }

  Widget _reservationList() {
    return Column(
      children: [
        for (final r in _reservations)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _reservationCard(r),
          ),
      ],
    );
  }

  Widget _calendarList() {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final r in _reservations) {
      groups.putIfAbsent(_localDate(r), () => []).add(r);
    }
    final dates = groups.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final date in dates) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6),
            child: Text(
              date,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          for (final r
              in groups[date]!
                ..sort((a, b) => _localTime(a).compareTo(_localTime(b))))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _reservationCard(r, compactCalendar: true),
            ),
        ],
      ],
    );
  }

  Widget _reservationCard(
    Map<String, dynamic> r, {
    bool compactCalendar = false,
  }) {
    final status = jsonString(r, 'status');
    final notes = jsonString(r, 'notes');
    final canEdit = status == 'pending' || status == 'confirmed';
    return PosCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: compactCalendar ? 64 : 100,
                child: Text(
                  _timeLabel(r),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${jsonString(r, 'customer_name')} · ${jsonInt(r, 'party_size')} pessoas',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${jsonString(r, 'reference')} · ${jsonString(r, 'phone')} · ${_tableNames(r)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PosColors.textSecondary,
                      ),
                    ),
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(notes, style: const TextStyle(fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PosStatusBadge(
                label: _statusLabel(status),
                tone: _statusTone(status),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (status == 'pending')
                OutlinedButton(
                  onPressed: () => _confirm(r),
                  child: const Text('Confirmar'),
                ),
              if (canEdit)
                OutlinedButton(
                  onPressed: () => _openEditor(existing: r),
                  child: const Text('Editar'),
                ),
              if (canEdit)
                OutlinedButton(
                  onPressed: () => _cancel(r),
                  child: const Text('Cancelar'),
                ),
              if (canEdit)
                OutlinedButton(
                  onPressed: () => _noShow(r),
                  child: const Text('Não compareceu'),
                ),
              if (status == 'seated')
                OutlinedButton(
                  onPressed: () => _complete(r),
                  child: const Text('Concluir'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _blocksSection() {
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Períodos bloqueados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: _addBlock,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar bloqueio'),
              ),
            ],
          ),
          if (_blocks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Sem bloqueios registados.',
                style: TextStyle(color: PosColors.textSecondary),
              ),
            )
          else
            for (final b in _blocks)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${jsonString(b, 'reason').isEmpty ? 'Bloqueio' : jsonString(b, 'reason')} · '
                  '${jsonString(b, 'table_label').isEmpty ? 'Todas as mesas' : 'Mesa ${jsonString(b, 'table_label')}'}',
                ),
                subtitle: Text(
                  '${jsonString(b, 'starts_at')} → ${jsonString(b, 'ends_at')}',
                ),
                trailing: IconButton(
                  tooltip: 'Remover bloqueio',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteBlock(b),
                ),
              ),
        ],
      ),
    );
  }
}

class _AvailabilitySlot {
  _AvailabilitySlot({
    required this.startsAt,
    required this.label,
    required this.available,
  });
  final String startsAt;
  final String label;
  final bool available;
}

class _ReservationEditorDialog extends StatefulWidget {
  const _ReservationEditorDialog({
    required this.api,
    required this.restaurantId,
    required this.tables,
    required this.defaultDate,
    this.existing,
  });

  final PosApi api;
  final String restaurantId;
  final List<Map<String, dynamic>> tables;
  final String defaultDate;
  final Map<String, dynamic>? existing;

  @override
  State<_ReservationEditorDialog> createState() =>
      _ReservationEditorDialogState();
}

class _ReservationEditorDialogState extends State<_ReservationEditorDialog> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _notes;
  late final TextEditingController _date;
  late final TextEditingController _party;
  List<_AvailabilitySlot> _slots = [];
  String _selectedSlot = '';
  String _tableId = '';
  String _status = 'confirmed';
  bool _loadingSlots = false;
  String? _slotError;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing ?? <String, dynamic>{};
    _name = TextEditingController(text: jsonString(ex, 'customer_name'));
    _phone = TextEditingController(text: jsonString(ex, 'phone'));
    _email = TextEditingController(text: jsonString(ex, 'email'));
    _notes = TextEditingController(text: jsonString(ex, 'notes'));
    final date = jsonString(ex, 'local_date');
    _date = TextEditingController(
      text: date.isEmpty ? widget.defaultDate : date,
    );
    _party = TextEditingController(
      text:
          '${jsonInt(ex, 'party_size', 2) == 0 ? 2 : jsonInt(ex, 'party_size', 2)}',
    );
    _status = jsonString(ex, 'status').isEmpty
        ? 'confirmed'
        : jsonString(ex, 'status');
    if (_status != 'pending' && _status != 'confirmed') _status = 'confirmed';
    final assigned = jsonStringList(ex['table_ids']);
    _tableId = assigned.isNotEmpty ? assigned.first : '';
    final startsAt = jsonString(ex, 'starts_at');
    if (startsAt.isNotEmpty) {
      _selectedSlot = startsAt;
      _slots = [
        _AvailabilitySlot(
          startsAt: startsAt,
          label: jsonString(ex, 'local_time', 'Hora atual'),
          available: true,
        ),
      ];
    }
    _loadSlots();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();
    _date.dispose();
    _party.dispose();
    super.dispose();
  }

  Future<void> _loadSlots() async {
    final date = _date.text.trim();
    final party = int.tryParse(_party.text.trim()) ?? 2;
    if (date.isEmpty) return;
    setState(() {
      _loadingSlots = true;
      _slotError = null;
    });
    try {
      final raw = await widget.api.getJson(
        '/api/v1/public/restaurants/${widget.restaurantId}/reservation-availability',
        query: {'date': date, 'party_size': '$party'},
      );
      final data = jsonMap(raw);
      final slots = jsonMapList(data['slots'])
          .map(
            (s) => _AvailabilitySlot(
              startsAt: jsonString(s, 'starts_at'),
              label: jsonString(s, 'label'),
              available: jsonBool(s, 'available'),
            ),
          )
          .toList();
      if (!mounted) return;
      final current = widget.existing != null ? _selectedSlot : '';
      setState(() {
        _slots = slots;
        if (current.isNotEmpty && !slots.any((s) => s.startsAt == current)) {
          final ex = widget.existing!;
          _slots.insert(
            0,
            _AvailabilitySlot(
              startsAt: current,
              label: '${jsonString(ex, 'local_time', 'Hora atual')} (atual)',
              available: true,
            ),
          );
        }
        if (_selectedSlot.isNotEmpty &&
            !_slots.any((s) => s.startsAt == _selectedSlot && s.available)) {
          if (widget.existing == null) _selectedSlot = '';
        }
      });
    } on PosApiException catch (e) {
      if (mounted) setState(() => _slotError = e.message);
    } finally {
      if (mounted) setState(() => _loadingSlots = false);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _error = null);
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    final party = int.tryParse(_party.text.trim());
    if (name.isEmpty) {
      setState(() => _error = 'O nome é obrigatório.');
      return;
    }
    if (phone.length < 5) {
      setState(() => _error = 'Indique um telefone válido.');
      return;
    }
    if (party == null || party < 1) {
      setState(() => _error = 'O número de pessoas deve ser pelo menos 1.');
      return;
    }
    if (_selectedSlot.isEmpty) {
      setState(() => _error = 'Escolha uma hora disponível.');
      return;
    }
    final body = <String, dynamic>{
      'customer_name': name,
      'phone': phone,
      'email': _email.text.trim(),
      'party_size': party,
      'starts_at': _selectedSlot,
      'notes': _notes.text.trim(),
      'table_ids': _tableId.isEmpty ? <String>[] : [_tableId],
      'status': _status,
    };
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await widget.api.postJson(
          '/api/v1/restaurants/${widget.restaurantId}/reservations',
          body: body,
        );
      } else {
        await widget.api.putJson(
          '/api/v1/reservations/${widget.existing!['id']}',
          body: body,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on PosApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final available = _slots.where((s) => s.available).toList();
    final selectedInAvailable = available.any(
      (s) => s.startsAt == _selectedSlot,
    );
    final items = [...available];
    if (_selectedSlot.isNotEmpty && !selectedInAvailable) {
      final current = _slots.where((s) => s.startsAt == _selectedSlot);
      if (current.isNotEmpty) items.insert(0, current.first);
    }
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nova reserva' : 'Editar reserva'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) PosErrorMessage(message: _error!),
              Row(
                children: [
                  Expanded(
                    child: labeledField(label: 'Nome', controller: _name),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: labeledField(label: 'Telefone', controller: _phone),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: labeledField(label: 'Email', controller: _email),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: labeledField(label: 'Notas', controller: _notes),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: labeledField(
                      label: 'Data (AAAA-MM-DD)',
                      controller: _date,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: labeledField(label: 'Pessoas', controller: _party),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: _loadingSlots ? null : _loadSlots,
                      child: const Text('Ver horas'),
                    ),
                  ),
                ],
              ),
              if (_loadingSlots)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(),
                ),
              if (_slotError != null) PosErrorMessage(message: _slotError!),
              if (!_loadingSlots &&
                  _slotError == null &&
                  _slots.isEmpty &&
                  widget.existing == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Sem horas disponíveis para esta data e número de pessoas.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ),
              if (items.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  key: const ValueKey('reservation-slot'),
                  initialValue: items.any((s) => s.startsAt == _selectedSlot)
                      ? _selectedSlot
                      : null,
                  decoration: const InputDecoration(labelText: 'Hora'),
                  items: [
                    for (final s in items)
                      DropdownMenuItem(value: s.startsAt, child: Text(s.label)),
                  ],
                  onChanged: (v) => setState(() => _selectedSlot = v ?? ''),
                )
              else if (_selectedSlot.isEmpty)
                const SizedBox.shrink(),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                key: const ValueKey('reservation-table'),
                initialValue: _tableId,
                decoration: const InputDecoration(labelText: 'Mesa'),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Atribuição automática'),
                  ),
                  for (final t in widget.tables)
                    DropdownMenuItem(
                      value: jsonString(t, 'id'),
                      child: Text(
                        'Mesa ${jsonString(t, 'label')} (${jsonInt(t, 'capacity')} lug.)',
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _tableId = v ?? ''),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                key: const ValueKey('reservation-status'),
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: const [
                  DropdownMenuItem(
                    value: 'confirmed',
                    child: Text('Confirmada'),
                  ),
                  DropdownMenuItem(value: 'pending', child: Text('Pendente')),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'confirmed'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(widget.existing == null ? 'Criar reserva' : 'Guardar'),
        ),
      ],
    );
  }
}
