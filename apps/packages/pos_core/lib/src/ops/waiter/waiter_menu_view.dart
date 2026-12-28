import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

/// Fast, text-only menu workspace with pinned search, station filter,
/// horizontal category rail (with subcategory support), and live cart
/// quantity badges + inline quick steppers directly on product cards.
class WaiterMenuView extends StatefulWidget {
  const WaiterMenuView({
    super.key,
    required this.compact,
    required this.loadingMenu,
    required this.menuError,
    required this.activeMenu,
    required this.offline,
    required this.searchController,
    required this.search,
    required this.categoryId,
    required this.stationFilter,
    required this.basketQtyByProduct,
    required this.hasPlainBasketItemByProduct,
    required this.onRetryMenu,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onStationFilterChanged,
    required this.onTapProduct,
    required this.onDecrementPlainProduct,
    this.footer,
  });

  final bool compact;
  final bool loadingMenu;
  final String? menuError;
  final Map<String, dynamic>? activeMenu;
  final bool offline;
  final TextEditingController searchController;
  final String search;
  final String? categoryId;
  final String stationFilter; // '', 'kitchen', 'bar'
  final Map<String, int> basketQtyByProduct;
  final Set<String> hasPlainBasketItemByProduct;
  final VoidCallback onRetryMenu;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String> onStationFilterChanged;
  final ValueChanged<Map<String, dynamic>> onTapProduct;
  final ValueChanged<String> onDecrementPlainProduct;
  final Widget? footer;

  @override
  State<WaiterMenuView> createState() => _WaiterMenuViewState();
}

class _WaiterMenuViewState extends State<WaiterMenuView> {
  bool get compact => widget.compact;
  bool get loadingMenu => widget.loadingMenu;
  String? get menuError => widget.menuError;
  Map<String, dynamic>? get activeMenu => widget.activeMenu;
  bool get offline => widget.offline;
  TextEditingController get searchController => widget.searchController;
  String get search => widget.search;
  String? get categoryId => widget.categoryId;
  String get stationFilter => widget.stationFilter;
  Map<String, int> get basketQtyByProduct => widget.basketQtyByProduct;
  Set<String> get hasPlainBasketItemByProduct =>
      widget.hasPlainBasketItemByProduct;
  VoidCallback get onRetryMenu => widget.onRetryMenu;
  ValueChanged<String> get onSearchChanged => widget.onSearchChanged;
  ValueChanged<String?> get onCategoryChanged => widget.onCategoryChanged;
  ValueChanged<String> get onStationFilterChanged =>
      widget.onStationFilterChanged;
  ValueChanged<Map<String, dynamic>> get onTapProduct => widget.onTapProduct;
  ValueChanged<String> get onDecrementPlainProduct =>
      widget.onDecrementPlainProduct;
  Widget? get footer => widget.footer;

  Map<String, dynamic>? _menuRef;
  List<Map<String, dynamic>> _allProducts = const [];
  List<Map<String, dynamic>> _allCategories = const [];
  List<Map<String, dynamic>> _topCategories = const [];
  Map<String, Set<String>> _subIdsByParent = const {};
  Map<String, int> _categoryCounts = const {};
  bool _hasKitchen = false;
  bool _hasBar = false;

  Map<String, dynamic>? _filterMenuRef;
  String _filterCategory = '';
  String _filterStation = '';
  String _filterQuery = '';
  List<Map<String, dynamic>> _filteredProducts = const [];

  bool _matchesCategory(Map<String, dynamic> p, String catId) {
    if (catId.isEmpty) return true;
    final pcid = jsonString(p, 'category_id');
    if (pcid == catId) return true;
    final children = _subIdsByParent[catId];
    return children != null && children.contains(pcid);
  }

