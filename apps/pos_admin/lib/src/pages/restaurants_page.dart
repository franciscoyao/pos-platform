import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

const _weekdayOrder = [1, 2, 3, 4, 5, 6, 0];
const _weekdayNames = {
  0: 'Domingo',
  1: 'Segunda',
  2: 'Terça',
  3: 'Quarta',
  4: 'Quinta',
  5: 'Sexta',
  6: 'Sábado',
};

String _dayName(int day) => _weekdayNames[day] ?? 'Dia $day';

const _serviceLabels = {
  'all': 'Todos os serviços',
  'dine_in': 'Dine-In (sala)',
  'takeaway': 'Takeaway',
  'reservation': 'Reservas',
};

String _serviceLabel(String raw) => _serviceLabels[raw] ?? raw;

const _serviceChoices = ['all', 'dine_in', 'takeaway', 'reservation'];

class _PeriodRow {
  _PeriodRow({this.id = 0, required this.opens, required this.closes});
  final int id;
  final TextEditingController opens;
  final TextEditingController closes;
  void dispose() {
    opens.dispose();
    closes.dispose();
  }
}

String _formatPauseTime(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final local = parsed.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} ${two(local.hour)}:${two(local.minute)}';
}

String _pauseStatusLabel(Map<String, dynamic> pause) {
  if (jsonString(pause, 'ended_at').isNotEmpty) return 'Terminada';
  if (jsonBool(pause, 'active')) return 'Ativa';
  final ends = DateTime.tryParse(jsonString(pause, 'ends_at'));
  if (ends != null && ends.isAfter(DateTime.now())) return 'Agendada';
  return 'Expirada';
}

PosBadgeTone _pauseStatusTone(Map<String, dynamic> pause) {
  final label = _pauseStatusLabel(pause);
  if (label == 'Ativa') return PosBadgeTone.warning;
  if (label == 'Agendada') return PosBadgeTone.neutral;
  return PosBadgeTone.neutral;
}

bool _pauseCanEnd(Map<String, dynamic> pause) {
  if (jsonString(pause, 'ended_at').isNotEmpty) return false;
  final ends = DateTime.tryParse(jsonString(pause, 'ends_at'));
  return ends != null && ends.isAfter(DateTime.now());
}

class RestaurantsPage extends StatefulWidget {
  const RestaurantsPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends State<RestaurantsPage> {
  Map<String, dynamic>? _detail;
  List<Map<String, dynamic>> _pauses = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _loadDetail();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    super.dispose();
  }

  void _onSession() {
    if (mounted) _loadDetail();
  }

