import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

class TablesPage extends StatefulWidget {
  const TablesPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends State<TablesPage> with AutoRefreshMixin<TablesPage> {
  List<Map<String, dynamic>> _zones = [];
  String? _zoneId;
  bool _loading = true;
  String? _error;
  final Map<String, Offset> _dragPositions = {};
  bool _layoutDirty = false;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _load();
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    super.dispose();
  }

  void _onSession() {
    _zoneId = null;
    if (mounted) _load();
  }

  @override
  Future<void> autoRefresh() async {
    if (_layoutDirty) return;
    await _load(silent: true);
  }

  Future<void> _load({bool silent = false}) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final seq = ++_loadSeq;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final raw = await widget.session.api.getJson('/api/v1/restaurants/$rest/zones');
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _zones = jsonMapList(raw);
        _dragPositions.clear();
        _layoutDirty = false;
        _error = null;
        if (_zoneId == null || !_zones.any((z) => z['id'] == _zoneId)) {
          _zoneId = _zones.isEmpty ? null : jsonString(_zones.first, 'id');
        }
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

  Map<String, dynamic>? get _zone {
    for (final z in _zones) {
      if (z['id'] == _zoneId) return z;
    }
    return null;
  }

  Future<void> _zoneDialog(Map<String, dynamic>? existing) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final controller = TextEditingController(text: existing == null ? '' : jsonString(existing, 'name'));
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Nova zona' : 'Renomear zona'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                labeledField(label: 'Nome da zona', controller: controller, hint: 'Sala principal, Esplanada, Balcão'),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  setLocal(() => error = 'Indique o nome da zona.');
                  return;
                }
                try {
                  if (existing == null) {
                    final created = jsonMap(await widget.session.api.postJson('/api/v1/restaurants/$rest/zones', body: {'name': name}));
                    _zoneId = jsonString(created, 'id');
                  } else {
                    await widget.session.api.putJson('/api/v1/zones/${existing['id']}', body: {'name': name});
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
    if (saved == true) await _load();
  }

  Future<void> _deleteZone(Map<String, dynamic> zone) async {
    final ok = await confirmDialog(context, title: 'Arquivar zona', message: 'Arquivar a zona "${jsonString(zone, 'name')}"? Só é possível se não tiver mesas.', destructive: true, confirmLabel: 'Arquivar');
    if (!ok) return;
    try {
      await widget.session.api.deleteJson('/api/v1/zones/${zone['id']}');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _tableDialog(Map<String, dynamic> zone, Map<String, dynamic>? existing) async {
    final label = TextEditingController(text: existing == null ? '' : jsonString(existing, 'label'));
    final capacity = TextEditingController(text: existing == null ? '4' : '${jsonInt(existing, 'capacity', 4)}');
    final width = TextEditingController(text: existing == null ? '140' : '${jsonInt(existing, 'width', 140)}');
    final height = TextEditingController(text: existing == null ? '90' : '${jsonInt(existing, 'height', 90)}');
    var zoneId = existing == null ? jsonString(zone, 'id') : jsonString(existing, 'zone_id');
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Nova mesa' : 'Editar mesa'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  labeledField(label: 'Etiqueta (ex.: 1, 2A, Esplanada 3)', controller: label),
                  Row(
                    children: [
                      Expanded(child: labeledField(label: 'Capacidade', controller: capacity)),
                      const SizedBox(width: 10),
                      Expanded(child: labeledField(label: 'Largura', controller: width)),
                      const SizedBox(width: 10),
                      Expanded(child: labeledField(label: 'Altura', controller: height)),
                    ],
                  ),
                  if (existing != null)
                    DropdownButtonFormField<String>(
                      initialValue: _zones.any((z) => z['id'] == zoneId) ? zoneId : null,
                      decoration: const InputDecoration(labelText: 'Zona'),
                      items: [for (final z in _zones) DropdownMenuItem(value: jsonString(z, 'id'), child: Text(jsonString(z, 'name')))],
                      onChanged: (v) => setLocal(() => zoneId = v ?? zoneId),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final cap = int.tryParse(capacity.text.trim());
                if (label.text.trim().isEmpty || cap == null || cap < 1) {
                  setLocal(() => error = 'Indique a etiqueta e uma capacidade válida.');
                  return;
                }
                final w = int.tryParse(width.text.trim()) ?? 140;
                final h = int.tryParse(height.text.trim()) ?? 90;
                try {
                  if (existing == null) {
                    await widget.session.api.postJson('/api/v1/zones/${zone['id']}/tables', body: {
                      'label': label.text.trim(),
                      'capacity': cap,
                      'position_x': 20,
                      'position_y': 20,
                      'width': w,
                      'height': h,
                    });
                  } else {
                    await widget.session.api.putJson('/api/v1/tables/${existing['id']}', body: {
                      'zone_id': zoneId,
                      'label': label.text.trim(),
                      'capacity': cap,
                      'width': w,
                      'height': h,
                    });
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar mesa'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _deleteTable(Map<String, dynamic> table) async {
    final ok = await confirmDialog(context, title: 'Remover mesa', message: 'Remover a mesa "${jsonString(table, 'label')}"? O QR deixa de funcionar para novas sessões.', destructive: true, confirmLabel: 'Remover');
    if (!ok) return;
    try {
      await widget.session.api.deleteJson('/api/v1/tables/${table['id']}');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _toggleDisabled(Map<String, dynamic> table) async {
    try {
      await widget.session.api.putJson('/api/v1/tables/${table['id']}/disabled', body: {'disabled': !jsonBool(table, 'disabled')});
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _saveLayout(Map<String, dynamic> zone) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final tables = jsonMapList(zone['tables']);
    if (_dragPositions.isEmpty) {
      showSnack(context, 'Arraste as mesas antes de guardar a disposição.');
      return;
    }
    final positions = <Map<String, dynamic>>[];
    for (final t in tables) {
      final id = jsonString(t, 'id');
      final p = _dragPositions[id];
      positions.add({
        'table_id': id,
        'position_x': p?.dx.round() ?? jsonInt(t, 'position_x'),
        'position_y': p?.dy.round() ?? jsonInt(t, 'position_y'),
      });
    }
    try {
      await widget.session.api.putJson('/api/v1/restaurants/$rest/layout', body: {'positions': positions});
      if (mounted) showSnack(context, 'Disposição guardada.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _showQR(Map<String, dynamic> table) async {
    final base = widget.session.api.config.baseUrl;
    final pngUrl = '$base/api/v1/tables/${table['id']}/qr.png?size=512';
    final pdfPath = '/api/v1/tables/${table['id']}/qr.pdf';
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('QR da mesa ${jsonString(table, 'label')}'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(border: Border.all(color: PosColors.border), borderRadius: BorderRadius.circular(12)),
                    child: Image.network(
                      pngUrl,
                      width: 260,
                      height: 260,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 260,
                        height: 260,
                        child: Center(child: Text('Não foi possível carregar a pré-visualização.', textAlign: TextAlign.center)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SelectableText(jsonString(table, 'qr_payload'), style: const TextStyle(fontSize: 11.5, color: PosColors.textSecondary)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      PosButton(
                        label: 'Descarregar PNG',
                        icon: Icons.download_rounded,
                        variant: PosButtonVariant.secondary,
                        onPressed: () async {
                          try {
                            final bytes = await widget.session.api.download('/api/v1/tables/${table['id']}/qr.png?size=512');
                            final saved = await saveBytes('mesa-${jsonString(table, 'label')}-qr.png', bytes);
                            if (mounted) showSnack(context, 'Guardado em $saved');
                          } catch (e) {
                            setLocal(() => error = errorText(e));
                          }
                        },
                      ),
                      PosButton(
                        label: 'Descarregar PDF',
                        icon: Icons.picture_as_pdf_outlined,
                        variant: PosButtonVariant.secondary,
                        onPressed: () async {
                          try {
                            final bytes = await widget.session.api.download(pdfPath);
                            final saved = await saveBytes('mesa-${jsonString(table, 'label')}-qr.pdf', bytes);
                            if (mounted) showSnack(context, 'Guardado em $saved');
                          } catch (e) {
                            setLocal(() => error = errorText(e));
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar'))],
        ),
      ),
    );
  }

  Future<void> _downloadRestaurantQR(bool pdf) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    try {
      if (pdf) {
        final bytes = await widget.session.api.download('/api/v1/restaurants/$rest/qr-codes.pdf');
        final saved = await saveBytes('qr-codes.pdf', bytes);
        if (mounted) showSnack(context, 'PDF guardado em $saved');
      } else {
        final bytes = await widget.session.api.download('/api/v1/restaurants/$rest/qr-codes.zip');
        final saved = await saveBytes('qr-codes.zip', bytes);
        if (mounted) showSnack(context, 'ZIP guardado em $saved');
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  String get _restaurantName {
    final name = jsonString(widget.session.selectedRestaurant ?? {}, 'name');
    return name.isEmpty ? 'Restaurante selecionado' : name;
  }

  Widget _restaurantCard(BuildContext context) {
    final activeRestaurants = widget.session.restaurants
        .where((r) => !jsonBool(r, 'archived'))
        .toList();
    final rest = widget.session.selectedRestaurantId;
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
                      'As zonas, mesas e códigos QR abaixo pertencem a este restaurante.',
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
                  key: const Key('tables-restaurant-selector'),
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
                        value != widget.session.selectedRestaurantId) {
                      widget.session.selectRestaurant(value);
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

  @override
  Widget build(BuildContext context) {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) {
      return const Padding(padding: EdgeInsets.all(24), child: PosEmptyState(icon: Icons.table_restaurant_outlined, title: 'Sem restaurante', message: 'Crie um restaurante primeiro.'));
    }
    final zone = _zone;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Mesas, zonas e QR',
            subtitle: 'Zonas, mesas com capacidade e posição, QR único por mesa e exportação em PDF/ZIP.',
            trailing: Wrap(
              spacing: 8,
              children: [
                PosButton(label: 'PDF de todas as mesas', icon: Icons.picture_as_pdf_outlined, variant: PosButtonVariant.secondary, onPressed: () => _downloadRestaurantQR(true)),
                PosButton(label: 'ZIP de QRs individuais', icon: Icons.folder_zip_outlined, variant: PosButtonVariant.secondary, onPressed: () => _downloadRestaurantQR(false)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _restaurantCard(context),
          const SizedBox(height: 16),
          if (_loading) const PosLoadingIndicator(),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (!_loading && _zones.isEmpty)
            PosEmptyState(
              icon: Icons.table_restaurant_outlined,
              title: 'Ainda sem zonas',
              message: 'Crie uma zona (ex.: Sala principal) e adicione as mesas com QR único.',
              action: PosButton(label: 'Criar zona', icon: Icons.add_rounded, onPressed: () => _zoneDialog(null)),
            ),
          if (_zones.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final z in _zones)
                        ChoiceChip(
                          label: Text('${jsonString(z, 'name')} (${jsonMapList(z['tables']).length})'),
                          selected: jsonString(z, 'id') == _zoneId,
                          onSelected: (_) => setState(() {
                            _zoneId = jsonString(z, 'id');
                            _dragPositions.clear();
                            _layoutDirty = false;
                          }),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(onPressed: () => _zoneDialog(null), icon: const Icon(Icons.add), label: const Text('Nova zona')),
              ],
            ),
            const SizedBox(height: 8),
            if (zone != null) ...[
              Row(
                children: [
                  Text('Zona: ${jsonString(zone, 'name')}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 8),
                  TextButton.icon(onPressed: () => _zoneDialog(zone), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Renomear')),
                  TextButton.icon(onPressed: () => _deleteZone(zone), icon: const Icon(Icons.archive_outlined, size: 18), label: const Text('Arquivar')),
                  const Spacer(),
                  PosButton(label: 'Adicionar mesa', icon: Icons.add_rounded, onPressed: () => _tableDialog(zone, null)),
                ],
              ),
              const SizedBox(height: 8),
              _floorPlan(context, zone),
              const SizedBox(height: 16),
              _tablesList(zone),
            ],
          ],
        ],
      ),
    );
  }

  Widget _floorPlan(BuildContext context, Map<String, dynamic> zone) {
    final tables = jsonMapList(zone['tables']);
    const canvasWidth = 920.0;
    const canvasHeight = 440.0;
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Planta (arraste as mesas para ajustar posições)', style: TextStyle(fontWeight: FontWeight.w600))),
              if (_layoutDirty) ...[
                TextButton(onPressed: () => setState(() { _dragPositions.clear(); _layoutDirty = false; }), child: const Text('Descartar')),
                const SizedBox(width: 6),
                PosButton(label: 'Guardar disposição', icon: Icons.save_outlined, onPressed: () => _saveLayout(zone)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (tables.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Sem mesas nesta zona.', style: TextStyle(color: PosColors.textSecondary))),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final scale = constraints.maxWidth < canvasWidth ? constraints.maxWidth / canvasWidth : 1.0;
                return FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: canvasWidth,
                    height: canvasHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: PosColors.background,
                        border: Border.all(color: PosColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final t in tables) _planTable(t),
                          if (scale < 1) const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _planTable(Map<String, dynamic> t) {
    final id = jsonString(t, 'id');
    final w = jsonInt(t, 'width', 140).clamp(80, 200).toDouble();
    final h = jsonInt(t, 'height', 90).clamp(60, 160).toDouble();
    final base = _dragPositions[id] ?? Offset(jsonInt(t, 'position_x').toDouble(), jsonInt(t, 'position_y').toDouble());
    final disabled = jsonBool(t, 'disabled');
    return Positioned(
      left: base.dx,
      top: base.dy,
      width: w,
      height: h,
      child: GestureDetector(
        onPanUpdate: (d) {
          final current = _dragPositions[id] ?? base;
          final next = Offset(
            (current.dx + d.delta.dx).clamp(0.0, 920.0 - w),
            (current.dy + d.delta.dy).clamp(0.0, 440.0 - h),
          );
          setState(() {
            _dragPositions[id] = next;
            _layoutDirty = true;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: disabled ? PosColors.border : PosColors.white,
            border: Border.all(color: disabled ? PosColors.textMuted : PosColors.blue, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(jsonString(t, 'label'), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${jsonInt(t, 'capacity')} lug.', style: const TextStyle(fontSize: 11, color: PosColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tablesList(Map<String, dynamic> zone) {
    final tables = jsonMapList(zone['tables']);
    if (tables.isEmpty) return const SizedBox.shrink();
    final base = widget.session.api.config.baseUrl;
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mesas (${tables.length})', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          for (final t in tables)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: PosColors.border))),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      '$base/api/v1/tables/${t['id']}/qr.png?size=128',
                      width: 56,
                      height: 56,
                      errorBuilder: (_, _, _) => const SizedBox(width: 56, height: 56, child: Icon(Icons.qr_code_2, color: PosColors.textMuted)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Mesa ${jsonString(t, 'label')}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(width: 8),
                            if (jsonBool(t, 'disabled')) const PosStatusBadge(label: 'Desativada', tone: PosBadgeTone.neutral),
                          ],
                        ),
                        Text('Capacidade ${jsonInt(t, 'capacity')} · ${jsonInt(t, 'width')}×${jsonInt(t, 'height')}',
                            style: const TextStyle(fontSize: 12.5, color: PosColors.textSecondary)),
                        Text('Token QR: ${shortId(jsonString(t, 'qr_token'))}', style: const TextStyle(fontSize: 12, color: PosColors.textMuted)),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 2,
                    children: [
                      TextButton.icon(onPressed: () => _showQR(t), icon: const Icon(Icons.qr_code_2), label: const Text('QR')),
                      IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () => _tableDialog(zone, t)),
                      IconButton(
                        tooltip: jsonBool(t, 'disabled') ? 'Ativar' : 'Desativar',
                        icon: Icon(jsonBool(t, 'disabled') ? Icons.toggle_off_outlined : Icons.toggle_on_outlined),
                        onPressed: () => _toggleDisabled(t),
                      ),
                      IconButton(tooltip: 'Remover', icon: const Icon(Icons.delete_outline), onPressed: () => _deleteTable(t)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