  void _ensureMenuDerived(Map<String, dynamic> menu) {
    if (identical(menu, _menuRef)) return;
    _menuRef = menu;
    _allProducts = jsonMapList(menu['products'])
        .where((p) => p['archived_at'] == null && jsonBool(p, 'enabled', true))
        .toList();
    _hasKitchen = _allProducts.any(
      (p) => jsonString(p, 'station', 'kitchen') != 'bar',
    );
    _hasBar = _allProducts.any((p) => jsonString(p, 'station') == 'bar');
    _allCategories = jsonMapList(menu['categories']);
    _topCategories = _allCategories
        .where((c) => jsonString(c, 'parent_id').isEmpty)
        .toList();
    final subIds = <String, Set<String>>{};
    for (final c in _allCategories) {
      final pid = jsonString(c, 'parent_id');
      if (pid.isNotEmpty) {
        subIds.putIfAbsent(pid, () => <String>{}).add(jsonString(c, 'id'));
      }
    }
    _subIdsByParent = subIds;
    final counts = <String, int>{};
    for (final c in _allCategories) {
      final id = jsonString(c, 'id');
      counts[id] = _allProducts.where((p) => _matchesCategory(p, id)).length;
    }
    _categoryCounts = counts;
    _filterMenuRef = null;
  }

  List<Map<String, dynamic>> _filteredFor(String selectedCat, String query) {
    if (identical(_menuRef, _filterMenuRef) &&
        selectedCat == _filterCategory &&
        stationFilter == _filterStation &&
        query == _filterQuery) {
      return _filteredProducts;
    }
    _filterMenuRef = _menuRef;
    _filterCategory = selectedCat;
    _filterStation = stationFilter;
    _filterQuery = query;
    _filteredProducts =
        _allProducts.where((p) {
          if (stationFilter.isNotEmpty &&
              jsonString(p, 'station', 'kitchen') != stationFilter) {
            return false;
          }
          if (!_matchesCategory(p, selectedCat)) return false;
          if (query.isNotEmpty) {
            final hay =
                '${jsonString(p, 'name_pt')} ${jsonString(p, 'name_en')}'
                    .toLowerCase();
            if (!hay.contains(query)) return false;
          }
          return true;
        }).toList()..sort(
          (a, b) =>
              jsonString(a, 'name_pt').compareTo(jsonString(b, 'name_pt')),
        );
    return _filteredProducts;
  }

  int _countForCategory(String catId) =>
      catId.isEmpty ? _allProducts.length : (_categoryCounts[catId] ?? 0);

