import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

String _menuStatusLabel(String status) {
  switch (status) {
    case 'published':
      return 'Publicado';
    case 'archived':
      return 'Arquivado';
    default:
      return 'Rascunho';
  }
}

PosBadgeTone _menuStatusTone(String status) {
  switch (status) {
    case 'published':
      return PosBadgeTone.success;
    case 'archived':
      return PosBadgeTone.warning;
    default:
      return PosBadgeTone.neutral;
  }
}

String _formatMenuDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final local = parsed.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} ${two(local.hour)}:${two(local.minute)}';
}

class MenusPage extends StatefulWidget {
  const MenusPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<MenusPage> createState() => _MenusPageState();
}

class _MenusPageState extends State<MenusPage> {
  List<Map<String, dynamic>> _menus = [];
  List<Map<String, dynamic>> _groups = [];
  String? _menuId;
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? get _menu {
    for (final m in _menus) {
      if (m['id'] == _menuId) return m;
    }
    return _menus.isEmpty ? null : _menus.first;
  }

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
    _menuId = null;
    if (mounted) _load();
  }

  Future<void> _load() async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.session.api.getJson('/api/v1/restaurants/$rest/menus'),
        widget.session.api.getJson('/api/v1/restaurants/$rest/modifier-groups'),
      ]);
      if (!mounted) return;
      setState(() {
        _menus = jsonMapList(results[0]);
        _groups = jsonMapList(results[1]);
        if (_menuId == null || !_menus.any((m) => m['id'] == _menuId)) {
          _menuId = _menus.isEmpty ? null : jsonString(_menus.first, 'id');
        }
      });
    } on PosApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveMenu({Map<String, dynamic>? existing}) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    var type = jsonString(existing ?? {}, 'type', 'dine_in');
    final name = TextEditingController(
      text: jsonString(existing ?? {}, 'name'),
    );
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Novo menu' : 'Renomear menu'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                if (existing == null)
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: const [
                      DropdownMenuItem(
                        value: 'dine_in',
                        child: Text('Dine-In (sala)'),
                      ),
                      DropdownMenuItem(
                        value: 'takeaway',
                        child: Text('Takeaway'),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => type = v ?? 'dine_in'),
                  ),
                const SizedBox(height: 12),
                labeledField(label: 'Nome', controller: name),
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
                try {
                  final created = jsonMap(
                    await widget.session.api.postJson(
                      '/api/v1/restaurants/$rest/menus',
                      body: {'type': type, 'name': name.text.trim()},
                    ),
                  );
                  _menuId = jsonString(created, 'id');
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

  Future<void> _saveCategory(
    String menuId,
    Map<String, dynamic>? existing,
  ) async {
    final namePt = TextEditingController(
      text: jsonString(existing ?? {}, 'name_pt'),
    );
    final nameEn = TextEditingController(
      text: jsonString(existing ?? {}, 'name_en'),
    );
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Nova categoria' : 'Editar categoria'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                labeledField(label: 'Nome (PT)', controller: namePt),
                labeledField(label: 'Nome (EN)', controller: nameEn),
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
                final body = {
                  'name_pt': namePt.text.trim(),
                  'name_en': nameEn.text.trim(),
                };
                try {
                  if (existing == null) {
                    await widget.session.api.postJson(
                      '/api/v1/menus/$menuId/categories',
                      body: body,
                    );
                  } else {
                    await widget.session.api.putJson(
                      '/api/v1/categories/${existing['id']}',
                      body: body,
                    );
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

  Future<void> _reorderCategories(
    Map<String, dynamic> menu,
    int index,
    int delta,
  ) async {
    final categories = jsonMapList(menu['categories'])
        .map((c) => jsonString(c, 'id'))
        .toList();
    final target = index + delta;
    if (target < 0 || target >= categories.length) return;
    final moved = categories.removeAt(index);
    categories.insert(target, moved);
    try {
      await widget.session.api.putJson(
        '/api/v1/menus/${menu['id']}/categories/reorder',
        body: {'category_ids': categories},
      );
      await _load();
    } on PosApiException catch (e) {
      showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deleteCategory(Map<String, dynamic> category) async {
    final ok = await confirmDialog(
      context,
      title: 'Remover categoria',
      message:
          'Remover "${jsonString(category, 'name_pt')}"? Os produtos arquivados mantêm o histórico.',
      destructive: true,
      confirmLabel: 'Remover',
    );
    if (!ok) return;
    try {
      await widget.session.api.deleteJson(
        '/api/v1/categories/${category['id']}',
      );
      await _load();
    } on PosApiException catch (e) {
      showSnack(context, e.message, error: true);
    }
  }

  Future<void> _editProduct(
    Map<String, dynamic> menu,
    Map<String, dynamic>? existing,
  ) async {
    final categories = jsonMapList(menu['categories']);
    final namePt = TextEditingController(
      text: jsonString(existing ?? {}, 'name_pt'),
    );
    final nameEn = TextEditingController(
      text: jsonString(existing ?? {}, 'name_en'),
    );
    final descPt = TextEditingController(
      text: jsonString(existing ?? {}, 'description_pt'),
    );
    final descEn = TextEditingController(
      text: jsonString(existing ?? {}, 'description_en'),
    );
    final price = TextEditingController(
      text: existing == null
          ? ''
          : formatCentsPlain(jsonInt(existing, 'price_cents')),
    );
    final allergens = TextEditingController(
      text: jsonStringList(existing?['allergens']).join(', '),
    );
    final dietary = TextEditingController(
      text: jsonStringList(existing?['dietary']).join(', '),
    );
    final availableFrom = TextEditingController(
      text: jsonString(existing ?? {}, 'available_from'),
    );
    final availableUntil = TextEditingController(
      text: jsonString(existing ?? {}, 'available_until'),
    );
    final availableStart = TextEditingController(
      text: jsonString(existing ?? {}, 'available_start_time'),
    );
    final availableEnd = TextEditingController(
      text: jsonString(existing ?? {}, 'available_end_time'),
    );
    final availableDays = <int>{
      for (final d in (existing?['available_days'] as List? ?? const []))
        if (d is int) d else int.tryParse('$d') ?? -1,
    }..remove(-1);
    var dailySpecial = jsonBool(existing ?? {}, 'daily_special');
    final photoPath = TextEditingController();
    final prepMinutes = TextEditingController(
      text: '${jsonInt(existing ?? {}, 'prep_minutes', 0)}',
    );
    var vat = jsonInt(existing ?? {}, 'vat_rate_bps', 2300);
    if (![2300, 1300, 600, 0].contains(vat)) vat = 2300;
    var station = jsonString(existing ?? {}, 'station', 'kitchen');
    var categoryId = existing == null
        ? (categories.isEmpty ? null : jsonString(categories.first, 'id'))
        : existing['category_id'] as String?;
    var inStock = existing == null
        ? true
        : jsonBool(existing, 'in_stock', true);
    var enabled = existing == null ? true : jsonBool(existing, 'enabled', true);
    final groupIds = {...jsonStringList(existing?['modifier_group_ids'])};
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Novo produto' : 'Editar produto'),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Nome (PT)',
                          controller: namePt,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Nome (EN)',
                          controller: nameEn,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Descrição (PT)',
                          controller: descPt,
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Descrição (EN)',
                          controller: descEn,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Preço (€, IVA incluído)',
                          controller: price,
                          hint: '12.50',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: vat,
                          decoration: const InputDecoration(
                            labelText: 'Taxa de IVA',
                          ),
                          items: const [
                            DropdownMenuItem(value: 2300, child: Text('23%')),
                            DropdownMenuItem(value: 1300, child: Text('13%')),
                            DropdownMenuItem(value: 600, child: Text('6%')),
                            DropdownMenuItem(value: 0, child: Text('0%')),
                          ],
                          onChanged: (v) => setLocal(() => vat = v ?? 2300),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          value:
                              categoryId != null &&
                                  categories.any((c) => c['id'] == categoryId)
                              ? categoryId
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Sem categoria'),
                            ),
                            for (final c in categories)
                              DropdownMenuItem<String?>(
                                value: jsonString(c, 'id'),
                                child: Text(jsonString(c, 'name_pt')),
                              ),
                          ],
                          onChanged: (v) => setLocal(() => categoryId = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: station == 'bar' ? 'bar' : 'kitchen',
                          decoration: const InputDecoration(
                            labelText: 'Estação de preparação',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'kitchen',
                              child: Text('Cozinha'),
                            ),
                            DropdownMenuItem(value: 'bar', child: Text('Bar')),
                          ],
                          onChanged: (v) =>
                              setLocal(() => station = v ?? 'kitchen'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  labeledField(
                    label: 'Tempo de preparação (minutos, 0 = usar aviso da estação)',
                    controller: prepMinutes,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Alergénios (separados por vírgula)',
                          controller: allergens,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Dietas (separadas por vírgula)',
                          controller: dietary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Disponibilidade e destaque',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Disponível desde (AAAA-MM-DD)',
                          controller: availableFrom,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Disponível até (AAAA-MM-DD)',
                          controller: availableUntil,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Hora início (HH:MM)',
                          controller: availableStart,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Hora fim (HH:MM)',
                          controller: availableEnd,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Dias disponíveis (nenhum = todos)',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final entry in const {
                        0: 'Dom',
                        1: 'Seg',
                        2: 'Ter',
                        3: 'Qua',
                        4: 'Qui',
                        5: 'Sex',
                        6: 'Sáb',
                      }.entries)
                        FilterChip(
                          label: Text(entry.value),
                          selected: availableDays.contains(entry.key),
                          onSelected: (v) => setLocal(() {
                            if (v) {
                              availableDays.add(entry.key);
                            } else {
                              availableDays.remove(entry.key);
                            }
                          }),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 12,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: dailySpecial,
                            onChanged: (v) =>
                                setLocal(() => dailySpecial = v ?? false),
                          ),
                          const Text('Especial do dia'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: enabled,
                            onChanged: (v) =>
                                setLocal(() => enabled = v ?? true),
                          ),
                          const Text('Publicado no site'),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: inStock,
                            onChanged: (v) =>
                                setLocal(() => inStock = v ?? true),
                          ),
                          const Text('Disponível (não esgotado)'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Grupos de modificadores',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_groups.isEmpty)
                    const Text(
                      'Ainda sem grupos de modificadores.',
                      style: TextStyle(
                        color: PosColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final g in _groups)
                          FilterChip(
                            label: Text(jsonString(g, 'name_pt')),
                            selected: groupIds.contains(jsonString(g, 'id')),
                            onSelected: (v) => setLocal(() {
                              if (v) {
                                groupIds.add(jsonString(g, 'id'));
                              } else {
                                groupIds.remove(jsonString(g, 'id'));
                              }
                            }),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  if (existing != null && jsonBool(existing, 'has_photo'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              '${widget.session.api.config.baseUrl}/api/v1/products/${existing['id']}/photo?size=thumb&v=${Uri.encodeQueryComponent(jsonString(existing, 'updated_at'))}',
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 80,
                                height: 80,
                                color: PosColors.border,
                                alignment: Alignment.center,
                                child: const Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Foto atual otimizada (miniatura usada no painel).',
                              style: TextStyle(
                                color: PosColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  labeledField(
                    label: 'Foto (caminho local do ficheiro JPEG/PNG/WebP)',
                    controller: photoPath,
                    hint: existing != null && jsonBool(existing, 'has_photo')
                        ? 'Já tem foto; indique um novo caminho para substituir'
                        : '/caminho/foto.jpg',
                  ),
                  if (existing != null && jsonBool(existing, 'has_photo'))
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          await widget.session.api.deleteJson(
                            '/api/v1/products/${existing['id']}/photo',
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on PosApiException catch (e) {
                          setLocal(() => error = e.message);
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remover foto'),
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
                final cents = parseCents(price.text);
                if (namePt.text.trim().isEmpty || cents == null || cents < 0) {
                  setLocal(
                    () => error = 'Indique o nome (PT) e um preço válido.',
                  );
                  return;
                }
                final prep = int.tryParse(prepMinutes.text.trim()) ?? 0;
                if (prep < 0 || prep > 240) {
                  setLocal(
                    () => error =
                        'Tempo de preparação deve estar entre 0 e 240 minutos.',
                  );
                  return;
                }
                final body = {
                  'category_id': categoryId,
                  'name_pt': namePt.text.trim(),
                  'name_en': nameEn.text.trim(),
                  'description_pt': descPt.text.trim(),
                  'description_en': descEn.text.trim(),
                  'price_cents': cents,
                  'vat_rate_bps': vat,
                  'allergens': _splitTags(allergens.text),
                  'dietary': _splitTags(dietary.text),
                  'station': station,
                  'prep_minutes': prep,
                  'in_stock': inStock,
                  'enabled': enabled,
                  'available_from': availableFrom.text.trim(),
                  'available_until': availableUntil.text.trim(),
                  'available_days': availableDays.toList()..sort(),
                  'available_start_time': availableStart.text.trim(),
                  'available_end_time': availableEnd.text.trim(),
                  'daily_special': dailySpecial,
                };
                try {
                  final String productId;
                  if (existing == null) {
                    final created = jsonMap(
                      await widget.session.api.postJson(
                        '/api/v1/menus/${menu['id']}/products',
                        body: body,
                      ),
                    );
                    productId = jsonString(created, 'id');
                  } else {
                    productId = jsonString(existing, 'id');
                    await widget.session.api.putJson(
                      '/api/v1/products/$productId',
                      body: body,
                    );
                  }
                  await widget.session.api.putJson(
                    '/api/v1/products/$productId/modifier-groups',
                    body: {'group_ids': groupIds.toList()},
                  );
                  if (photoPath.text.trim().isNotEmpty) {
                    await _uploadPhoto(productId, photoPath.text.trim());
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                } catch (e) {
                  setLocal(() => error = errorText(e));
                }
              },
              child: const Text('Guardar produto'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _uploadPhoto(String productId, String path) async {
    final file = File(path);
    if (!await file.exists())
      throw PosApiException('Ficheiro de foto não encontrado: $path');
    final bytes = await file.readAsBytes();
    final lower = path.toLowerCase();
    final contentType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    await widget.session.api.uploadBytes(
      'PUT',
      '/api/v1/products/$productId/photo',
      bytes,
      contentType,
    );
  }

  List<String> _splitTags(String raw) =>
      raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _editMenuSchedule(Map<String, dynamic> menu) async {
    final from = TextEditingController(
      text: jsonString(menu, 'available_from'),
    );
    final until = TextEditingController(
      text: jsonString(menu, 'available_until'),
    );
    final days = <int>{
      for (final d in (menu['available_days'] as List? ?? const []))
        if (d is int) d else int.tryParse('$d') ?? -1,
    }..remove(-1);
    var active = jsonBool(menu, 'active', true);
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Horário do menu "${jsonString(menu, 'name')}"'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Menu ativo'),
                  subtitle: const Text(
                    'Quando inativo ou fora do horário, os produtos não aparecem no site.',
                  ),
                  value: active,
                  onChanged: (v) => setLocal(() => active = v ?? true),
                ),
                labeledField(
                  label: 'Disponível desde (AAAA-MM-DD)',
                  controller: from,
                ),
                labeledField(
                  label: 'Disponível até (AAAA-MM-DD)',
                  controller: until,
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Dias disponíveis (nenhum = todos)',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final entry in const {
                      0: 'Dom',
                      1: 'Seg',
                      2: 'Ter',
                      3: 'Qua',
                      4: 'Qui',
                      5: 'Sex',
                      6: 'Sáb',
                    }.entries)
                      FilterChip(
                        label: Text(entry.value),
                        selected: days.contains(entry.key),
                        onSelected: (v) => setLocal(() {
                          if (v) {
                            days.add(entry.key);
                          } else {
                            days.remove(entry.key);
                          }
                        }),
                      ),
                  ],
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
                try {
                  await widget.session.api.putJson(
                    '/api/v1/menus/${menu['id']}/schedule',
                    body: {
                      'active': active,
                      'available_from': from.text.trim(),
                      'available_until': until.text.trim(),
                      'available_days': days.toList()..sort(),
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
    if (saved == true) {
      showSnack(context, 'Horário do menu atualizado.');
      await _load();
    }
  }

  Future<void> _publishMenu(Map<String, dynamic> menu) async {
    final note = await promptText(
      context,
      title: 'Publicar menu "${jsonString(menu, 'name')}"',
      label: 'Nota da versão (opcional)',
    );
    if (note == null) return;
    try {
      await widget.session.api.putJson(
        '/api/v1/menus/${menu['id']}/status',
        body: {'status': 'published', 'note': note},
      );
      if (!mounted) return;
      showSnack(context, 'Menu publicado como nova versão.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _setMenuStatus(Map<String, dynamic> menu, String status) async {
    final isArchive = status == 'archived';
    final isDraft = status == 'draft';
    final ok = await confirmDialog(
      context,
      title: isArchive
          ? 'Arquivar menu'
          : isDraft
          ? 'Passar menu a rascunho'
          : 'Publicar menu',
      message: isArchive
          ? 'O menu deixa de aparecer no site e não aceita novos pedidos. Pode reabri-lo como rascunho mais tarde.'
          : 'O menu deixa de aparecer no site e não aceita novos pedidos até ser publicado novamente. Os produtos e categorias permanecem guardados.',
      confirmLabel: isArchive
          ? 'Arquivar'
          : isDraft
          ? 'Passar a rascunho'
          : 'Publicar',
      destructive: isArchive,
    );
    if (!ok) return;
    try {
      await widget.session.api.putJson(
        '/api/v1/menus/${menu['id']}/status',
        body: {'status': status},
      );
      if (!mounted) return;
      showSnack(context, 'Estado do menu atualizado.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _showMenuVersions(Map<String, dynamic> menu) async {
    List<Map<String, dynamic>> versions;
    try {
      versions = jsonMapList(
        await widget.session.api.getJson(
          '/api/v1/menus/${menu['id']}/versions',
        ),
      );
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    final restoreVersion = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Versões de "${jsonString(menu, 'name')}"'),
        content: SizedBox(
          width: 520,
          child: versions.isEmpty
              ? const Text(
                  'Ainda não existem versões publicadas. Publique o menu para criar a primeira versão.',
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: versions.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final v = versions[index];
                      final version = jsonInt(v, 'version');
                      final note = jsonString(v, 'note');
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Versão $version',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${_formatMenuDate(jsonString(v, 'created_at'))}${note.isEmpty ? '' : ' · $note'}',
                        ),
                        trailing: TextButton(
                          onPressed: () => Navigator.pop(ctx, version),
                          child: const Text('Restaurar'),
                        ),
                      );
                    },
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
    if (restoreVersion == null || restoreVersion <= 0) return;
    if (!mounted) return;
    final note = await promptText(
      context,
      title: 'Restaurar versão $restoreVersion',
      label: 'Nota da nova versão (opcional)',
    );
    if (note == null) return;
    try {
      await widget.session.api.postJson(
        '/api/v1/menus/${menu['id']}/versions/$restoreVersion/restore',
        body: {'note': note},
      );
      if (!mounted) return;
      showSnack(context, 'Versão $restoreVersion restaurada e publicada.');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Widget _menuStatusPanel(BuildContext context, Map<String, dynamic> menu) {
    final status = jsonString(menu, 'status', 'published').isEmpty
        ? 'published'
        : jsonString(menu, 'status', 'published');
    final publishedVersion = jsonInt(menu, 'published_version');
    final publishedAt = jsonString(menu, 'published_at');
    final archived = status == 'archived';
    return PosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Estado de publicação',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PosStatusBadge(
                label: _menuStatusLabel(status),
                tone: _menuStatusTone(status),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            publishedVersion > 0
                ? 'Versão publicada v$publishedVersion${publishedAt.isEmpty ? '' : ' · ${_formatMenuDate(publishedAt)}'}'
                : 'Ainda sem versão publicada.',
            style: const TextStyle(color: PosColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (status != 'published')
                PosButton(
                  label: 'Publicar',
                  icon: Icons.publish_rounded,
                  onPressed: () => _publishMenu(menu),
                ),
              if (status != 'draft')
                TextButton.icon(
                  onPressed: () => _setMenuStatus(menu, 'draft'),
                  icon: Icon(
                    archived
                        ? Icons.unarchive_outlined
                        : Icons.edit_note_rounded,
                  ),
                  label: Text(
                    archived ? 'Reabrir como rascunho' : 'Passar a rascunho',
                  ),
                ),
              if (status != 'archived')
                TextButton.icon(
                  onPressed: () => _setMenuStatus(menu, 'archived'),
                  icon: const Icon(Icons.archive_outlined),
                  label: const Text('Arquivar'),
                ),
              TextButton.icon(
                onPressed: () => _showMenuVersions(menu),
                icon: const Icon(Icons.history_rounded),
                label: const Text('Versões'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _bulkPrices(Map<String, dynamic> menu) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final products = jsonMapList(menu['products'])
        .where((p) => p['archived_at'] == null)
        .toList();
    if (products.isEmpty) return;
    final controllers = <String, TextEditingController>{
      for (final p in products)
        jsonString(p, 'id'): TextEditingController(
          text: formatCentsPlain(jsonInt(p, 'price_cents')),
        ),
    };
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Editar preços — ${jsonString(menu, 'name')}'),
          content: SizedBox(
            width: 520,
            height: 460,
            child: Column(
              children: [
                if (error != null) PosErrorMessage(message: error!),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Os preços são independentes por localização.',
                    style: TextStyle(color: PosColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final p in products)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(child: Text(jsonString(p, 'name_pt'))),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 120,
                                child: TextFormField(
                                  key: ValueKey('bulk-price-${p['id']}'),
                                  controller: controllers[jsonString(p, 'id')],
                                  decoration: const InputDecoration(
                                    labelText: 'Preço (€)',
                                    isDense: true,
                                  ),
                                ),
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
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final updates = <Map<String, dynamic>>[];
                for (final p in products) {
                  final cents = parseCents(
                    controllers[jsonString(p, 'id')]!.text,
                  );
                  if (cents == null || cents < 0) {
                    setLocal(
                      () => error =
                          'Preço inválido para ${jsonString(p, 'name_pt')}.',
                    );
                    return;
                  }
                  updates.add({
                    'product_id': jsonString(p, 'id'),
                    'price_cents': cents,
                  });
                }
                try {
                  await widget.session.api.putJson(
                    '/api/v1/restaurants/$rest/product-prices',
                    body: {'updates': updates},
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar preços'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      showSnack(context, 'Preços atualizados.');
      await _load();
    }
  }

  Future<void> _shareProduct(Map<String, dynamic> product) async {
    final restaurants = widget.session.restaurants;
    final options = <Map<String, String>>[];
    try {
      for (final r in restaurants) {
        if (jsonBool(r, 'archived')) continue;
        final id = jsonString(r, 'id');
        final menus = id == widget.session.selectedRestaurantId
            ? _menus
            : jsonMapList(
                await widget.session.api.getJson(
                  '/api/v1/restaurants/$id/menus',
                ),
              );
        for (final m in menus) {
          if (jsonString(m, 'id') == jsonString(product, 'menu_id')) continue;
          options.add({
            'id': jsonString(m, 'id'),
            'label':
                '${jsonString(r, 'name')} · ${jsonString(m, 'name')} (${jsonString(m, 'type') == 'takeaway' ? 'Takeaway' : 'Dine-In'})',
          });
        }
      }
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      return;
    }
    if (!mounted) return;
    if (options.isEmpty) {
      showSnack(
        context,
        'Crie um menu noutra localização antes de partilhar.',
        error: true,
      );
      return;
    }
    final selected = <String>{};
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Partilhar "${jsonString(product, 'name_pt')}"'),
          content: SizedBox(
            width: 480,
            height: 380,
            child: Column(
              children: [
                if (error != null) PosErrorMessage(message: error!),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Cria cópias ligadas com preço editável em cada localização.',
                    style: TextStyle(color: PosColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final o in options)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(o['label']!),
                          value: selected.contains(o['id']),
                          onChanged: (v) => setLocal(() {
                            if (v == true) {
                              selected.add(o['id']!);
                            } else {
                              selected.remove(o['id']);
                            }
                          }),
                        ),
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
                if (selected.isEmpty) {
                  setLocal(() => error = 'Escolha pelo menos um menu.');
                  return;
                }
                try {
                  await widget.session.api.postJson(
                    '/api/v1/products/${product['id']}/share',
                    body: {
                      'target_menu_ids': selected.toList(),
                      'copy_photo': true,
                    },
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Partilhar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      showSnack(context, 'Produto partilhado.');
      await _load();
    }
  }

  Future<void> _cloneProduct(Map<String, dynamic> product) async {
    final targets = _menus.where((m) => m['id'] != product['menu_id']).toList();
    if (targets.isEmpty) {
      showSnack(
        context,
        'Crie outro menu (por exemplo Takeaway) antes de clonar.',
        error: true,
      );
      return;
    }
    var targetId = jsonString(targets.first, 'id');
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Clonar "${jsonString(product, 'name_pt')}"'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                const Text(
                  'O clone começa com o mesmo preço e pode ser editado independentemente.',
                  style: TextStyle(color: PosColors.textSecondary),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: targetId,
                  decoration: const InputDecoration(
                    labelText: 'Menu de destino',
                  ),
                  items: [
                    for (final m in targets)
                      DropdownMenuItem(
                        value: jsonString(m, 'id'),
                        child: Text(jsonString(m, 'name')),
                      ),
                  ],
                  onChanged: (v) => setLocal(() => targetId = v ?? targetId),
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
                try {
                  await widget.session.api.postJson(
                    '/api/v1/products/${product['id']}/clone',
                    body: {'target_menu_id': targetId, 'category_id': null},
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Clonar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      showSnack(context, 'Produto clonado.');
      await _load();
    }
  }

  Future<void> _saveGroup(Map<String, dynamic>? existing) async {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) return;
    final namePt = TextEditingController(
      text: jsonString(existing ?? {}, 'name_pt'),
    );
    final nameEn = TextEditingController(
      text: jsonString(existing ?? {}, 'name_en'),
    );
    var required = jsonBool(existing ?? {}, 'required');
    final minSel = TextEditingController(
      text: '${jsonInt(existing ?? {}, 'min_selections', 0)}',
    );
    final maxSel = TextEditingController(
      text: '${jsonInt(existing ?? {}, 'max_selections', 1)}',
    );
    final options = <Map<String, dynamic>>[];
    for (final o in jsonMapList(existing?['options'])) {
      options.add({
        'name_pt': jsonString(o, 'name_pt'),
        'name_en': jsonString(o, 'name_en'),
        'price_adjustment_cents': jsonInt(o, 'price_adjustment_cents'),
        'price_text': formatCentsPlain(jsonInt(o, 'price_adjustment_cents')),
      });
    }
    if (existing == null) {
      options.add({
        'name_pt': '',
        'name_en': '',
        'price_adjustment_cents': 0,
        'price_text': '0.00',
      });
    }
    String? error;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            existing == null ? 'Novo grupo de modificadores' : 'Editar grupo',
          ),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) PosErrorMessage(message: error!),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Nome (PT)',
                          controller: namePt,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Nome (EN)',
                          controller: nameEn,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: labeledField(
                          label: 'Mínimo',
                          controller: minSel,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: labeledField(
                          label: 'Máximo',
                          controller: maxSel,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        children: [
                          Checkbox(
                            value: required,
                            onChanged: (v) =>
                                setLocal(() => required = v ?? false),
                          ),
                          const Text(
                            'Obrigatório',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Opções',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => setLocal(
                          () => options.add({
                            'name_pt': '',
                            'name_en': '',
                            'price_adjustment_cents': 0,
                            'price_text': '0.00',
                          }),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('Opção'),
                      ),
                    ],
                  ),
                  for (var i = 0; i < options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: ValueKey('opt-pt-$i-${existing?['id']}'),
                              initialValue: options[i]['name_pt'] as String,
                              decoration: const InputDecoration(
                                labelText: 'Nome PT',
                                isDense: true,
                              ),
                              onChanged: (v) =>
                                  options[i]['name_pt'] = v.trim(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextFormField(
                              key: ValueKey('opt-en-$i-${existing?['id']}'),
                              initialValue: options[i]['name_en'] as String,
                              decoration: const InputDecoration(
                                labelText: 'Nome EN',
                                isDense: true,
                              ),
                              onChanged: (v) =>
                                  options[i]['name_en'] = v.trim(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 90,
                            child: TextFormField(
                              key: ValueKey('opt-p-$i-${existing?['id']}'),
                              initialValue: options[i]['price_text'] as String,
                              decoration: const InputDecoration(
                                labelText: 'Acréscimo €',
                                isDense: true,
                              ),
                              onChanged: (v) =>
                                  options[i]['price_text'] = v.trim(),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: options.length <= 1
                                ? null
                                : () => setLocal(() => options.removeAt(i)),
                          ),
                        ],
                      ),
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
                final optionPayload = <Map<String, dynamic>>[];
                for (final o in options) {
                  final cents = parseCents(o['price_text'] as String? ?? '');
                  if ((o['name_pt'] as String? ?? '').isEmpty ||
                      cents == null) {
                    setLocal(
                      () => error =
                          'Cada opção precisa de nome PT e acréscimo válido.',
                    );
                    return;
                  }
                  optionPayload.add({
                    'name_pt': o['name_pt'],
                    'name_en': o['name_en'] ?? '',
                    'price_adjustment_cents': cents,
                  });
                }
                final body = {
                  'name_pt': namePt.text.trim(),
                  'name_en': nameEn.text.trim(),
                  'required': required,
                  'min_selections': int.tryParse(minSel.text.trim()) ?? 0,
                  'max_selections': int.tryParse(maxSel.text.trim()) ?? 1,
                  'options': optionPayload,
                };
                try {
                  if (existing == null) {
                    await widget.session.api.postJson(
                      '/api/v1/restaurants/$rest/modifier-groups',
                      body: body,
                    );
                  } else {
                    await widget.session.api.putJson(
                      '/api/v1/modifier-groups/${existing['id']}',
                      body: body,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on PosApiException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Guardar grupo'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.session.selectedRestaurantId;
    if (rest == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosEmptyState(
          icon: Icons.restaurant_menu_outlined,
          title: 'Sem restaurante',
          message: 'Crie um restaurante primeiro.',
        ),
      );
    }
    final menu = _menu;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Menus e produtos',
            subtitle: 'Menus Dine-In e Takeaway, categorias, produtos, modificadores e preços independentes.',
            trailing: Wrap(
              spacing: 8,
              children: [
                PosButton(
                  label: 'Novo menu',
                  icon: Icons.add_rounded,
                  variant: PosButtonVariant.secondary,
                  onPressed: () => _saveMenu(),
                ),
                if (menu != null)
                  PosButton(
                    label: 'Novo produto',
                    icon: Icons.add_rounded,
                    onPressed: () => _editProduct(menu, null),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_loading) const PosLoadingIndicator(),
          if (_error != null) PosErrorMessage(message: _error!, onRetry: _load),
          if (!_loading && _menus.isEmpty)
            PosEmptyState(
              icon: Icons.restaurant_menu_outlined,
              title: 'Ainda sem menus',
              message: 'Crie os menus Dine-In e Takeaway deste restaurante.',
              action: PosButton(
                label: 'Criar menu Dine-In',
                icon: Icons.add_rounded,
                onPressed: () => _saveMenu(),
              ),
            ),
          if (_menus.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _menus)
                  ChoiceChip(
                    label: Text(
                      '${jsonString(m, 'name')} (${jsonString(m, 'type') == 'takeaway' ? 'Takeaway' : 'Dine-In'}) · ${_menuStatusLabel(jsonString(m, 'status', 'published'))}',
                    ),
                    selected: jsonString(m, 'id') == _menuId,
                    onSelected: (_) =>
                        setState(() => _menuId = jsonString(m, 'id')),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (menu != null)
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => _saveMenu(existing: menu),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Renomear menu selecionado'),
                  ),
                  TextButton.icon(
                    onPressed: () => _editMenuSchedule(menu),
                    icon: const Icon(Icons.schedule_rounded),
                    label: const Text('Horário do menu'),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            if (menu != null) ...[
              _menuStatusPanel(context, menu),
              const SizedBox(height: 16),
              _menuBody(context, menu),
            ],
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Grupos de modificadores',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PosButton(
                label: 'Novo grupo',
                icon: Icons.add_rounded,
                variant: PosButtonVariant.secondary,
                onPressed: () => _saveGroup(null),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_groups.isEmpty)
            const Text(
              'Ainda sem grupos de modificadores.',
              style: TextStyle(color: PosColors.textSecondary),
            )
          else
            for (final g in _groups)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PosCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  jsonString(g, 'name_pt'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (jsonBool(g, 'required'))
                                  const PosStatusBadge(
                                    label: 'Obrigatório',
                                    tone: PosBadgeTone.warning,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Seleções: ${jsonInt(g, 'min_selections')}–${jsonInt(g, 'max_selections')} · Opções: ${jsonMapList(g['options']).map((o) => '${jsonString(o, 'name_pt')} (${formatCents(jsonInt(o, 'price_adjustment_cents'))})').join(', ')}',
                              style: const TextStyle(
                                color: PosColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _saveGroup(g),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _menuBody(BuildContext context, Map<String, dynamic> menu) {
    final categories = jsonMapList(menu['categories']);
    final products = jsonMapList(menu['products'])
        .where((p) => p['archived_at'] == null)
        .toList();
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
                    child: Text(
                      'Categorias',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        _saveCategory(jsonString(menu, 'id'), null),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova categoria'),
                  ),
                ],
              ),
              if (categories.isEmpty)
                const Text(
                  'Sem categorias. Crie uma para organizar os produtos.',
                  style: TextStyle(color: PosColors.textSecondary),
                )
              else
                for (var i = 0; i < categories.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      '${jsonString(categories[i], 'name_pt')} · ${jsonString(categories[i], 'name_en')}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Subir',
                          icon: const Icon(Icons.arrow_upward, size: 18),
                          onPressed: i == 0
                              ? null
                              : () => _reorderCategories(menu, i, -1),
                        ),
                        IconButton(
                          tooltip: 'Descer',
                          icon: const Icon(Icons.arrow_downward, size: 18),
                          onPressed: i == categories.length - 1
                              ? null
                              : () => _reorderCategories(menu, i, 1),
                        ),
                        IconButton(
                          tooltip: 'Editar',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _saveCategory(
                            jsonString(menu, 'id'),
                            categories[i],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remover',
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => _deleteCategory(categories[i]),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Produtos (${products.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: products.isEmpty
                        ? null
                        : () => _bulkPrices(menu),
                    icon: const Icon(Icons.price_change_outlined),
                    label: const Text('Editar preços'),
                  ),
                  TextButton.icon(
                    onPressed: () => _editProduct(menu, null),
                    icon: const Icon(Icons.add),
                    label: const Text('Novo produto'),
                  ),
                ],
              ),
              if (products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Sem produtos neste menu.',
                    style: TextStyle(color: PosColors.textSecondary),
                  ),
                )
              else
                for (final p in products) _productRow(context, p),
            ],
          ),
        ),
      ],
    );
  }

  Widget _productRow(BuildContext context, Map<String, dynamic> p) {
    final categoryName =
        jsonMapList(_menu?['categories'])
            .where((c) => c['id'] == p['category_id'])
            .map((c) => jsonString(c, 'name_pt'))
            .firstOrNull ??
        'Sem categoria';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: PosColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (jsonBool(p, 'has_photo'))
            Padding(
              padding: const EdgeInsets.only(right: 12, top: 2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  '${widget.session.api.config.baseUrl}/api/v1/products/${p['id']}/photo?size=thumb&v=${Uri.encodeQueryComponent(jsonString(p, 'updated_at'))}',
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 64,
                    height: 64,
                    color: PosColors.border,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      size: 20,
                      color: PosColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        jsonString(p, 'name_pt'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatCents(jsonInt(p, 'price_cents')),
                      style: const TextStyle(
                        color: PosColors.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (jsonBool(p, 'enabled', true))
                      const PosStatusBadge(
                        label: 'Publicado',
                        tone: PosBadgeTone.success,
                      )
                    else
                      const PosStatusBadge(
                        label: 'Oculto',
                        tone: PosBadgeTone.neutral,
                      ),
                    if (!jsonBool(p, 'in_stock', true))
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: PosStatusBadge(
                          label: 'Esgotado',
                          tone: PosBadgeTone.warning,
                        ),
                      ),
                    if (jsonBool(p, 'daily_special'))
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: PosStatusBadge(
                          label: 'Especial do dia',
                          tone: PosBadgeTone.success,
                        ),
                      ),
                    if (jsonString(p, 'shared_key').isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: PosStatusBadge(
                          label: 'Partilhado',
                          tone: PosBadgeTone.neutral,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${jsonString(p, 'name_en')} · $categoryName · ${jsonString(p, 'station') == 'bar' ? 'Bar' : 'Cozinha'} · IVA ${jsonInt(p, 'vat_rate_bps') / 100}%${jsonInt(p, 'prep_minutes') > 0 ? ' · ${jsonInt(p, 'prep_minutes')} min' : ''}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: PosColors.textSecondary,
                  ),
                ),
                if (jsonString(p, 'available_from').isNotEmpty ||
                    jsonString(p, 'available_until').isNotEmpty ||
                    jsonString(p, 'available_start_time').isNotEmpty ||
                    jsonString(p, 'available_end_time').isNotEmpty ||
                    (p['available_days'] as List? ?? const []).isNotEmpty)
                  Text(
                    'Disponibilidade: ${jsonString(p, 'available_from').isEmpty ? '…' : jsonString(p, 'available_from')} → ${jsonString(p, 'available_until').isEmpty ? '…' : jsonString(p, 'available_until')}'
                    '${jsonString(p, 'available_start_time').isNotEmpty || jsonString(p, 'available_end_time').isNotEmpty ? ' · ${jsonString(p, 'available_start_time')}–${jsonString(p, 'available_end_time')}' : ''}'
                    '${(p['available_days'] as List? ?? const []).isNotEmpty ? ' · dias ${(p['available_days'] as List).join(',')}' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PosColors.textMuted,
                    ),
                  ),
                if (jsonStringList(p['allergens']).isNotEmpty ||
                    jsonStringList(p['dietary']).isNotEmpty)
                  Text(
                    'Alergénios: ${jsonStringList(p['allergens']).join(', ')} · Dietas: ${jsonStringList(p['dietary']).join(', ')}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PosColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 2,
            children: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editProduct(_menu!, p),
              ),
              IconButton(
                tooltip: 'Clonar para outro menu',
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => _cloneProduct(p),
              ),
              IconButton(
                tooltip: 'Partilhar entre localizações',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => _shareProduct(p),
              ),
              IconButton(
                tooltip: 'Stock',
                icon: Icon(
                  jsonBool(p, 'in_stock', true)
                      ? Icons.inventory_2_outlined
                      : Icons.inventory_2,
                ),
                onPressed: () async {
                  try {
                    await widget.session.api.putJson(
                      '/api/v1/products/${p['id']}/stock',
                      body: {'in_stock': !jsonBool(p, 'in_stock', true)},
                    );
                    await _load();
                  } on PosApiException catch (e) {
                    showSnack(context, e.message, error: true);
                  }
                },
              ),
              IconButton(
                tooltip: 'Ativar/desativar',
                icon: Icon(
                  jsonBool(p, 'enabled', true)
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () async {
                  try {
                    await widget.session.api.putJson(
                      '/api/v1/products/${p['id']}/enabled',
                      body: {'enabled': !jsonBool(p, 'enabled', true)},
                    );
                    await _load();
                  } on PosApiException catch (e) {
                    showSnack(context, e.message, error: true);
                  }
                },
              ),
              IconButton(
                tooltip: 'Arquivar produto',
                icon: const Icon(Icons.archive_outlined),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Arquivar produto',
                    message:
                        'Arquivar "${jsonString(p, 'name_pt')}"? O histórico é preservado.',
                    destructive: true,
                    confirmLabel: 'Arquivar',
                  );
                  if (!ok) return;
                  try {
                    await widget.session.api.deleteJson(
                      '/api/v1/products/${p['id']}',
                    );
                    await _load();
                  } on PosApiException catch (e) {
                    showSnack(context, e.message, error: true);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
