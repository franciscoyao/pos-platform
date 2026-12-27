import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../state/admin_session.dart';
import '../ui/ui_helpers.dart';

String _menuTabLabel(Map<String, dynamic> menu) {
  final name = jsonString(menu, 'name');
  final type = jsonString(menu, 'type') == 'takeaway' ? 'Takeaway' : 'Dine-In';
  return name.toLowerCase() == type.toLowerCase() ? name : '$name · $type';
}

String _categoryPathName(
  Map<String, dynamic> category,
  List<Map<String, dynamic>> categories,
) {
  final parentId = jsonString(category, 'parent_id');
  if (parentId.isEmpty) return jsonString(category, 'name_pt');
  final parent = categories
      .where((c) => jsonString(c, 'id') == parentId)
      .firstOrNull;
  return parent == null
      ? jsonString(category, 'name_pt')
      : '${jsonString(parent, 'name_pt')} › ${jsonString(category, 'name_pt')}';
}

List<Map<String, dynamic>> _flattenCategories(
  List<Map<String, dynamic>> categories,
) {
  final parents = categories
      .where((c) => jsonString(c, 'parent_id').isEmpty)
      .toList();
  final ordered = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final parent in parents) {
    ordered.add(parent);
    seen.add(jsonString(parent, 'id'));
    for (final child in categories.where(
      (c) => jsonString(c, 'parent_id') == jsonString(parent, 'id'),
    )) {
      ordered.add(child);
      seen.add(jsonString(child, 'id'));
    }
  }
  for (final category in categories) {
    if (seen.add(jsonString(category, 'id'))) ordered.add(category);
  }
  return ordered;
}

class MenusPage extends StatefulWidget {
  const MenusPage({super.key, required this.session});
  final AdminSession session;

  @override
  State<MenusPage> createState() => _MenusPageState();
}

class _MenusPageState extends State<MenusPage> with AutoRefreshMixin<MenusPage> {
  List<Map<String, dynamic>> _menus = [];
  List<Map<String, dynamic>> _groups = [];
  String? _menuId;
  bool _loading = true;
  String? _error;
  int _loadSeq = 0;

  String get _restaurantName {
    final restaurant = widget.session.selectedRestaurant;
    final name = restaurant == null ? '' : jsonString(restaurant, 'name');
    return name.isEmpty ? 'Restaurante selecionado' : name;
  }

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

