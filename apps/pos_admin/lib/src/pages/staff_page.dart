import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

const _roles = ['manager', 'waiter', 'kitchen', 'bar', 'kiosk'];

class StaffPage extends StatefulWidget {
  const StaffPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> with AutoRefreshMixin<StaffPage> {
  List<Map<String, dynamic>> _staff = [];
  bool _loading = true;
  String? _error;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Future<void> autoRefresh() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await widget.session.api.getJson('/api/v1/staff');
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _staff = jsonMapList(data);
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

  Future<void> _edit(Map<String, dynamic>? existing) async {
    final isOwner = existing != null && jsonBool(existing, 'is_owner');
    final name = TextEditingController(text: jsonString(existing ?? {}, 'name'));
    final email = TextEditingController(text: jsonString(existing ?? {}, 'email'));
    final pin = TextEditingController();
    var active = existing == null ? true : jsonBool(existing, 'active');
    final assignments = <Map<String, dynamic>>[];
    if (existing != null) {
      for (final a in jsonMapList(existing['assignments'])) {
        assignments.add({
          'restaurant_id': jsonString(a, 'restaurant_id'),
          'role': jsonString(a, 'role', 'waiter'),
        });
      }
    }
    String? error;
    final restaurants = widget.session.restaurants.where((r) => !jsonBool(r, 'archived')).toList();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Novo membro da equipa' : 'Editar ${jsonString(existing, 'name')}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  labeledField(label: 'Nome', controller: name, enabled: !isOwner),
                  labeledField(label: 'Email', controller: email, enabled: !isOwner),
                  labeledField(
                    label: existing == null ? 'PIN' : 'Novo PIN (opcional)',
                    controller: pin,
                    obscure: true,
                    enabled: !isOwner,
                    helper: 'Mínimo 4 dígitos.',
                  ),
                  if (!isOwner) ...[
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Conta ativa'),
                      value: active,
                      onChanged: (v) => setLocal(() => active = v ?? false),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Expanded(child: Text('Atribuições por restaurante', style: TextStyle(fontWeight: FontWeight.w600))),
                        TextButton.icon(
                          onPressed: restaurants.isEmpty
                              ? null
                              : () => setLocal(() {
                                    assignments.add({
                                      'restaurant_id': jsonString(restaurants.first, 'id'),
                                      'role': 'waiter',
                                    });
                                  }),
                          icon: const Icon(Icons.add),
                          label: const Text('Adicionar'),
                        ),
                      ],
                    ),
                    if (restaurants.isEmpty)
                      const Text('Crie primeiro um restaurante.', style: TextStyle(color: PosColors.textSecondary))
                    else
                      for (var i = 0; i < assignments.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: restaurants.any((r) => r['id'] == assignments[i]['restaurant_id'])
                                      ? assignments[i]['restaurant_id'] as String
                                      : jsonString(restaurants.first, 'id'),
                                  isExpanded: true,
                                  decoration: const InputDecoration(labelText: 'Restaurante', isDense: true),
                                  items: [
                                    for (final r in restaurants)
                                      DropdownMenuItem(value: jsonString(r, 'id'), child: Text(jsonString(r, 'name'), overflow: TextOverflow.ellipsis)),
                                  ],
                                  onChanged: (v) => setLocal(() => assignments[i]['restaurant_id'] = v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 130,
                                child: DropdownButtonFormField<String>(
                                  initialValue: (_roles.contains(assignments[i]['role']) || assignments[i]['role'] == 'cashier')
                                      ? assignments[i]['role'] as String
                                      : 'waiter',
                                  decoration: const InputDecoration(labelText: 'Papel', isDense: true),
                                  items: [
                                    for (final role in _roles) DropdownMenuItem(value: role, child: Text(role)),
                                    if (assignments[i]['role'] == 'cashier')
                                      const DropdownMenuItem(value: 'cashier', child: Text('cashier')),
                                  ],
                                  onChanged: (v) => setLocal(() => assignments[i]['role'] = v ?? 'waiter'),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remover',
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => setLocal(() => assignments.removeAt(i)),
                              ),
                            ],
                          ),
                        ),
                  ] else
                    const Text('A conta do proprietário tem acesso total a todos os restaurantes.', style: TextStyle(color: PosColors.textSecondary)),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            if (!isOwner)
              FilledButton(
                onPressed: () async {
                  if (name.text.trim().isEmpty || email.text.trim().isEmpty) {
                    setLocal(() => error = 'Nome e email são obrigatórios.');
                    return;
                  }
                  if (existing == null && pin.text.trim().isEmpty) {
                    setLocal(() => error = 'PIN é obrigatório para novos membros.');
                    return;
                  }
                  final dedup = <String, String>{};
                  for (final a in assignments) {
                    dedup[a['restaurant_id'] as String] = a['role'] as String;
                  }
                  final body = {
                    'name': name.text.trim(),
                    'email': email.text.trim(),
                    'pin': pin.text.trim(),
                    'active': active,
                    'assignments': [
                      for (final entry in dedup.entries) {'restaurant_id': entry.key, 'role': entry.value},
                    ],
                  };
                  try {
                    if (existing == null) {
                      await widget.session.api.postJson('/api/v1/staff', body: body);
                    } else {
                      await widget.session.api.putJson('/api/v1/staff/${existing['id']}', body: body);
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
    if (saved == true && mounted) {
      showSnack(context, 'Equipa atualizada.');
      await _load();
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> member, bool active) async {
    try {
      await widget.session.api.putJson('/api/v1/staff/${member['id']}/active', body: {'active': active});
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> member) async {
    final name = jsonString(member, 'name');
    final email = jsonString(member, 'email');
    final ok = await confirmDialog(
      context,
      title: 'Eliminar membro da equipa',
      message: 'Eliminar permanentemente $name ($email)? As sessões abertas desse membro terminam imediatamente.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!ok) return;
    try {
      await widget.session.api.deleteJson('/api/v1/staff/${member['id']}');
      if (!mounted) return;
      showSnack(context, 'Membro eliminado.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Equipa',
            subtitle: 'Contas, PINs e atribuições multi-restaurante.',
            trailing: PosButton(label: 'Novo membro', icon: Icons.person_add_rounded, onPressed: () => _edit(null)),
          ),
          const SizedBox(height: 16),
          if (_loading) const PosLoadingIndicator(),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (!_loading && _error == null && _staff.isEmpty)
            const PosEmptyState(icon: Icons.badge_outlined, title: 'Sem membros da equipa', message: 'Crie a primeira conta de equipa.'),
          for (final member in _staff) _memberCard(context, member),
        ],
      ),
    );
  }

  Widget _memberCard(BuildContext context, Map<String, dynamic> member) {
    final isOwner = jsonBool(member, 'is_owner');
    final active = jsonBool(member, 'active');
    final assignments = jsonMapList(member['assignments']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PosCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: PosColors.blue.withValues(alpha: 0.12),
              child: Text(jsonString(member, 'name').isEmpty ? '?' : jsonString(member, 'name').substring(0, 1).toUpperCase(),
                  style: const TextStyle(color: PosColors.blue, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(jsonString(member, 'name'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(width: 8),
                      if (isOwner) const PosStatusBadge(label: 'Proprietário', tone: PosBadgeTone.info),
                      if (!active) const PosStatusBadge(label: 'Inativo', tone: PosBadgeTone.error),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(jsonString(member, 'email'), style: const TextStyle(color: PosColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final a in assignments)
                        Chip(
                          label: Text('${jsonString(a, 'restaurant_name')} · ${jsonString(a, 'role')}'),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isOwner)
              Wrap(
                spacing: 6,
                children: [
                  IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(member)),
                  IconButton(
                    tooltip: active ? 'Desativar' : 'Ativar',
                    icon: Icon(active ? Icons.person_off_outlined : Icons.person_outline),
                    onPressed: () => _toggleActive(member, !active),
                  ),
                  IconButton(
                    tooltip: 'Eliminar',
                    color: PosColors.error,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(member),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