  @override
  Widget build(BuildContext context) {
    if (loadingMenu) {
      return const Center(child: PosLoadingIndicator());
    }
    if (menuError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: PosErrorMessage(message: menuError!, onRetry: onRetryMenu),
      );
    }
    final menu = activeMenu;
    if (menu == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: PosEmptyState(
          icon: Icons.restaurant_menu_outlined,
          title: 'Sem menu',
          message:
              'O responsável precisa de criar um menu para este restaurante.',
        ),
      );
    }

    _ensureMenuDerived(menu);
    final allProducts = _allProducts;
    final showStationFilter = _hasKitchen && _hasBar;
    final allCategories = _allCategories;
    final topCategories = _topCategories;
    final selectedCat = categoryId ?? '';
    // Determine active parent for subcategory display.
    String activeParentId = '';
    if (selectedCat.isNotEmpty) {
      for (final c in allCategories) {
        if (jsonString(c, 'id') == selectedCat) {
          final pid = jsonString(c, 'parent_id');
          activeParentId = pid.isEmpty ? selectedCat : pid;
          break;
        }
      }
    }
    final subCategories = activeParentId.isEmpty
        ? const <Map<String, dynamic>>[]
        : allCategories
              .where((c) => jsonString(c, 'parent_id') == activeParentId)
              .toList();

    final q = search.trim().toLowerCase();
    final filtered = _filteredFor(selectedCat, q);

    int countForCategory(String catId) => _countForCategory(catId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pinned search + station + category rail so navigation stays instant.
        Container(
          color: PosColors.background,
          padding: EdgeInsets.fromLTRB(
            compact ? 12 : 18,
            compact ? 8 : 12,
            compact ? 12 : 18,
            8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          fontSize: 14,
                          color: PosColors.darkNavy,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                          ),
                          hintText: 'Pesquisar produto…',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          suffixIcon: search.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Limpar pesquisa',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    searchController.clear();
                                    onSearchChanged('');
                                  },
                                ),
                        ),
                        onChanged: onSearchChanged,
                      ),
                    ),
                  ),
                  if (offline) ...[
                    const SizedBox(width: 8),
                    const PosStatusBadge(
                      label: 'Cache',
                      tone: PosBadgeTone.warning,
                    ),
                  ],
                  if (showStationFilter && !compact) ...[
                    const SizedBox(width: 10),
                    _stationPills(),
                  ],
                ],
              ),
              if (showStationFilter && compact) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _stationPills(),
                ),
              ],
              if (topCategories.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _categoryPill(
                        label: 'Todos',
                        count: allProducts.length,
                        selected: selectedCat.isEmpty,
                        onTap: () => onCategoryChanged(null),
                      ),
                      for (final c in topCategories)
                        _categoryPill(
                          label: jsonString(c, 'name_pt'),
                          count: countForCategory(jsonString(c, 'id')),
                          selected:
                              selectedCat == jsonString(c, 'id') ||
                              activeParentId == jsonString(c, 'id'),
                          onTap: () => onCategoryChanged(jsonString(c, 'id')),
                        ),
                    ],
                  ),
                ),
              ],
              if (subCategories.isNotEmpty) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _subCategoryPill(
                        label: 'Tudo',
                        selected: selectedCat == activeParentId,
                        onTap: () => onCategoryChanged(activeParentId),
                      ),
                      for (final sc in subCategories)
                        _subCategoryPill(
                          label: jsonString(sc, 'name_pt'),
                          selected: selectedCat == jsonString(sc, 'id'),
                          onTap: () => onCategoryChanged(jsonString(sc, 'id')),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: filtered.isEmpty
              ? ListView(
                  padding: EdgeInsets.all(compact ? 16 : 24),
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 32,
                            color: PosColors.textMuted,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Sem produtos disponíveis.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: PosColors.textSecondary,
                            ),
                          ),
                          if (search.isNotEmpty ||
                              selectedCat.isNotEmpty ||
                              stationFilter.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                searchController.clear();
                                onSearchChanged('');
                                onCategoryChanged(null);
                                onStationFilterChanged('');
                              },
                              child: const Text('Limpar filtros'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (footer != null) ...[
                      const SizedBox(height: 16),
                      footer!,
                    ],
                  ],
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 12 : 18,
                    compact ? 10 : 14,
                    compact ? 12 : 18,
                    compact ? 18 : 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LayoutBuilder(
                        builder: (context, c) {
                          final spacing = compact ? 8.0 : 10.0;
                          final cols = compact
                              ? (c.maxWidth >= 560
                                    ? 4
                                    : (c.maxWidth >= 310 ? 3 : 2))
                              : (c.maxWidth >= 900
                                    ? 4
                                    : (c.maxWidth >= 600 ? 3 : 2));
                          final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final p in filtered)
                                SizedBox(width: w, child: _productCard(p)),
                            ],
                          );
                        },
                      ),
                      if (footer != null) ...[
                        const SizedBox(height: 14),
                        footer!,
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _stationPills() {
    const items = [
      ('', 'Todas', Icons.apps_rounded),
      ('kitchen', 'Cozinha', Icons.soup_kitchen_outlined),
      ('bar', 'Bar', Icons.local_bar_outlined),
    ];
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: PosColors.white,
        borderRadius: PosRadii.pillBorder,
        border: Border.all(color: PosColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final it in items)
            InkWell(
              borderRadius: PosRadii.pillBorder,
              onTap: () => onStationFilterChanged(it.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: stationFilter == it.$1
                      ? PosColors.darkNavy
                      : Colors.transparent,
                  borderRadius: PosRadii.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      it.$3,
                      size: 14,
                      color: stationFilter == it.$1
                          ? PosColors.white
                          : PosColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      it.$2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: stationFilter == it.$1
                            ? PosColors.white
                            : PosColors.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryPill({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: PosRadii.pillBorder,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? PosColors.blue : PosColors.white,
            borderRadius: PosRadii.pillBorder,
            border: Border.all(
              color: selected ? PosColors.blue : PosColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? PosColors.white : PosColors.darkNavy,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? PosColors.white.withValues(alpha: 0.8)
                      : PosColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subCategoryPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: PosRadii.smBorder,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected
                ? PosColors.blue.withValues(alpha: 0.12)
                : PosColors.white,
            borderRadius: PosRadii.smBorder,
            border: Border.all(
              color: selected ? PosColors.blue : PosColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? PosColors.blue : PosColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> p) {
    final id = jsonString(p, 'id');
    final outOfStock = !jsonBool(p, 'in_stock', true);
    final allergens = jsonStringList(p['allergens']);
    final hasMods = jsonStringList(p['modifier_group_ids']).isNotEmpty;
    final station = jsonString(p, 'station', 'kitchen');
    final qtyInBasket = basketQtyByProduct[id] ?? 0;
    final canInlineDec =
        qtyInBasket > 0 && !hasMods && hasPlainBasketItemByProduct.contains(id);

    return Material(
      color: outOfStock
          ? PosColors.background
          : (qtyInBasket > 0 ? const Color(0xFFF0F6FF) : PosColors.white),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: PosRadii.mdBorder,
        side: BorderSide(
          color: qtyInBasket > 0 ? PosColors.blue : PosColors.border,
          width: qtyInBasket > 0 ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: outOfStock ? null : () => onTapProduct(p),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: compact ? 86 : 98),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 8 : 11,
              compact ? 8 : 10,
              compact ? 8 : 11,
              compact ? 7 : 9,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            jsonString(p, 'name_pt'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 12.5 : 14,
                              fontWeight: FontWeight.w700,
                              height: 1.18,
                              color: outOfStock
                                  ? PosColors.textMuted
                                  : PosColors.darkNavy,
                            ),
                          ),
                          if (!compact && jsonString(p, 'name_en').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                jsonString(p, 'name_en'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: PosColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (qtyInBasket > 0)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: PosColors.blue,
                          borderRadius: PosRadii.pillBorder,
                        ),
                        constraints: const BoxConstraints(minWidth: 22),
                        child: Text(
                          '$qtyInBasket',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: PosColors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (allergens.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          'Alerg: ${allergens.join(', ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: PosColors.error,
                          ),
                        ),
                      ),
                    if (outOfStock)
                      const PosStatusBadge(
                        label: 'Sem stock',
                        tone: PosBadgeTone.warning,
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    formatCents(jsonInt(p, 'price_cents')),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: compact ? 12.5 : 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: PosColors.blue,
                                    ),
                                  ),
                                ),
                                if (!compact) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    station == 'bar'
                                        ? Icons.local_bar_outlined
                                        : Icons.soup_kitchen_outlined,
                                    size: 13,
                                    color: PosColors.textMuted,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (canInlineDec)
                            InkWell(
                              borderRadius: PosRadii.pillBorder,
                              onTap: () => onDecrementPlainProduct(id),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: PosColors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: PosColors.blue),
                                ),
                                child: const Icon(
                                  Icons.remove_rounded,
                                  size: 15,
                                  color: PosColors.blue,
                                ),
                              ),
                            )
                          else if (hasMods)
                            Icon(
                              Icons.tune_rounded,
                              size: 16,
                              color: qtyInBasket > 0
                                  ? PosColors.blue
                                  : PosColors.textMuted,
                            )
                          else
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: PosColors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: PosColors.white,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