  Future<void> _loadDetail() async {
    final id = widget.session.selectedRestaurantId;
    if (id == null) {
      setState(() {
        _detail = null;
        _pauses = [];
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.session.api.getJson('/api/v1/restaurants/$id'),
        widget.session.api.getJson('/api/v1/restaurants/$id/service-pauses'),
      ]);
      if (mounted) {
        setState(() {
          _detail = jsonMap(results[0]);
          _pauses = jsonMapList(results[1]);
        });
      }
    } on PosApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _payload(
    Map<String, dynamic> data, {
    bool? published,
    bool? hoursPending,
  }) {
    return {
      'name': jsonString(data, 'name'),
      'logo_url': jsonString(data, 'logo_url'),
      'address': jsonString(data, 'address'),
      'phone': jsonString(data, 'phone'),
      'email': jsonString(data, 'email'),
      'currency': jsonString(data, 'currency', 'EUR'),
      'timezone': jsonString(data, 'timezone', 'Europe/Lisbon'),
      'takeaway_enabled': jsonBool(data, 'takeaway_enabled'),
      'reservations_enabled': jsonBool(data, 'reservations_enabled'),
      'qr_ordering_enabled': jsonBool(data, 'qr_ordering_enabled'),
      'pickup_lead_minutes': jsonInt(data, 'pickup_lead_minutes', 15),
      'pickup_slot_minutes': jsonInt(data, 'pickup_slot_minutes', 15),
      'pickup_max_orders_per_slot': jsonInt(
        data,
        'pickup_max_orders_per_slot',
        5,
      ),
      'pickup_max_ahead_days': jsonInt(data, 'pickup_max_ahead_days', 7),
      'estimated_prep_minutes': jsonInt(data, 'estimated_prep_minutes', 20),
      'customer_orders_require_approval': jsonBool(
        data,
        'customer_orders_require_approval',
        true,
      ),
      'qr_orders_require_approval': jsonBool(
        data,
        'qr_orders_require_approval',
      ),
      'reservation_duration_minutes': jsonInt(
        data,
        'reservation_duration_minutes',
        90,
      ),
      'reservation_buffer_minutes': jsonInt(
        data,
        'reservation_buffer_minutes',
        15,
      ),
      'reservation_slot_minutes': jsonInt(data, 'reservation_slot_minutes', 30),
      'reservation_max_ahead_days': jsonInt(
        data,
        'reservation_max_ahead_days',
        30,
      ),
      'reservation_min_party_size': jsonInt(
        data,
        'reservation_min_party_size',
        1,
      ),
      'reservation_max_party_size': jsonInt(
        data,
        'reservation_max_party_size',
        20,
      ),
      'reservations_require_approval': jsonBool(
        data,
        'reservations_require_approval',
      ),
      'description_pt': jsonString(data, 'description_pt'),
      'description_en': jsonString(data, 'description_en'),
      'about_pt': jsonString(data, 'about_pt'),
      'about_en': jsonString(data, 'about_en'),
      'website_url': jsonString(data, 'website_url'),
      'map_url': jsonString(data, 'map_url'),
      'hours_pending': hoursPending ?? jsonBool(data, 'hours_pending'),
      'hours_note_pt': jsonString(data, 'hours_note_pt'),
      'hours_note_en': jsonString(data, 'hours_note_en'),
      'website_published':
          published ?? jsonBool(data, 'website_published', true),
    };
  }

  Future<void> _createOrEdit(Map<String, dynamic>? existing) async {
    final data = existing ?? <String, dynamic>{};
    final name = TextEditingController(text: jsonString(data, 'name'));
    final logoUrl = TextEditingController(text: jsonString(data, 'logo_url'));
    final address = TextEditingController(text: jsonString(data, 'address'));
    final phone = TextEditingController(text: jsonString(data, 'phone'));
    final email = TextEditingController(text: jsonString(data, 'email'));
    final descriptionPt = TextEditingController(
      text: jsonString(data, 'description_pt'),
    );
    final descriptionEn = TextEditingController(
      text: jsonString(data, 'description_en'),
    );
    final aboutPt = TextEditingController(text: jsonString(data, 'about_pt'));
    final aboutEn = TextEditingController(text: jsonString(data, 'about_en'));
    final websiteUrl = TextEditingController(
      text: jsonString(data, 'website_url'),
    );
    final mapUrl = TextEditingController(text: jsonString(data, 'map_url'));
    final hoursNotePt = TextEditingController(
      text: jsonString(data, 'hours_note_pt'),
    );
    final hoursNoteEn = TextEditingController(
      text: jsonString(data, 'hours_note_en'),
    );
    final currency = TextEditingController(
      text: jsonString(data, 'currency', 'EUR'),
    );
    final timezone = TextEditingController(
      text: jsonString(data, 'timezone', 'Europe/Lisbon'),
    );
    final pickupLead = TextEditingController(
      text: '${jsonInt(data, 'pickup_lead_minutes', 15)}',
    );
    final pickupSlot = TextEditingController(
      text: '${jsonInt(data, 'pickup_slot_minutes', 15)}',
    );
    final pickupMaxOrders = TextEditingController(
      text: '${jsonInt(data, 'pickup_max_orders_per_slot', 5)}',
    );
    final pickupMaxAhead = TextEditingController(
      text: '${jsonInt(data, 'pickup_max_ahead_days', 7)}',
    );
    final prepMinutes = TextEditingController(
      text: '${jsonInt(data, 'estimated_prep_minutes', 20)}',
    );
    final resDuration = TextEditingController(
      text: '${jsonInt(data, 'reservation_duration_minutes', 90)}',
    );
    final resBuffer = TextEditingController(
      text: '${jsonInt(data, 'reservation_buffer_minutes', 15)}',
    );
    final resSlot = TextEditingController(
      text: '${jsonInt(data, 'reservation_slot_minutes', 30)}',
    );
    final resMaxAhead = TextEditingController(
      text: '${jsonInt(data, 'reservation_max_ahead_days', 30)}',
    );
    final resMinParty = TextEditingController(
      text: '${jsonInt(data, 'reservation_min_party_size', 1)}',
    );
    final resMaxParty = TextEditingController(
      text: '${jsonInt(data, 'reservation_max_party_size', 20)}',
    );
    var takeaway = jsonBool(data, 'takeaway_enabled');
    var reservations = jsonBool(data, 'reservations_enabled');
    var qr = jsonBool(data, 'qr_ordering_enabled');
    var customerApproval = existing == null
        ? true
        : jsonBool(data, 'customer_orders_require_approval');
    var qrApproval = jsonBool(data, 'qr_orders_require_approval');
    var resApproval = jsonBool(data, 'reservations_require_approval');
    var hoursPending = jsonBool(data, 'hours_pending');
    var published = existing == null
        ? true
        : jsonBool(data, 'website_published', true);
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            existing == null ? 'Novo restaurante' : 'Editar restaurante',
          ),
          content: SizedBox(
            width: 640,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  const Text(
                    'Site do cliente',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  labeledField(label: 'Nome', controller: name),
                  const Text(
                    'Contactos e funcionalidades',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  labeledField(
                    label: 'URL do logótipo',
                    controller: logoUrl,
                    hint: 'https://… ou /caminho',
                  ),
                  labeledField(label: 'Endereço', controller: address),
                  labeledField(label: 'Telefone', controller: phone),
                  labeledField(label: 'Email', controller: email),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Moeda',
                          controller: currency,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Fuso horário',
                          controller: timezone,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Antecedência mínima (min)',
                          controller: pickupLead,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Intervalo de recolha (min)',
                          controller: pickupSlot,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Máx. pedidos por intervalo',
                          controller: pickupMaxOrders,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Máx. dias de antecedência',
                          controller: pickupMaxAhead,
                        ),
                      ),
                    ],
                  ),
                  labeledField(
                    label: 'Tempo estimado de preparação (min)',
                    controller: prepMinutes,
                    helper: 'Usado para estimar a hora de recolha do takeaway.',
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aprovação manual dos pedidos online'),
                    subtitle: const Text(
                      'Os pedidos takeaway ficam pendentes até a equipa aceitar.',
                    ),
                    value: customerApproval,
                    onChanged: (v) =>
                        setLocal(() => customerApproval = v ?? true),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aprovação manual dos pedidos QR'),
                    value: qrApproval,
                    onChanged: (v) => setLocal(() => qrApproval = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Takeaway'),
                    value: takeaway,
                    onChanged: (v) => setLocal(() => takeaway = v ?? false),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Duração da reserva (min)',
                          controller: resDuration,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Intervalo entre reservas (min)',
                          controller: resBuffer,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Passo de horas (min)',
                          controller: resSlot,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Dias de antecedência máx.',
                          controller: resMaxAhead,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Mín. pessoas por reserva',
                          controller: resMinParty,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Máx. pessoas por reserva',
                          controller: resMaxParty,
                        ),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reservas'),
                    value: reservations,
                    onChanged: (v) => setLocal(() => reservations = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aprovação manual das reservas'),
                    subtitle: const Text(
                      'As reservas online ficam pendentes até a equipa confirmar.',
                    ),
                    value: resApproval,
                    onChanged: (v) => setLocal(() => resApproval = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pedidos por QR'),
                    value: qr,
                    onChanged: (v) => setLocal(() => qr = v ?? false),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Conteúdo do site',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  labeledField(
                    label: 'Descrição (PT)',
                    controller: descriptionPt,
                    maxLines: 2,
                    helper: 'Frase curta apresentada na página inicial.',
                  ),
                  labeledField(
                    label: 'Descrição (EN)',
                    controller: descriptionEn,
                    maxLines: 2,
                  ),
                  labeledField(
                    label: 'Sobre (PT)',
                    controller: aboutPt,
                    maxLines: 3,
                  ),
                  labeledField(
                    label: 'Sobre (EN)',
                    controller: aboutEn,
                    maxLines: 3,
                  ),
                  labeledField(
                    label: 'Website',
                    controller: websiteUrl,
                    hint: 'https://…',
                  ),
                  labeledField(
                    label: 'Link do mapa (Google Maps)',
                    controller: mapUrl,
                    hint: 'https://maps.google.com/…',
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Horário por confirmar'),
                    subtitle: const Text(
                      'Mostra "horário por confirmar" em vez de Aberto/Fechado.',
                    ),
                    value: hoursPending,
                    onChanged: (v) => setLocal(() => hoursPending = v ?? false),
                  ),
                  labeledField(
                    label: 'Nota de horário (PT)',
                    controller: hoursNotePt,
                  ),
                  labeledField(
                    label: 'Nota de horário (EN)',
                    controller: hoursNoteEn,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Site publicado'),
                    subtitle: const Text(
                      'Desative para ocultar o restaurante do site público.',
                    ),
                    value: published,
                    onChanged: (v) => setLocal(() => published = v ?? false),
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
                if (name.text.trim().isEmpty) {
                  setLocal(() => error = 'O nome é obrigatório.');
                  return;
                }
                final lead = int.tryParse(pickupLead.text.trim());
                final slot = int.tryParse(pickupSlot.text.trim());
                final maxOrders = int.tryParse(pickupMaxOrders.text.trim());
                final maxAhead = int.tryParse(pickupMaxAhead.text.trim());
                if (lead == null || lead < 0 || lead > 240) {
                  setLocal(
                    () => error = 'A antecedência mínima deve estar entre 0 e 240 minutos.',
                  );
                  return;
                }
                if (slot == null || slot < 5 || slot > 120) {
                  setLocal(
                    () => error = 'O intervalo de recolha deve estar entre 5 e 120 minutos.',
                  );
                  return;
                }
                if (maxOrders == null || maxOrders < 1 || maxOrders > 100) {
                  setLocal(
                    () => error = 'O máximo de pedidos por intervalo deve estar entre 1 e 100.',
                  );
                  return;
                }
                if (maxAhead == null || maxAhead < 1 || maxAhead > 60) {
                  setLocal(
                    () => error =
                        'Os dias de antecedência devem estar entre 1 e 60.',
                  );
                  return;
                }
                final prep = int.tryParse(prepMinutes.text.trim());
                if (prep == null || prep < 0 || prep > 240) {
                  setLocal(
                    () => error = 'O tempo de preparação deve estar entre 0 e 240 minutos.',
                  );
                  return;
                }
                final duration = int.tryParse(resDuration.text.trim());
                final buffer = int.tryParse(resBuffer.text.trim());
                final resStep = int.tryParse(resSlot.text.trim());
                final resAhead = int.tryParse(resMaxAhead.text.trim());
                final minParty = int.tryParse(resMinParty.text.trim());
                final maxParty = int.tryParse(resMaxParty.text.trim());
                if (duration == null || duration < 15 || duration > 600) {
                  setLocal(
                    () => error = 'A duração da reserva deve estar entre 15 e 600 minutos.',
                  );
                  return;
                }
                if (buffer == null || buffer < 0 || buffer > 180) {
                  setLocal(
                    () => error = 'O intervalo entre reservas deve estar entre 0 e 180 minutos.',
                  );
                  return;
                }
                if (resStep == null || resStep < 5 || resStep > 180) {
                  setLocal(
                    () => error =
                        'O passo de horas deve estar entre 5 e 180 minutos.',
                  );
                  return;
                }
                if (resAhead == null || resAhead < 1 || resAhead > 365) {
                  setLocal(
                    () => error = 'Os dias de antecedência das reservas devem estar entre 1 e 365.',
                  );
                  return;
                }
                if (minParty == null || minParty < 1 || minParty > 100) {
                  setLocal(
                    () =>
                        error = 'O mínimo de pessoas deve estar entre 1 e 100.',
                  );
                  return;
                }
                if (maxParty == null || maxParty < minParty || maxParty > 500) {
                  setLocal(
                    () => error = 'O máximo de pessoas deve ser superior ou igual ao mínimo e no máximo 500.',
                  );
                  return;
                }
                final body = {
                  'name': name.text.trim(),
                  'logo_url': logoUrl.text.trim(),
                  'address': address.text.trim(),
                  'phone': phone.text.trim(),
                  'email': email.text.trim(),
                  'currency': currency.text.trim().toUpperCase(),
                  'timezone': timezone.text.trim(),
                  'takeaway_enabled': takeaway,
                  'reservations_enabled': reservations,
                  'qr_ordering_enabled': qr,
                  'pickup_lead_minutes': lead,
                  'pickup_slot_minutes': slot,
                  'pickup_max_orders_per_slot': maxOrders,
                  'pickup_max_ahead_days': maxAhead,
                  'estimated_prep_minutes': prep,
                  'customer_orders_require_approval': customerApproval,
                  'qr_orders_require_approval': qrApproval,
                  'reservation_duration_minutes': duration,
                  'reservation_buffer_minutes': buffer,
                  'reservation_slot_minutes': resStep,
                  'reservation_max_ahead_days': resAhead,
                  'reservation_min_party_size': minParty,
                  'reservation_max_party_size': maxParty,
                  'reservations_require_approval': resApproval,
                  'description_pt': descriptionPt.text.trim(),
                  'description_en': descriptionEn.text.trim(),
                  'about_pt': aboutPt.text.trim(),
                  'about_en': aboutEn.text.trim(),
                  'website_url': websiteUrl.text.trim(),
                  'map_url': mapUrl.text.trim(),
                  'hours_pending': hoursPending,
                  'hours_note_pt': hoursNotePt.text.trim(),
                  'hours_note_en': hoursNoteEn.text.trim(),
                  'website_published': published,
                };
                try {
                  if (existing == null) {
                    final created = jsonMap(
                      await widget.session.api.postJson(
                        '/api/v1/restaurants',
                        body: body,
                      ),
                    );
                    await widget.session.refreshRestaurants(notify: false);
                    await widget.session.selectRestaurant(
                      jsonString(created, 'id'),
                    );
                  } else {
                    await widget.session.api.putJson(
                      '/api/v1/restaurants/${existing['id']}',
                      body: body,
                    );
                    await widget.session.refreshRestaurants(notify: false);
                  }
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
    if (saved == true) {
      showSnack(context, 'Restaurante guardado.');
      await _loadDetail();
    }
  }

  Future<void> _setPublished(Map<String, dynamic> detail, bool publish) async {
    try {
      await widget.session.api.putJson(
        '/api/v1/restaurants/${detail['id']}',
        body: _payload(detail, published: publish),
      );
      await widget.session.refreshRestaurants(notify: false);
      await _loadDetail();
      if (mounted) {
        showSnack(context, publish ? 'Site publicado.' : 'Site ocultado.');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _editHours() async {
    final detail = _detail;
    if (detail == null) return;
    final timeReg = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    var service = 'all';
    var nextId = 0;
    var byDay = <int, List<_PeriodRow>>{};
    final allPeriods = jsonMapList(detail['opening_periods']);
    final legacyHours = jsonMapList(detail['opening_hours']);

    void loadRows(String svc) {
      for (final rows in byDay.values) {
        for (final r in rows) {
          r.dispose();
        }
      }
      byDay = {};
      final matching = allPeriods
          .where((p) => jsonString(p, 'service', 'all') == svc)
          .toList();
      if (matching.isNotEmpty) {
        for (final p in matching) {
          final day = jsonInt(p, 'day_of_week');
          byDay
              .putIfAbsent(day, () => [])
              .add(
                _PeriodRow(
                  id: nextId++,
                  opens: TextEditingController(text: jsonString(p, 'opens_at')),
                  closes: TextEditingController(
                    text: jsonString(p, 'closes_at'),
                  ),
                ),
              );
        }
      } else if (svc == 'all' || svc == 'dine_in') {
        for (final h in legacyHours) {
          if (jsonBool(h, 'closed')) continue;
          final day = jsonInt(h, 'day_of_week');
          byDay
              .putIfAbsent(day, () => [])
              .add(
                _PeriodRow(
                  id: nextId++,
                  opens: TextEditingController(text: jsonString(h, 'opens_at')),
                  closes: TextEditingController(
                    text: jsonString(h, 'closes_at'),
                  ),
                ),
              );
        }
      }
    }

    loadRows(service);
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Horário de funcionamento'),
          content: SizedBox(
            width: 700,
            height: 560,
            child: Column(
              children: [
                if (error != null) PosErrorMessage(message: error!),
                DropdownButtonFormField<String>(
                  value: service,
                  decoration: const InputDecoration(
                    labelText: 'Serviço',
                    isDense: true,
                  ),
                  items: [
                    for (final svc in _serviceChoices)
                      DropdownMenuItem(
                        value: svc,
                        child: Text(_serviceLabel(svc)),
                      ),
                  ],
                  onChanged: (v) => setLocal(() {
                    service = v ?? 'all';
                    loadRows(service);
                    error = null;
                  }),
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Pode adicionar vários períodos por dia (ex.: almoço e jantar).',
                    style: TextStyle(color: PosColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final day in _weekdayOrder) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _dayName(day),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => setLocal(() {
                                byDay
                                    .putIfAbsent(day, () => [])
                                    .add(
                                      _PeriodRow(
                                        id: nextId++,
                                        opens: TextEditingController(
                                          text: '12:00',
                                        ),
                                        closes: TextEditingController(
                                          text: '15:00',
                                        ),
                                      ),
                                    );
                              }),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Período'),
                            ),
                          ],
                        ),
                        if ((byDay[day] ?? []).isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              'Fechado',
                              style: TextStyle(
                                color: PosColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        for (var i = 0; i < (byDay[day] ?? []).length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 70,
                                  child: Text(
                                    i == 0
                                        ? 'Almoço'
                                        : i == 1
                                        ? 'Jantar'
                                        : 'Extra',
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey(
                                      'period-${byDay[day]![i].id}-open',
                                    ),
                                    controller: byDay[day]![i].opens,
                                    decoration: const InputDecoration(
                                      labelText: 'Abre',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey(
                                      'period-${byDay[day]![i].id}-close',
                                    ),
                                    controller: byDay[day]![i].closes,
                                    decoration: const InputDecoration(
                                      labelText: 'Fecha',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remover período',
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => setLocal(() {
                                    final removed = byDay[day]!.removeAt(i);
                                    removed.dispose();
                                  }),
                                ),
                              ],
                            ),
                          ),
                        const Divider(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final periods = <Map<String, dynamic>>[];
                for (final day in _weekdayOrder) {
                  for (final row in byDay[day] ?? []) {
                    final opens = row.opens.text.trim();
                    final closes = row.closes.text.trim();
                    if (!timeReg.hasMatch(opens) || !timeReg.hasMatch(closes)) {
                      setLocal(
                        () => error =
                            'Horas inválidas para ${_dayName(day)}. Use HH:MM.',
                      );
                      return;
                    }
                    periods.add({
                      'day_of_week': day,
                      'opens_at': opens,
                      'closes_at': closes,
                    });
                  }
                }
                try {
                  await widget.session.api.putJson(
                    '/api/v1/restaurants/${detail['id']}/opening-periods',
                    body: {'service': service, 'periods': periods},
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar horário'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      showSnack(context, 'Horário atualizado.');
      await _loadDetail();
    }
  }

  Future<void> _createPause() async {
    final detail = _detail;
    if (detail == null) return;
    final duration = TextEditingController(text: '60');
    final reasonPt = TextEditingController();
    final reasonEn = TextEditingController();
    var service = 'dine_in';
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Nova pausa temporária'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                DropdownButtonFormField<String>(
                  value: service,
                  decoration: const InputDecoration(
                    labelText: 'Serviço',
                    isDense: true,
                  ),
                  items: [
                    for (final svc in _serviceChoices)
                      DropdownMenuItem(
                        value: svc,
                        child: Text(_serviceLabel(svc)),
                      ),
                  ],
                  onChanged: (v) => setLocal(() => service = v ?? 'dine_in'),
                ),
                const SizedBox(height: 12),
                labeledField(
                  label: 'Duração (minutos)',
                  controller: duration,
                  hint: '60',
                  helper: 'A pausa termina automaticamente. Máximo: 31 dias.',
                ),
                labeledField(label: 'Motivo (PT)', controller: reasonPt),
                labeledField(label: 'Motivo (EN)', controller: reasonEn),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final minutes = int.tryParse(duration.text.trim());
                if (minutes == null || minutes <= 0) {
                  setLocal(() => error = 'Indique uma duração em minutos.');
                  return;
                }
                if (minutes > 44640) {
                  setLocal(() => error = 'A pausa não pode exceder 31 dias.');
                  return;
                }
                final endsAt = DateTime.now().toUtc().add(
                  Duration(minutes: minutes),
                );
                try {
                  await widget.session.api.postJson(
                    '/api/v1/restaurants/${detail['id']}/service-pauses',
                    body: {
                      'service': service,
                      'reason_pt': reasonPt.text.trim(),
                      'reason_en': reasonEn.text.trim(),
                      'ends_at': endsAt.toIso8601String(),
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Pausar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      if (!mounted) return;
      showSnack(context, 'Pausa temporária criada.');
      await _loadDetail();
    }
  }

  Future<void> _endPause(Map<String, dynamic> pause) async {
    final detail = _detail;
    if (detail == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Terminar pausa',
      message:
          'Terminar agora a pausa de "${_serviceLabel(jsonString(pause, 'service'))}"? O serviço volta a ficar disponível.',
      confirmLabel: 'Terminar pausa',
    );
    if (!ok) return;
    try {
      await widget.session.api.postJson(
        '/api/v1/restaurants/${detail['id']}/service-pauses/${pause['id']}/end',
      );
      if (!mounted) return;
      showSnack(context, 'Pausa terminada.');
      await _loadDetail();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Widget _pausesCard(BuildContext context, Map<String, dynamic> detail) {
    final archived = jsonBool(detail, 'archived');
    final sorted = [..._pauses]
      ..sort((a, b) {
        final aRank = _pauseCanEnd(a) ? 0 : 1;
        final bRank = _pauseCanEnd(b) ? 0 : 1;
        if (aRank != bRank) return aRank.compareTo(bRank);
        return jsonString(b, 'starts_at').compareTo(jsonString(a, 'starts_at'));
      });
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pausas temporárias',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (!archived)
                TextButton.icon(
                  onPressed: _createPause,
                  icon: const Icon(Icons.pause_circle_outline),
                  label: const Text('Nova pausa'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Suspende dine-in, takeaway ou reservas até uma hora de expiração. O site e os pedidos respeitam a pausa automaticamente.',
            style: TextStyle(color: PosColors.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          if (sorted.isEmpty)
            const Text(
              'Sem pausas temporárias registadas.',
              style: TextStyle(color: PosColors.textSecondary),
            )
          else
            for (final pause in sorted)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _serviceLabel(jsonString(pause, 'service')),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    PosStatusBadge(
                      label: _pauseStatusLabel(pause),
                      tone: _pauseStatusTone(pause),
                    ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      '${_formatPauseTime(jsonString(pause, 'starts_at'))} → ${_formatPauseTime(jsonString(pause, 'ends_at'))}',
                    ),
                    if (jsonString(pause, 'ended_at').isNotEmpty)
                      Text(
                        'Terminada em ${_formatPauseTime(jsonString(pause, 'ended_at'))}',
                      ),
                    if (jsonString(pause, 'reason_pt').isNotEmpty)
                      Text('Motivo (PT): ${jsonString(pause, 'reason_pt')}'),
                    if (jsonString(pause, 'reason_en').isNotEmpty)
                      Text('Motivo (EN): ${jsonString(pause, 'reason_en')}'),
                  ],
                ),
                trailing: !archived && _pauseCanEnd(pause)
                    ? TextButton(
                        onPressed: () => _endPause(pause),
                        child: const Text('Terminar'),
                      )
                    : null,
              ),
        ],
      ),
    );
  }

  Future<void> _saveDateOverride({String? initialDate}) async {
    final detail = _detail;
    if (detail == null) return;
    final date = TextEditingController(text: initialDate ?? '');
    final reason = TextEditingController();
    var closed = true;
    var service = 'all';
    var nextId = 0;
    final periods = <_PeriodRow>[
      _PeriodRow(
        id: nextId++,
        opens: TextEditingController(text: '12:00'),
        closes: TextEditingController(text: '15:00'),
      ),
    ];
    final timeReg = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Exceção de horário'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  labeledField(
                    label: 'Data (AAAA-MM-DD)',
                    controller: date,
                    hint: '2026-12-25',
                  ),
                  labeledField(label: 'Motivo', controller: reason),
                  DropdownButtonFormField<String>(
                    value: service,
                    decoration: const InputDecoration(
                      labelText: 'Serviço',
                      isDense: true,
                    ),
                    items: [
                      for (final svc in _serviceChoices)
                        DropdownMenuItem(
                          value: svc,
                          child: Text(_serviceLabel(svc)),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => service = v ?? 'all'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Fechado todo o dia'),
                    subtitle: const Text('Feriado ou encerramento excecional.'),
                    value: closed,
                    onChanged: (v) => setLocal(() => closed = v ?? true),
                  ),
                  if (!closed) ...[
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Períodos especiais',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => setLocal(() {
                            periods.add(
                              _PeriodRow(
                                id: nextId++,
                                opens: TextEditingController(text: '19:00'),
                                closes: TextEditingController(text: '23:00'),
                              ),
                            );
                          }),
                          icon: const Icon(Icons.add),
                          label: const Text('Período'),
                        ),
                      ],
                    ),
                    for (var i = 0; i < periods.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: ValueKey('override-${periods[i].id}-open'),
                                controller: periods[i].opens,
                                decoration: const InputDecoration(
                                  labelText: 'Abre',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                key: ValueKey(
                                  'override-${periods[i].id}-close',
                                ),
                                controller: periods[i].closes,
                                decoration: const InputDecoration(
                                  labelText: 'Fecha',
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: periods.length <= 1
                                  ? null
                                  : () => setLocal(() {
                                      final removed = periods.removeAt(i);
                                      removed.dispose();
                                    }),
                            ),
                          ],
                        ),
                      ),
                  ],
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
                final rawDate = date.text.trim();
                if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawDate)) {
                  setLocal(() => error = 'Use o formato AAAA-MM-DD.');
                  return;
                }
                final payloadPeriods = <Map<String, dynamic>>[];
                if (!closed) {
                  for (final row in periods) {
                    final opens = row.opens.text.trim();
                    final closes = row.closes.text.trim();
                    if (!timeReg.hasMatch(opens) || !timeReg.hasMatch(closes)) {
                      setLocal(() => error = 'Use HH:MM nos períodos.');
                      return;
                    }
                    payloadPeriods.add({
                      'opens_at': opens,
                      'closes_at': closes,
                    });
                  }
                }
                try {
                  await widget.session.api.putJson(
                    '/api/v1/restaurants/${detail['id']}/date-overrides',
                    body: {
                      'date': rawDate,
                      'closed': closed,
                      'reason': reason.text.trim(),
                      'service': service,
                      'periods': payloadPeriods,
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar exceção'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      showSnack(context, 'Exceção guardada.');
      await _loadDetail();
    }
  }

  Future<void> _deleteDateOverride(
    Map<String, dynamic> detail,
    String date,
  ) async {
    try {
      final services = <String>{};
      for (final o in jsonMapList(detail['date_overrides'])) {
        if (jsonString(o, 'date') == date) {
          services.add(jsonString(o, 'service', 'all'));
        }
      }
      if (services.isEmpty) services.add('all');
      for (final svc in services) {
        await widget.session.api.deleteJson(
          '/api/v1/restaurants/${detail['id']}/date-overrides/$date?service=$svc',
        );
      }
      await _loadDetail();
      if (mounted) showSnack(context, 'Exceção removida.');
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _uploadMedia(Map<String, dynamic> detail, String kind) async {
    final label = kind == 'logo' ? 'logótipo' : 'imagem de capa';
    final path = await promptText(
      context,
      title: 'Carregar $label',
      label: 'Caminho local (JPEG, PNG ou WebP)',
      initial: '',
    );
    if (path == null || path.trim().isEmpty) return;
    final file = File(path.trim());
    if (!await file.exists()) {
      if (mounted) {
        showSnack(
          context,
          'Ficheiro não encontrado: ${path.trim()}',
          error: true,
        );
      }
      return;
    }
    final bytes = await file.readAsBytes();
    final lower = path.trim().toLowerCase();
    final contentType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    try {
      await widget.session.api.uploadBytes(
        'PUT',
        '/api/v1/restaurants/${detail['id']}/$kind',
        bytes,
        contentType,
      );
      await _loadDetail();
      if (mounted)
        showSnack(
          context,
          '${kind == 'logo' ? 'Logótipo' : 'Capa'} otimizado e guardado.',
        );
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deleteMedia(Map<String, dynamic> detail, String kind) async {
    try {
      await widget.session.api.deleteJson(
        '/api/v1/restaurants/${detail['id']}/$kind',
      );
      await _loadDetail();
      if (mounted)
        showSnack(
          context,
          kind == 'logo' ? 'Logótipo removido.' : 'Capa removida.',
        );
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _previewWebsite(Map<String, dynamic> detail) async {
    Map<String, dynamic>? preview;
    try {
      preview = jsonMap(
        await widget.session.api.getJson(
          '/api/v1/restaurants/${detail['id']}/website-preview',
        ),
      );
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    final rest = jsonMap(preview['restaurant']);
    final menus = jsonMapList(preview['menus']);
    final periods = jsonMapList(rest['opening_periods']);
    final overrides = jsonMapList(rest['date_overrides']);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pré-visualização do site'),
        content: SizedBox(
          width: 760,
          height: 620,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        jsonString(rest, 'name'),
                        style: Theme.of(ctx).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    PosStatusBadge(
                      label: jsonBool(rest, 'website_published', true)
                          ? 'Publicado'
                          : 'Oculto',
                      tone: jsonBool(rest, 'website_published', true)
                          ? PosBadgeTone.success
                          : PosBadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  jsonString(rest, 'description_pt').isNotEmpty
                      ? jsonString(rest, 'description_pt')
                      : jsonString(rest, 'description_en'),
                  style: const TextStyle(color: PosColors.textSecondary),
                ),
                if (jsonString(rest, 'about_pt').isNotEmpty ||
                    jsonString(rest, 'about_en').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Sobre', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${jsonString(rest, 'about_pt')}\n${jsonString(rest, 'about_en')}'
                        .trim(),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  jsonBool(rest, 'hours_pending')
                      ? 'Horário por confirmar'
                      : 'Horário: ${periods.length} período(s) semanal(is) · ${overrides.length} exceção(ões)',
                ),
                if (jsonBool(rest, 'has_cover_image'))
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Imagem de capa definida (otimizada com miniatura).',
                      style: TextStyle(color: PosColors.textSecondary),
                    ),
                  ),
                const SizedBox(height: 12),
                Text('Contactos', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${jsonString(rest, 'address')}\n${jsonString(rest, 'phone')} · ${jsonString(rest, 'email')}\n${jsonString(rest, 'website_url')}\n${jsonString(rest, 'map_url')}'
                      .trim(),
                  style: const TextStyle(color: PosColors.textSecondary),
                ),
                const SizedBox(height: 16),
                for (final menu in menus) ...[
                  Text(
                    '${jsonString(menu, 'type') == 'takeaway' ? 'Takeaway' : 'Dine-In'}: ${jsonString(menu, 'name')}',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  if (jsonMapList(menu['products']).isEmpty)
                    const Text(
                      'Sem produtos publicados neste menu.',
                      style: TextStyle(color: PosColors.textSecondary),
                    )
                  else
                    for (final p in jsonMapList(menu['products']))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${jsonString(p, 'name_pt')} · ${jsonString(p, 'name_en')}',
                              ),
                            ),
                            Text(
                              formatCents(jsonInt(p, 'price_cents')),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _archive(Map<String, dynamic> r) async {
    final ok = await confirmDialog(
      context,
      title: 'Arquivar restaurante',
      message:
          'Arquivar "${jsonString(r, 'name')}"? Os registos históricos são preservados.',
      confirmLabel: 'Arquivar',
      destructive: true,
    );
    if (!ok) return;
    try {
      await widget.session.api.postJson(
        '/api/v1/restaurants/${r['id']}/archive',
      );
      await widget.session.refreshRestaurants();
      await _loadDetail();
      showSnack(context, 'Restaurante arquivado.');
    } on PosApiException catch (e) {
      showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final restaurants = widget.session.restaurants;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Restaurantes',
            subtitle: 'Perfis, site do cliente, horários e exceções.',
            trailing: PosButton(
              label: 'Novo restaurante',
              icon: Icons.add_rounded,
              onPressed: () => _createOrEdit(null),
            ),
          ),
          const SizedBox(height: 16),
          if (restaurants.length > 1)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in restaurants)
                  ChoiceChip(
                    label: Text(
                      jsonBool(r, 'archived')
                          ? '${jsonString(r, 'name')} (arquivado)'
                          : jsonString(r, 'name'),
                    ),
                    selected:
                        jsonString(r, 'id') ==
                        widget.session.selectedRestaurantId,
                    onSelected: jsonBool(r, 'archived')
                        ? null
                        : (_) => widget.session.selectRestaurant(
                            jsonString(r, 'id'),
                          ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (_loading && detail == null)
            const PosLoadingIndicator(label: 'A carregar restaurante…'),
          if (_error != null)
            PosErrorMessage(message: _error!, onRetry: _loadDetail),
          if (detail != null) _detailView(context, detail),
        ],
      ),
    );
  }

  Widget _detailView(BuildContext context, Map<String, dynamic> detail) {
    final archived = jsonBool(detail, 'archived');
    final published = jsonBool(detail, 'website_published', true);
    final hoursPending = jsonBool(detail, 'hours_pending');
    final periods = jsonMapList(detail['opening_periods']);
    final legacyHours = jsonMapList(detail['opening_hours']);
    final overrides = jsonMapList(detail['date_overrides']);
    final overridesByDate = <String, List<Map<String, dynamic>>>{};
    for (final o in overrides) {
      overridesByDate.putIfAbsent(jsonString(o, 'date'), () => []).add(o);
    }
    final overrideDates = overridesByDate.keys.toList()..sort();
    final baseUrl = widget.session.api.config.baseUrl;
    final description = jsonString(detail, 'description_pt').isNotEmpty
        ? jsonString(detail, 'description_pt')
        : jsonString(detail, 'description_en');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jsonString(detail, 'name'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${jsonString(detail, 'address')} · ${jsonString(detail, 'phone')} · ${jsonString(detail, 'email')}',
                          style: const TextStyle(
                            color: PosColors.textSecondary,
                          ),
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(description),
                        ],
                      ],
                    ),
                  ),
                  if (archived)
                    const PosStatusBadge(
                      label: 'Arquivado',
                      tone: PosBadgeTone.neutral,
                    )
                  else
                    PosStatusBadge(
                      label: published ? 'Site publicado' : 'Site oculto',
                      tone: published
                          ? PosBadgeTone.success
                          : PosBadgeTone.neutral,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PosStatusBadge(
                    label: jsonBool(detail, 'takeaway_enabled')
                        ? 'Takeaway ativo'
                        : 'Takeaway inativo',
                    tone: jsonBool(detail, 'takeaway_enabled')
                        ? PosBadgeTone.success
                        : PosBadgeTone.neutral,
                  ),
                  PosStatusBadge(
                    label: jsonBool(detail, 'reservations_enabled')
                        ? 'Reservas ativas'
                        : 'Reservas inativas',
                    tone: jsonBool(detail, 'reservations_enabled')
                        ? PosBadgeTone.success
                        : PosBadgeTone.neutral,
                  ),
                  PosStatusBadge(
                    label: jsonBool(detail, 'qr_ordering_enabled')
                        ? 'QR ativo'
                        : 'QR inativo',
                    tone: jsonBool(detail, 'qr_ordering_enabled')
                        ? PosBadgeTone.success
                        : PosBadgeTone.neutral,
                  ),
                  PosStatusBadge(
                    label:
                        'Preparação ~${jsonInt(detail, 'estimated_prep_minutes', 20)} min',
                    tone: PosBadgeTone.neutral,
                  ),
                  if (hoursPending)
                    const PosStatusBadge(
                      label: 'Horário por confirmar',
                      tone: PosBadgeTone.warning,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!archived) ...[
                    PosButton(
                      label: 'Editar',
                      icon: Icons.edit_rounded,
                      variant: PosButtonVariant.secondary,
                      onPressed: () => _createOrEdit(detail),
                    ),
                    PosButton(
                      label: 'Horários',
                      icon: Icons.schedule_rounded,
                      variant: PosButtonVariant.secondary,
                      onPressed: _editHours,
                    ),
                    PosButton(
                      label: 'Pré-visualizar site',
                      icon: Icons.preview_rounded,
                      variant: PosButtonVariant.secondary,
                      onPressed: () => _previewWebsite(detail),
                    ),
                    PosButton(
                      label: published ? 'Ocultar site' : 'Publicar site',
                      icon: published
                          ? Icons.visibility_off_outlined
                          : Icons.public_rounded,
                      variant: PosButtonVariant.secondary,
                      onPressed: () => _setPublished(detail, !published),
                    ),
                    PosButton(
                      label: 'Arquivar',
                      icon: Icons.archive_rounded,
                      variant: PosButtonVariant.danger,
                      onPressed: () => _archive(detail),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Website e imagens',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (jsonString(detail, 'website_url').isNotEmpty)
                Text('Website: ${jsonString(detail, 'website_url')}'),
              if (jsonString(detail, 'map_url').isNotEmpty)
                Text('Mapa: ${jsonString(detail, 'map_url')}'),
              if (jsonString(detail, 'about_pt').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Sobre (PT): ${jsonString(detail, 'about_pt')}'),
                ),
              if (jsonString(detail, 'about_en').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('Sobre (EN): ${jsonString(detail, 'about_en')}'),
                ),
              if (hoursPending &&
                  jsonString(detail, 'hours_note_pt').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Nota de horário: ${jsonString(detail, 'hours_note_pt')}',
                    style: const TextStyle(color: PosColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _mediaPreview(
                    context,
                    label: 'Logótipo',
                    hasImage: jsonBool(detail, 'has_logo_image'),
                    url:
                        '$baseUrl/api/v1/public/restaurants/${detail['id']}/logo?size=thumb&v=${Uri.encodeQueryComponent(jsonString(detail, 'updated_at'))}',
                    width: 96,
                    height: 64,
                  ),
                  _mediaPreview(
                    context,
                    label: 'Capa',
                    hasImage: jsonBool(detail, 'has_cover_image'),
                    url:
                        '$baseUrl/api/v1/public/restaurants/${detail['id']}/cover?size=thumb&v=${Uri.encodeQueryComponent(jsonString(detail, 'updated_at'))}',
                    width: 180,
                    height: 96,
                  ),
                ],
              ),
              if (!archived) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => _uploadMedia(detail, 'logo'),
                      icon: const Icon(Icons.upload_rounded),
                      label: const Text('Carregar logótipo'),
                    ),
                    if (jsonBool(detail, 'has_logo_image'))
                      TextButton.icon(
                        onPressed: () => _deleteMedia(detail, 'logo'),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Remover logótipo'),
                      ),
                    TextButton.icon(
                      onPressed: () => _uploadMedia(detail, 'cover'),
                      icon: const Icon(Icons.upload_rounded),
                      label: const Text('Carregar capa'),
                    ),
                    if (jsonBool(detail, 'has_cover_image'))
                      TextButton.icon(
                        onPressed: () => _deleteMedia(detail, 'cover'),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Remover capa'),
                      ),
                  ],
                ),
                const Text(
                  'As imagens são otimizadas automaticamente e guardadas no PostgreSQL.',
                  style: TextStyle(
                    color: PosColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Horário semanal',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (periods.isEmpty && legacyHours.isEmpty)
                const Text(
                  'Sem horários definidos.',
                  style: TextStyle(color: PosColors.textSecondary),
                )
              else if (periods.isNotEmpty)
                for (final day in _weekdayOrder)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 90,
                          child: Text(
                            _dayName(day),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Expanded(
                          child: Wrap(
                            spacing: 16,
                            children: [
                              for (final p in periods.where(
                                (p) => jsonInt(p, 'day_of_week') == day,
                              ))
                                Text(
                                  '${jsonString(p, 'service', 'all') == 'all' ? '' : '${_serviceLabel(jsonString(p, 'service', 'all'))}: '}'
                                  '${jsonString(p, 'opens_at')}–${jsonString(p, 'closes_at')}',
                                ),
                              if (!periods.any(
                                (p) => jsonInt(p, 'day_of_week') == day,
                              ))
                                const Text(
                                  'Fechado',
                                  style: TextStyle(
                                    color: PosColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
              else
                for (final day in _weekdayOrder)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 90,
                          child: Text(
                            _dayName(day),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Expanded(
                          child: Wrap(
                            spacing: 16,
                            children: [
                              for (final h in legacyHours.where(
                                (h) => jsonInt(h, 'day_of_week') == day,
                              ))
                                Text(
                                  '${jsonString(h, 'service') == 'lunch' ? 'Almoço' : 'Jantar'}: '
                                  '${jsonBool(h, 'closed') ? 'Fechado' : '${jsonString(h, 'opens_at')}–${jsonString(h, 'closes_at')}'}',
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _pausesCard(context, detail),
        const SizedBox(height: 16),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Fechos e exceções',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (!archived)
                    TextButton.icon(
                      onPressed: () => _saveDateOverride(),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar exceção'),
                    ),
                ],
              ),
              if (overrideDates.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Sem fechos ou horários especiais registados.',
                    style: TextStyle(color: PosColors.textSecondary),
                  ),
                )
              else
                for (final date in overrideDates)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(date),
                    subtitle: Text(_overrideSummary(overridesByDate[date]!)),
                    trailing: archived
                        ? null
                        : IconButton(
                            tooltip: 'Remover exceção',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteDateOverride(detail, date),
                          ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  String _overrideSummary(List<Map<String, dynamic>> rows) {
    final reason = rows
        .map((o) => jsonString(o, 'reason'))
        .firstWhere((r) => r.isNotEmpty, orElse: () => '');
    final closed = rows.any((o) => jsonBool(o, 'closed'));
    final times = rows
        .where((o) => !jsonBool(o, 'closed'))
        .map(
          (o) => '${jsonString(o, 'opens_at')}–${jsonString(o, 'closes_at')}',
        )
        .join(', ');
    final status = closed ? 'Fechado' : (times.isEmpty ? 'Fechado' : times);
    final services = rows
        .map((o) => jsonString(o, 'service', 'all'))
        .toSet()
        .map(_serviceLabel)
        .join(', ');
    final withService = services.isEmpty ? status : '$services: $status';
    return reason.isEmpty ? withService : '$withService · $reason';
  }

  Widget _mediaPreview(
    BuildContext context, {
    required String label,
    required bool hasImage,
    required String url,
    required double width,
    required double height,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: hasImage
              ? Image.network(
                  url,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: width,
                    height: height,
                    color: PosColors.border,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                )
              : Container(
                  width: width,
                  height: height,
                  color: PosColors.border,
                  alignment: Alignment.center,
                  child: const Text(
                    'Sem imagem',
                    style: TextStyle(
                      color: PosColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
