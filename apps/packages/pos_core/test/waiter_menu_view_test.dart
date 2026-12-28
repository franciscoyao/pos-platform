import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/src/ops/waiter/waiter_menu_view.dart';
import 'package:pos_core/pos_core.dart';

Map<String, dynamic> _product(
  String id,
  String namePt, {
  required String categoryId,
  String nameEn = '',
  String station = 'kitchen',
  int priceCents = 1000,
  bool enabled = true,
  bool inStock = true,
  String? archivedAt,
}) => {
  'id': id,
  'name_pt': namePt,
  'name_en': nameEn,
  'category_id': categoryId,
  'station': station,
  'price_cents': priceCents,
  'enabled': enabled,
  'in_stock': inStock,
  'archived_at': ?archivedAt,
  'modifier_group_ids': <String>[],
  'allergens': <String>[],
};

Map<String, dynamic> _menu(List<Map<String, dynamic>> products) => {
  'categories': [
    {'id': 'c-food', 'name_pt': 'Comida', 'parent_id': ''},
    {'id': 'c-sub', 'name_pt': 'Pratos', 'parent_id': 'c-food'},
    {'id': 'c-bar', 'name_pt': 'Bar', 'parent_id': ''},
  ],
  'products': products,
};

Map<String, dynamic> _baseMenu() => _menu([
  _product(
    'p1',
    'Zebra',
    nameEn: 'Zebra EN',
    categoryId: 'c-food',
    priceCents: 1000,
  ),
  _product('p2', 'Alpha', categoryId: 'c-sub', priceCents: 2000),
  _product('p3', 'Beer', categoryId: 'c-bar', station: 'bar', priceCents: 500),
  _product(
    'p4',
    'Arquivo',
    categoryId: 'c-food',
    archivedAt: '2026-01-01T00:00:00Z',
  ),
  _product('p5', 'Desativado', categoryId: 'c-food', enabled: false),
  _product('p6', 'Esgotado', categoryId: 'c-food', inStock: false),
]);

Widget _view({
  required TextEditingController searchController,
  required Map<String, dynamic>? menu,
  String search = '',
  String? categoryId,
  String stationFilter = '',
  Map<String, int> basketQty = const {},
  Set<String> plainBasket = const {},
  ValueChanged<Map<String, dynamic>>? onTapProduct,
  ValueChanged<String>? onDecrementPlainProduct,
  bool compact = false,
}) => MaterialApp(
  theme: PosTheme.light(),
  home: Scaffold(
    body: WaiterMenuView(
      compact: compact,
      loadingMenu: false,
      menuError: null,
      activeMenu: menu,
      offline: false,
      searchController: searchController,
      search: search,
      categoryId: categoryId,
      stationFilter: stationFilter,
      basketQtyByProduct: basketQty,
      hasPlainBasketItemByProduct: plainBasket,
      onRetryMenu: () {},
      onSearchChanged: (_) {},
      onCategoryChanged: (_) {},
      onStationFilterChanged: (_) {},
      onTapProduct: onTapProduct ?? (_) {},
      onDecrementPlainProduct: onDecrementPlainProduct ?? (_) {},
    ),
  ),
);

void main() {
  testWidgets('sorts visible products and computes category counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _view(searchController: controller, menu: _baseMenu()),
    );

    expect(find.text('Zebra'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beer'), findsOneWidget);
    expect(find.text('Esgotado'), findsOneWidget);
    expect(find.text('Arquivo'), findsNothing);
    expect(find.text('Desativado'), findsNothing);
    expect(find.text('Sem stock'), findsOneWidget);

    // Top-level pills: Todos 4, Comida 3 (including subcategory), Bar 1.
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Comida'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(
      find.text('Bar'),
      findsNWidgets(2),
    ); // Station filter + category pill.
    expect(find.text('1'), findsOneWidget);

    // Sorted by name_pt: Alpha, Beer, Esgotado, Zebra left-to-right.
    final dx = [
      'Alpha',
      'Beer',
      'Esgotado',
      'Zebra',
    ].map((name) => tester.getTopLeft(find.text(name)).dx).toList();
    expect(dx[0] < dx[1] && dx[1] < dx[2] && dx[2] < dx[3], isTrue);
  });

  testWidgets('filters by category hierarchy, station and search', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final menu = _baseMenu();

    await tester.pumpWidget(
      _view(searchController: controller, menu: menu, categoryId: 'c-food'),
    );
    expect(find.text('Zebra'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Esgotado'), findsOneWidget);
    expect(find.text('Beer'), findsNothing);
    // Parent selection reveals subcategory pills.
    expect(find.text('Tudo'), findsOneWidget);
    expect(find.text('Pratos'), findsOneWidget);

    await tester.pumpWidget(
      _view(searchController: controller, menu: menu, categoryId: 'c-sub'),
    );
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Zebra'), findsNothing);
    expect(find.text('Esgotado'), findsNothing);

    await tester.pumpWidget(
      _view(searchController: controller, menu: menu, stationFilter: 'bar'),
    );
    expect(find.text('Beer'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Zebra'), findsNothing);

    await tester.pumpWidget(
      _view(searchController: controller, menu: menu, search: 'zebra en'),
    );
    expect(find.text('Zebra'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Beer'), findsNothing);

    await tester.pumpWidget(
      _view(searchController: controller, menu: menu, search: 'sem resultado'),
    );
    expect(find.text('Sem produtos disponíveis.'), findsOneWidget);
  });

  testWidgets('basket updates refresh badges and callbacks stay wired', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final menu = _baseMenu();
    Map<String, dynamic>? tapped;
    String? decremented;
    await tester.pumpWidget(
      _view(
        searchController: controller,
        menu: menu,
        onTapProduct: (p) => tapped = p,
        onDecrementPlainProduct: (id) => decremented = id,
      ),
    );

    await tester.tap(find.text('Alpha'));
    await tester.pump();
    expect(tapped?['id'], 'p2');

    await tester.pumpWidget(_view(searchController: controller, menu: menu));
    await tester.pumpWidget(
      _view(
        searchController: controller,
        menu: menu,
        basketQty: const {'p1': 2},
        plainBasket: const {'p1'},
        onTapProduct: (p) => tapped = p,
        onDecrementPlainProduct: (id) => decremented = id,
      ),
    );
    expect(find.text('2'), findsOneWidget);
    final decrement = find.byIcon(Icons.remove_rounded);
    expect(decrement, findsOneWidget);
    await tester.tap(decrement);
    await tester.pump();
    expect(decremented, 'p1');

    // Still sorted/filterable after a quantity-only rebuild.
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beer'), findsOneWidget);
    expect(find.text('Esgotado'), findsOneWidget);
    expect(find.text('Zebra'), findsOneWidget);
  });

  testWidgets('new menu identity invalidates cached derivation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _view(searchController: controller, menu: _baseMenu()),
    );
    expect(find.text('Zebra'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    final updated = _menu([
      _product('p7', 'Novo', categoryId: 'c-bar', station: 'bar'),
    ]);
    await tester.pumpWidget(_view(searchController: controller, menu: updated));
    expect(find.text('Novo'), findsOneWidget);
    expect(find.text('Zebra'), findsNothing);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('1'), findsNWidgets(2)); // Todos + Bar counts.
  });
}