  @override
  Future<void> autoRefresh() => _load(silent: true);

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
      final results = await Future.wait([
        widget.session.api.getJson('/api/v1/restaurants/$rest/menus'),
        widget.session.api.getJson('/api/v1/restaurants/$rest/modifier-groups'),
      ]);
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _menus = jsonMapList(results[0]);
        _groups = jsonMapList(results[1]);
        _error = null;
        if (_menuId == null || !_menus.any((m) => m['id'] == _menuId)) {
          _menuId = _menus.isEmpty ? null : jsonString(_menus.first, 'id');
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
          title: Text(
            existing == null
                ? 'Novo menu · $_restaurantName'
                : 'Renomear menu · $_restaurantName',
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                if (existing == null)
                  DropdownButtonFormField<String>(
                    initialValue: type,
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
    Map<String, dynamic>? existing, {
    String? presetParentId,
  }) async {
    final menu = _menus.where((m) => m['id'] == menuId).firstOrNull;
    final categories = jsonMapList(menu?['categories']);
    final existingId = jsonString(existing ?? {}, 'id');
    final hasChildren =
        existingId.isNotEmpty &&
        categories.any((c) => jsonString(c, 'parent_id') == existingId);
    final parentCandidates = categories
        .where(
          (c) =>
              jsonString(c, 'id') != existingId &&
              jsonString(c, 'parent_id').isEmpty,
        )
        .toList();
    var parentId = hasChildren
        ? ''
        : (jsonString(existing ?? {}, 'parent_id').isNotEmpty
              ? jsonString(existing ?? {}, 'parent_id')
              : (presetParentId ?? ''));
    if (parentId.isNotEmpty &&
        !parentCandidates.any((c) => jsonString(c, 'id') == parentId)) {
      parentId = '';
    }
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
          title: Text(
            existing == null
                ? 'Nova categoria · $_restaurantName'
                : 'Editar categoria · $_restaurantName',
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) PosErrorMessage(message: error!),
                labeledField(label: 'Nome (PT)', controller: namePt),
                labeledField(label: 'Nome (EN)', controller: nameEn),
                if (hasChildren)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Esta categoria já tem subcategorias, por isso não pode passar a ser subcategoria.',
                      style: TextStyle(
                        color: PosColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                else ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: parentId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Categoria principal',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Nenhuma (categoria principal)'),
                      ),
                      for (final parent in parentCandidates)
                        DropdownMenuItem(
                          value: jsonString(parent, 'id'),
                          child: Text(jsonString(parent, 'name_pt')),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => parentId = v ?? ''),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'As subcategorias aparecem agrupadas dentro da categoria principal no menu do cliente.',
                        style: TextStyle(
                          color: PosColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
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
                  'parent_id': parentId,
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
    String categoryId,
    int delta,
  ) async {
    final all = jsonMapList(menu['categories']);
    final parents = all
        .where((c) => jsonString(c, 'parent_id').isEmpty)
        .toList();
    final moved = all
        .where((c) => jsonString(c, 'id') == categoryId)
        .firstOrNull;
    if (moved == null) return;
    final parentId = jsonString(moved, 'parent_id');
    final parentOrder = parents.map((c) => jsonString(c, 'id')).toList();
    final childOrder = <String, List<String>>{
      for (final parent in parents)
        jsonString(parent, 'id'): all
            .where(
              (c) => jsonString(c, 'parent_id') == jsonString(parent, 'id'),
            )
            .map((c) => jsonString(c, 'id'))
            .toList(),
    };
    final siblings = parentId.isEmpty
        ? parentOrder
        : (childOrder[parentId] ?? <String>[]);
    final index = siblings.indexOf(categoryId);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= siblings.length) return;
    final moving = siblings.removeAt(index);
    siblings.insert(target, moving);
    if (parentId.isNotEmpty) childOrder[parentId] = siblings;
    final ordered = <String>[];
    for (final id in parentOrder) {
      ordered.add(id);
      ordered.addAll(childOrder[id] ?? const []);
    }
    for (final category in all) {
      final id = jsonString(category, 'id');
      if (!ordered.contains(id)) ordered.add(id);
    }
    try {
      await widget.session.api.putJson(
        '/api/v1/menus/${menu['id']}/categories/reorder',
        body: {'category_ids': ordered},
      );
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deleteMenu(Map<String, dynamic> menu) async {
    final ok = await confirmDialog(
      context,
      title: 'Remover menu',
      message:
          'Remover o menu "${jsonString(menu, 'name')}"? Todas as categorias e produtos deste menu serão removidos. O histórico de pedidos é preservado.',
      destructive: true,
      confirmLabel: 'Remover',
    );
    if (!ok) return;
    try {
      await widget.session.api.deleteJson('/api/v1/menus/${menu['id']}');
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deleteGroup(Map<String, dynamic> group) async {
    final ok = await confirmDialog(
      context,
      title: 'Remover grupo de opções',
      message:
          'Remover "${jsonString(group, 'name_pt')}"? Os produtos deixam de mostrar este grupo no site imediatamente.',
      destructive: true,
      confirmLabel: 'Remover',
    );
    if (!ok) return;
    try {
      await widget.session.api.deleteJson(
        '/api/v1/modifier-groups/${group['id']}',
      );
      await _load();
    } on PosApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  Future<void> _deleteCategory(Map<String, dynamic> category) async {
    final isChild = jsonString(category, 'parent_id').isNotEmpty;
    final ok = await confirmDialog(
      context,
      title: isChild ? 'Remover subcategoria' : 'Remover categoria',
      message: isChild
          ? 'Remover a subcategoria "${jsonString(category, 'name_pt')}"? Os produtos deste menu mantêm o histórico.'
          : 'Remover "${jsonString(category, 'name_pt')}" e as suas subcategorias? Os produtos deste menu mantêm o histórico.',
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
      if (mounted) showSnack(context, e.message, error: true);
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
    Uint8List? selectedPhotoBytes;
    String? selectedPhotoName;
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
    final groupSettings = <String, Map<String, dynamic>>{};
    for (final g in _groups) {
      final gid = jsonString(g, 'id');
      groupSettings[gid] = {
        'required': jsonBool(g, 'required'),
        'min_selections': jsonInt(g, 'min_selections', 0),
        'max_selections': jsonInt(g, 'max_selections', 1),
      };
    }
    for (final mg in jsonMapList(existing?['modifier_groups'])) {
      final gid = jsonString(mg, 'id');
      if (gid.isNotEmpty) {
        groupSettings[gid] = {
          'required': jsonBool(mg, 'required'),
          'min_selections': jsonInt(mg, 'min_selections', 0),
          'max_selections': jsonInt(mg, 'max_selections', 1),
        };
      }
    }
    final groupMinControllers = <String, TextEditingController>{
      for (final entry in groupSettings.entries)
        entry.key: TextEditingController(
          text: '${entry.value['min_selections'] ?? 0}',
        ),
    };
    final groupMaxControllers = <String, TextEditingController>{
      for (final entry in groupSettings.entries)
        entry.key: TextEditingController(
          text: '${entry.value['max_selections'] ?? 1}',
        ),
    };
    var photoChanged = false;
    String? error;
    Future<void> pickProductPhoto(StateSetter setLocal) async {
      try {
        final file = await openFile(
          acceptedTypeGroups: const [
            XTypeGroup(
              label: 'Imagens',
              extensions: ['jpg', 'jpeg', 'png', 'webp'],
              mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
            ),
          ],
          confirmButtonText: 'Escolher imagem',
        );
        if (file == null) return;
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) {
          setLocal(() => error = 'O ficheiro selecionado está vazio.');
          return;
        }
        if (bytes.length > 5 << 20) {
          setLocal(() => error = 'A imagem deve ter no máximo 5 MB.');
          return;
        }
        setLocal(() {
          selectedPhotoBytes = bytes;
          selectedPhotoName = file.name.trim().isEmpty
              ? 'Imagem selecionada'
              : file.name.trim();
          error = null;
        });
      } catch (e) {
        setLocal(() => error = errorText(e));
      }
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            existing == null
                ? 'Novo produto · $_restaurantName'
                : 'Editar produto · $_restaurantName',
          ),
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
                          initialValue: vat,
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
                          initialValue:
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
                            for (final c in _flattenCategories(categories))
                              DropdownMenuItem<String?>(
                                value: jsonString(c, 'id'),
                                child: Text(_categoryPathName(c, categories)),
                              ),
                          ],
                          onChanged: (v) => setLocal(() => categoryId = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: station == 'bar' ? 'bar' : 'kitchen',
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
                          const Text('Visível no site'),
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
                    'Opções do produto (acompanhamentos, bebidas, molhos)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 2, bottom: 4),
                    child: Text(
                      'Associe um ou mais grupos a este produto e defina, só para este produto, se o grupo é obrigatório e os limites de escolha. Produtos de takeaway e dine-in ficam independentes.',
                      style: TextStyle(
                        color: PosColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_groups.isEmpty)
                    const Text(
                      'Ainda sem grupos de opções. Crie-os abaixo na secção de grupos.',
                      style: TextStyle(
                        color: PosColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    )
                  else
                    for (final g in _groups) ...[
                      Builder(
                        builder: (_) {
                          final gid = jsonString(g, 'id');
                          final selected = groupIds.contains(gid);
                          final cfg = groupSettings[gid] ?? const {};
                          final required = cfg['required'] == true;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              border: Border.all(color: PosColors.border),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      key: ValueKey('product-group-$gid-${existing?['id']}'),
                                      value: selected,
                                      onChanged: (v) => setLocal(() {
                                        if (v == true) {
                                          groupIds.add(gid);
                                          groupSettings.putIfAbsent(
                                            gid,
                                            () => {
                                              'required': jsonBool(g, 'required'),
                                              'min_selections': jsonInt(g, 'min_selections', 0),
                                              'max_selections': jsonInt(g, 'max_selections', 1),
                                            },
                                          );
                                        } else {
                                          groupIds.remove(gid);
                                        }
                                      }),
                                    ),
                                    Expanded(
                                      child: Text(
                                        jsonString(g, 'name_pt'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (selected)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 36, top: 2),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          key: ValueKey('product-group-required-$gid-${existing?['id']}'),
                                          value: required,
                                          onChanged: (v) => setLocal(() {
                                            cfg['required'] = v ?? false;
                                            if ((v ?? false) &&
                                                (cfg['min_selections'] is! int ||
                                                    (cfg['min_selections'] as int) < 1)) {
                                              cfg['min_selections'] = 1;
                                              groupMinControllers[gid]?.text = '1';
                                            }
                                          }),
                                        ),
                                        const Text(
                                          'Obrigatório',
                                          style: TextStyle(fontSize: 12.5),
                                        ),
                                        const SizedBox(width: 10),
                                        SizedBox(
                                          width: 76,
                                          child: TextFormField(
                                            key: ValueKey('product-group-min-$gid-${existing?['id']}'),
                                            controller: groupMinControllers[gid],
                                            decoration: const InputDecoration(
                                              labelText: 'Mín.',
                                              isDense: true,
                                            ),
                                            keyboardType: TextInputType.number,
                                            onChanged: (v) => setLocal(
                                              () => cfg['min_selections'] =
                                                  int.tryParse(v.trim()) ?? 0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          width: 76,
                                          child: TextFormField(
                                            key: ValueKey('product-group-max-$gid-${existing?['id']}'),
                                            controller: groupMaxControllers[gid],
                                            decoration: const InputDecoration(
                                              labelText: 'Máx.',
                                              isDense: true,
                                            ),
                                            keyboardType: TextInputType.number,
                                            onChanged: (v) => setLocal(
                                              () => cfg['max_selections'] =
                                                  int.tryParse(v.trim()) ?? 1,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: selectedPhotoBytes != null
                            ? Image.memory(
                                selectedPhotoBytes!,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                              )
                            : existing != null && jsonBool(existing, 'has_photo')
                            ? Image.network(
                                '${widget.session.api.config.baseUrl}/api/v1/products/${existing['id']}/photo?size=thumb&v=${Uri.encodeQueryComponent(jsonString(existing, 'updated_at'))}',
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 96,
                                  height: 96,
                                  color: PosColors.border,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                              )
                            : Container(
                                width: 96,
                                height: 96,
                                color: PosColors.border.withValues(alpha: 0.4),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.image_outlined,
                                  color: PosColors.textSecondary,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedPhotoBytes != null
                                  ? (selectedPhotoName ??
                                        'Nova imagem selecionada')
                                  : existing != null &&
                                        jsonBool(existing, 'has_photo')
                                  ? 'Foto atual do produto'
                                  : 'Sem foto do produto',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Selecione um ficheiro JPEG, PNG ou WebP até 5 MB. A miniatura é gerada automaticamente.',
                              style: TextStyle(
                                color: PosColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  key: const Key('product-photo-picker'),
                                  onPressed: () => pickProductPhoto(setLocal),
                                  icon: const Icon(Icons.upload_file_outlined),
                                  label: Text(
                                    selectedPhotoBytes != null
                                        ? 'Escolher outra imagem'
                                        : 'Carregar imagem',
                                  ),
                                ),
                                if (selectedPhotoBytes != null)
                                  TextButton(
                                    onPressed: () => setLocal(() {
                                      selectedPhotoBytes = null;
                                      selectedPhotoName = null;
                                    }),
                                    child: const Text('Descartar seleção'),
                                  ),
                                if (selectedPhotoBytes == null &&
                                    existing != null &&
                                    jsonBool(existing, 'has_photo'))
                                  TextButton.icon(
                                    onPressed: () async {
                                      try {
                                        await widget.session.api.deleteJson(
                                          '/api/v1/products/${existing['id']}/photo',
                                        );
                                        photoChanged = true;
                                        if (ctx.mounted) {
                                          Navigator.pop(ctx, true);
                                        }
                                      } on PosApiException catch (e) {
                                        setLocal(() => error = e.message);
                                      }
                                    },
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Remover foto'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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
                  'category_id': categoryId ?? '',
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
                  final groupPayload = <Map<String, dynamic>>[];
                  for (final gid in groupIds) {
                    final cfg = groupSettings[gid] ?? const {};
                    final required = cfg['required'] == true;
                    final minSel = cfg['min_selections'] is int
                        ? cfg['min_selections'] as int
                        : 0;
                    final maxSel = cfg['max_selections'] is int
                        ? cfg['max_selections'] as int
                        : 1;
                    final groupName = _groups
                        .where((g) => jsonString(g, 'id') == gid)
                        .map((g) => jsonString(g, 'name_pt'))
                        .firstOrNull ?? 'opções';
                    if (minSel < 0 || maxSel < 1 || minSel > maxSel) {
                      setLocal(
                        () => error =
                            'Limites inválidos no grupo "$groupName": mínimo deve ser >= 0, máximo >= 1 e mínimo <= máximo.',
                      );
                      return;
                    }
                    if (required && minSel < 1) {
                      setLocal(
                        () => error =
                            'O grupo obrigatório "$groupName" precisa de mínimo de pelo menos 1.',
                      );
                      return;
                    }
                    groupPayload.add({
                      'group_id': gid,
                      'required': required,
                      'min_selections': minSel,
                      'max_selections': maxSel,
                    });
                  }
                  await widget.session.api.putJson(
                    '/api/v1/products/$productId/modifier-groups',
                    body: {'groups': groupPayload},
                  );
                  if (selectedPhotoBytes != null) {
                    await _uploadPhoto(
                      productId,
                      selectedPhotoBytes!,
                      selectedPhotoName ?? '',
                    );
                    photoChanged = true;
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
    if (saved == true && mounted) {
      await _load();
      if (photoChanged && mounted) {
        showSnack(
          context,
          'Foto atualizada. O site já mostra a nova foto.',
        );
      }
    }
  }

  Future<void> _uploadPhoto(
    String productId,
    Uint8List bytes,
    String fileName,
  ) async {
    final lower = fileName.toLowerCase();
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
          title: Text(
            'Horário do menu "${jsonString(menu, 'name')}" · $_restaurantName',
          ),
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
    if (saved == true && mounted) {
      showSnack(context, 'Horário do menu atualizado.');
      await _load();
    }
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
    if (saved == true && mounted) {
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
    if (saved == true && mounted) {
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
                  initialValue: targetId,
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
    if (saved == true && mounted) {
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
            existing == null
                ? 'Novo grupo de opções'
                : 'Editar grupo de opções',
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

  Widget _restaurantSelector(
    String selectedId,
    List<Map<String, dynamic>> restaurants,
  ) {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Restaurante', isDense: true),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('menus-restaurant-selector'),
          value: selectedId,
          isDense: true,
          isExpanded: true,
          items: [
            for (final r in restaurants)
              DropdownMenuItem(
                value: jsonString(r, 'id'),
                child: Text(
                  jsonString(r, 'name'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null && value != widget.session.selectedRestaurantId) {
              widget.session.selectRestaurant(value);
            }
          },
        ),
      ),
    );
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
    final activeRestaurants = widget.session.restaurants
        .where((r) => !jsonBool(r, 'archived'))
        .toList();
    final selectedId = activeRestaurants.any(
      (r) => jsonString(r, 'id') == rest,
    )
        ? rest
        : (activeRestaurants.isEmpty
              ? rest
              : jsonString(activeRestaurants.first, 'id'));
    final menu = _menu;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosPageHeader(
            title: 'Menus e produtos',
            subtitle: 'Menus Dine-In e Takeaway, categorias e subcategorias, produtos, grupos de opções e preços independentes.',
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
          PosCard(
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
                            'Os menus e produtos abaixo pertencem a este restaurante. As alterações são guardadas diretamente no backend e aparecem imediatamente no site. Não existem versões nem rascunhos.',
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
                final narrow = constraints.maxWidth < 640;
                final selector = SizedBox(
                  width: narrow ? constraints.maxWidth : 260,
                  child: _restaurantSelector(selectedId, activeRestaurants),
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
                    label: Text(_menuTabLabel(m)),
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
                  TextButton.icon(
                    key: ValueKey('delete-menu-${jsonString(menu, 'id')}'),
                    onPressed: () => _deleteMenu(menu),
                    style: TextButton.styleFrom(
                      foregroundColor: PosColors.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remover menu'),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            if (menu != null) ...[
              _menuBody(context, menu),
            ],
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Grupos de opções (acompanhamentos, bebidas, molhos)',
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
          const SizedBox(height: 4),
          const Text(
            'Crie grupos reutilizáveis (ex.: Acompanhamentos, Bebidas, Molhos) e associe-os a cada produto no diálogo do produto. O obrigatório e os limites podem ser definidos por produto; os valores do grupo servem de padrão inicial.',
            style: TextStyle(color: PosColors.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          if (_groups.isEmpty)
            const Text(
              'Ainda sem grupos de opções.',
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
                      IconButton(
                        tooltip: 'Remover grupo',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteGroup(g),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _categoryRow(
    BuildContext context,
    Map<String, dynamic> menu,
    List<Map<String, dynamic>> categories,
    Map<String, dynamic> category,
  ) {
    final categoryId = jsonString(category, 'id');
    final parentId = jsonString(category, 'parent_id');
    final isChild = parentId.isNotEmpty;
    final siblings = isChild
        ? categories
              .where((c) => jsonString(c, 'parent_id') == parentId)
              .toList()
        : categories.where((c) => jsonString(c, 'parent_id').isEmpty).toList();
    final siblingIndex = siblings.indexWhere(
      (c) => jsonString(c, 'id') == categoryId,
    );
    final parent = isChild
        ? categories.where((c) => jsonString(c, 'id') == parentId).firstOrNull
        : null;
    final menuId = jsonString(menu, 'id');
    return ListTile(
      contentPadding: EdgeInsets.only(left: isChild ? 28 : 0),
      dense: true,
      leading: Icon(
        isChild ? Icons.subdirectory_arrow_right : Icons.folder_outlined,
        size: 20,
        color: PosColors.textSecondary,
      ),
      title: Text(
        '${jsonString(category, 'name_pt')} · ${jsonString(category, 'name_en')}',
        style: TextStyle(
          fontWeight: isChild ? FontWeight.w500 : FontWeight.w600,
        ),
      ),
      subtitle: parent == null
          ? null
          : Text(
              'Subcategoria de ${jsonString(parent, 'name_pt')}',
              style: const TextStyle(fontSize: 12),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isChild)
            IconButton(
              tooltip: 'Adicionar subcategoria',
              icon: const Icon(Icons.create_new_folder_outlined, size: 18),
              onPressed: () =>
                  _saveCategory(menuId, null, presetParentId: categoryId),
            ),
          IconButton(
            tooltip: 'Subir',
            icon: const Icon(Icons.arrow_upward, size: 18),
            onPressed: siblingIndex <= 0
                ? null
                : () => _reorderCategories(menu, categoryId, -1),
          ),
          IconButton(
            tooltip: 'Descer',
            icon: const Icon(Icons.arrow_downward, size: 18),
            onPressed: siblingIndex < 0 || siblingIndex >= siblings.length - 1
                ? null
                : () => _reorderCategories(menu, categoryId, 1),
          ),
          TextButton.icon(
            key: ValueKey('edit-category-$categoryId'),
            onPressed: () => _saveCategory(menuId, category),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(isChild ? 'Editar subcategoria' : 'Editar categoria'),
          ),
          IconButton(
            tooltip: isChild ? 'Remover subcategoria' : 'Remover categoria',
            icon: const Icon(Icons.delete_outline, size: 18),
            onPressed: () => _deleteCategory(category),
          ),
        ],
      ),
    );
  }

  Widget _menuBody(BuildContext context, Map<String, dynamic> menu) {
    final categories = jsonMapList(menu['categories']);
    final orderedCategories = _flattenCategories(categories);
    final products = jsonMapList(menu['products'])
        .where((p) => p['archived_at'] == null)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.storefront_outlined,
              size: 18,
              color: PosColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'A editar o menu "${jsonString(menu, 'name')}" de $_restaurantName',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: PosColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
                  'Sem categorias. Crie uma categoria principal e, se precisar, subcategorias dentro dela.',
                  style: TextStyle(color: PosColors.textSecondary),
                )
              else
                for (final category in orderedCategories)
                  _categoryRow(context, menu, categories, category),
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
    final productCategories = jsonMapList(_menu?['categories']);
    final categoryName =
        productCategories
            .where((c) => jsonString(c, 'id') == p['category_id'])
            .map((c) => _categoryPathName(c, productCategories))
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
                        label: 'Visível',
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
              TextButton.icon(
                key: ValueKey('edit-product-${jsonString(p, 'id')}'),
                onPressed: () => _editProduct(_menu!, p),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar produto'),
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
                    if (context.mounted) showSnack(context, e.message, error: true);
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
                    if (context.mounted) showSnack(context, e.message, error: true);
                  }
                },
              ),
              IconButton(
                tooltip: 'Remover produto',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Remover produto',
                    message:
                        'Remover "${jsonString(p, 'name_pt')}"? O histórico de pedidos é preservado.',
                    destructive: true,
                    confirmLabel: 'Remover',
                  );
                  if (!ok) return;
                  try {
                    await widget.session.api.deleteJson(
                      '/api/v1/products/${p['id']}',
                    );
                    await _load();
                  } on PosApiException catch (e) {
                    if (context.mounted) showSnack(context, e.message, error: true);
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
