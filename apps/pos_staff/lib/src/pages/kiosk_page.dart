import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart'
    show
        FilteringTextInputFormatter,
        LengthLimitingTextInputFormatter,
        TextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

import '../printing/kiosk_printer.dart';

enum _KioskStep { start, menu, cart, done }

enum _KioskPrintState { idle, printing, printed, failed, skipped }

abstract final class _K {
  static const red = Color(0xFFC1121F);
  static const redDark = Color(0xFF8F0E18);
  static const redBright = Color(0xFFD9480F);
  static const espresso = Color(0xFF1B1714);
  static const cream = Color(0xFFFFF7EA);
  static const creamSoft = Color(0xFFFFFBF4);
  static const warmTile = Color(0xFFFFF8EE);
  static const amber = Color(0xFFF2B35A);
  static const gold = Color(0xFFFFD166);
  static const goldSoft = Color(0xFFFFE08A);
  static const brown = Color(0xFF6B5B4B);
  static const brownLight = Color(0xFF9A8875);
  static const line = Color(0xFFE9DFD1);
  static const lineStrong = Color(0xFFE4D3BE);
  static const success = Color(0xFF3F6B3A);
  static const warning = Color(0xFFB45309);
  static const cardShadow = [
    BoxShadow(
      color: Color(0x303D2A16),
      blurRadius: 24,
      offset: Offset(0, 10),
      spreadRadius: -14,
    ),
  ];
}

class KioskPage extends StatefulWidget {
  const KioskPage({
    super.key,
    required this.session,
    required this.monitor,
    this.printerService,
  });
  final StaffSession session;
  final ApiConnectionMonitor monitor;
  final KioskPrinterService? printerService;

  @override
  State<KioskPage> createState() => _KioskPageState();
}

class _KioskPageState extends State<KioskPage> {
  static const _surface = _K.cream;
  static const _placeholder = Color(0xFFF3E7D6);

  Map<String, dynamic>? _menu;
  Map<String, dynamic>? _restaurant;
  List<Map<String, dynamic>> _slots = [];
  String? _selectedSlot;
  String _lang = 'pt';
  String _category = '__all__';
  bool _loading = true;
  String? _error;
  final Map<String, int> _cart = {};
  final Map<String, Map<String, dynamic>> _products = {};
  Timer? _refreshTimer;
  Timer? _idleTimer;
  Timer? _pinTimer;
  bool _pinDialogOpen = false;
  bool _pinTimedOut = false;
  static const _languagePrefKey = 'kiosk_language';

  _KioskStep _step = _KioskStep.start;
  Map<String, dynamic>? _lastOrder;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _nifCtrl = TextEditingController();
  String? _checkoutError;
  bool _submitting = false;
  String? _submissionId;

  KioskPrinterConfig? _printerConfig;
  KioskPrinterService? _printerServiceInstance;
  KioskTicketData? _lastTicketData;
  _KioskPrintState _printState = _KioskPrintState.idle;
  String _printMessage = '';

  PosApi get _api => widget.session.api;
  String? get _restaurantId => widget.session.selectedRestaurantId;
  KioskPrinterService get _printerService =>
      widget.printerService ??
      (_printerServiceInstance ??= KioskPrinterService());

  @override
  void initState() {
    super.initState();
    _load();
    _loadPrinterConfig();
    _loadLanguage();
    _refreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (mounted && _menu != null) _load(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _idleTimer?.cancel();
    _pinTimer?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _nifCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLanguage() async {
    final saved = await widget.session.database.getPrefPayload(_languagePrefKey);
    if (!mounted) return;
    if ((saved == 'pt' || saved == 'en') && saved != _lang) {
      setState(() => _lang = saved!);
    }
  }

  Future<void> _saveLanguage() async {
    await widget.session.database.setPrefPayload(_languagePrefKey, _lang);
  }

  Future<void> _loadPrinterConfig() async {
    final config = await loadKioskPrinterConfig(widget.session.database);
    if (!mounted) return;
    setState(() => _printerConfig = config);
  }

  Future<void> _load({bool silent = false}) async {
    final id = _restaurantId;
    if (id == null) return;
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final detail = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id'),
      );
      final menu = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id/menu?type=takeaway'),
      );
      final slotsRaw = jsonMap(
        await _api.getJson('/api/v1/public/restaurants/$id/pickup-slots'),
      );
      if (!mounted) return;
      final products = jsonMapList(menu['products']);
      setState(() {
        _restaurant = detail;
        _menu = menu;
        _products
          ..clear()
          ..addEntries(
            products.map((p) => MapEntry(jsonString(p, 'id'), p)),
          );
        _slots = jsonMapList(slotsRaw['slots'])
            .where((s) => jsonBool(s, 'available', true))
            .toList();
        if (_selectedSlot == null ||
            !_slots.any((s) => s['pickup_at'] == _selectedSlot)) {
          _selectedSlot = _slots.isEmpty ? null : _slots.first['pickup_at'] as String?;
        }
        _cart.removeWhere((pid, _) => !_products.containsKey(pid));
        _error = null;
        _loading = false;
      });
    } on PosApiException catch (e) {
      if (!mounted) return;
      if (silent) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  String _t(String pt, String en) => _lang == 'pt' ? pt : en;
  String _name(Map<String, dynamic> p) =>
      _lang == 'pt' ? jsonString(p, 'name_pt') : jsonString(p, 'name_en');
  String _desc(Map<String, dynamic> p) => _lang == 'pt'
      ? jsonString(p, 'description_pt')
      : jsonString(p, 'description_en');

  int get _cartCount => _cart.values.fold(0, (a, b) => a + b);
  int get _cartCents => _cart.entries.fold(
    0,
    (sum, e) => sum + (jsonInt(_products[e.key] ?? {}, 'price_cents') * e.value),
  );

  void _add(String productId) {
    final p = _products[productId];
    if (p == null || !jsonBool(p, 'available', true)) return;
    setState(() => _cart[productId] = (_cart[productId] ?? 0) + 1);
  }

  void _remove(String productId) {
    setState(() {
      final next = (_cart[productId] ?? 0) - 1;
      if (next <= 0) {
        _cart.remove(productId);
      } else {
        _cart[productId] = next;
      }
    });
  }

  String _logoUrl(Map<String, dynamic> rest) {
    if (!jsonBool(rest, 'has_logo_image')) return '';
    final raw = jsonString(rest, 'logo_image_url');
    if (raw.isEmpty) return '';
    return raw.startsWith('http') ? raw : '${_api.config.baseUrl}$raw';
  }

  String _photoUrl(Map<String, dynamic> p) {
    final id = jsonString(p, 'id');
    final updated = jsonString(p, 'photo_updated_at');
    final suffix = updated.isEmpty
        ? ''
        : '?v=${Uri.encodeQueryComponent(updated)}';
    return '${_api.config.baseUrl}/api/v1/products/$id/photo$suffix';
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _nifPattern = RegExp(r'^\d{9}$');

  String _restaurantName() {
    final rest = _restaurant ?? widget.session.selectedRestaurant ?? {};
    if (_lang == 'en') {
      final en = jsonString(rest, 'name_en');
      if (en.isNotEmpty) return en;
    }
    return jsonString(rest, 'name');
  }

  Future<void> _submitOrder() async {
    if (_cart.isEmpty || _selectedSlot == null || _submitting) return;
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final nif = _nifCtrl.text.trim();
    if (name.isEmpty || phone.length < 5) {
      setState(
        () => _checkoutError = _t(
          'Preencha o nome e um telemóvel válido.',
          'Enter your name and a valid phone number.',
        ),
      );
      return;
    }
    if (email.isNotEmpty && !_emailPattern.hasMatch(email)) {
      setState(
        () => _checkoutError = _t(
          'Introduza um email válido.',
          'Enter a valid email address.',
        ),
      );
      return;
    }
    if (nif.isNotEmpty && !_nifPattern.hasMatch(nif)) {
      setState(
        () => _checkoutError = _t(
          'O NIF deve ter 9 dígitos.',
          'NIF must have 9 digits.',
        ),
      );
      return;
    }
    setState(() {
      _submitting = true;
      _checkoutError = null;
      _submissionId ??= generateUuid();
    });
    try {
      final resp = jsonMap(
        await _api.postJson(
          '/api/v1/public/restaurants/$_restaurantId/takeaway-orders',
          body: {
            'submission_id': _submissionId,
            'customer_name': name,
            'customer_phone': phone,
            if (email.isNotEmpty) 'customer_email': email,
            if (nif.isNotEmpty) 'customer_nif': nif,
            'pickup_at': _selectedSlot,
            'notes': '',
            'items': [
              for (final e in _cart.entries)
                {
                  'product_id': e.key,
                  'quantity': e.value,
                  'course':
                      jsonString(
                        _products[e.key] ?? const <String, dynamic>{},
                        'station',
                      ) ==
                      'bar'
                      ? 'drink'
                      : 'main',
                  'notes': '',
                  'modifier_option_ids': <String>[],
                },
            ],
          },
        ),
      );
      if (!mounted) return;
      final ticket = KioskTicketData(
        restaurantName: _restaurantName(),
        reference: jsonString(resp, 'reference'),
        pickupAt: parseTime(resp['pickup_at'] ?? _selectedSlot) ?? DateTime.now(),
        totalCents: jsonInt(resp, 'total_cents', 0),
        customerName: name,
        customerPhone: phone,
        customerEmail: email,
        customerNif: nif,
        items: [
          for (final e in _cart.entries)
            KioskTicketItem(
              name: _name(_products[e.key] ?? const <String, dynamic>{}),
              quantity: e.value,
              unitPriceCents: jsonInt(
                _products[e.key] ?? const <String, dynamic>{},
                'price_cents',
              ),
            ),
        ],
        createdAt: DateTime.now(),
        language: _lang,
      );
      setState(() {
        _submitting = false;
        _cart.clear();
        _lastOrder = resp;
        _lastTicketData = ticket;
        _printState = _KioskPrintState.idle;
        _printMessage = '';
        _step = _KioskStep.done;
        _submissionId = null;
        _checkoutError = null;
        _nameCtrl.clear();
        _phoneCtrl.clear();
        _emailCtrl.clear();
        _nifCtrl.clear();
      });
      unawaited(_load(silent: true));
      _startIdleTimer();
      unawaited(_sendTicket(ticket, manual: false));
    } on PosApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _checkoutError = e.message;
      });
      _startIdleTimer();
    }
  }

  Future<void> _sendTicket(KioskTicketData data, {required bool manual}) async {
    final config = _printerConfig;
    if (config == null || !config.isConfigured) {
      if (!manual && mounted) {
        setState(() => _printState = _KioskPrintState.skipped);
      }
      return;
    }
    if (!manual && !config.autoPrint) {
      if (mounted) setState(() => _printState = _KioskPrintState.skipped);
      return;
    }
    if (mounted) {
      setState(() {
        _printState = _KioskPrintState.printing;
        _printMessage = '';
      });
    }
    try {
      final bytes = buildKioskCustomerTicket(
        data,
        paperWidthMm: config.paperWidthMm,
      );
      final sending = _printerService.send(config, bytes);
      // System permission prompts must not be cut off by the client timeout.
      if (devicePrinterWaitsForPermission(config)) {
        await sending;
      } else {
        await sending.timeout(devicePrinterTimeout);
      }
      if (!mounted) return;
      setState(() {
        _printState = _KioskPrintState.printed;
        _printMessage = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _printState = _KioskPrintState.failed;
        _printMessage = _printerErrorText(e);
      });
    }
  }

  Future<void> _reprintTicket() async {
    final data = _lastTicketData;
    if (data == null) return;
    if (_printerConfig == null || !_printerConfig!.isConfigured) {
      await _openPrinterSettings();
      return;
    }
    await _sendTicket(data, manual: true);
  }

  String _printerErrorText(Object error) {
    if (error is KioskPrinterException) {
      switch (error.code) {
        case 'UNSUPPORTED':
          return _t(
            'Ligação Bluetooth/USB não suportada nesta plataforma.',
            'Bluetooth/USB connection is not supported on this platform.',
          );
        case 'UNSUPPORTED_USB':
          return _t(
            'USB direto não é suportado no iOS. Use LAN ou Bluetooth BLE.',
            'Direct USB printing is not supported on iOS. Use LAN or Bluetooth BLE.',
          );
        case 'UNSUPPORTED_BLUETOOTH':
          return _t(
            'Impressão Bluetooth não disponível neste dispositivo.',
            'Bluetooth printing is not available on this device.',
          );
        case 'DISABLED':
          return _t(
            'Ligue o Bluetooth do dispositivo.',
            'Turn on Bluetooth on this device.',
          );
        case 'PERMISSION':
          return _t(
            'Permissão Bluetooth/USB negada.',
            'Bluetooth/USB permission denied.',
          );
        case 'NOT_FOUND':
          return _t(
            'Dispositivo USB não encontrado.',
            'USB device not found.',
          );
        case 'TIMEOUT':
          return _t(
            'Tempo esgotado ao contactar a impressora.',
            'Timed out contacting the printer.',
          );
        case 'LAN':
        case 'PRINT_FAILED':
          final detail = error.message.trim();
          return _t('Falha ao imprimir', 'Print failed') +
              (detail.isEmpty ? '.' : ': $detail');
      }
      final detail = error.message.trim();
      return detail.isEmpty
          ? _t('Falha ao imprimir.', 'Print failed.')
          : detail;
    }
    if (error is TimeoutException) {
      return _t(
        'Tempo esgotado ao contactar a impressora.',
        'Timed out contacting the printer.',
      );
    }
    return _t('Falha ao imprimir.', 'Print failed.');
  }

  // --- Admin PIN / printer settings ------------------------------------------

  Future<String?> _verifyAdminPin(String pin) async {
    final id = _restaurantId;
    if (id == null) return _t('Sem restaurante.', 'No restaurant.');
    try {
      await _api.postJson(
        '/api/v1/restaurants/$id/verify-admin-pin',
        body: {'pin': pin},
      );
      return null;
    } on PosApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        return _t(
          'PIN de administrador inválido.',
          'Invalid administrator PIN.',
        );
      }
      if (e.statusCode == 422) {
        return _t('Introduza um PIN válido.', 'Enter a valid PIN.');
      }
      if (e.isNetworkError || e.isTimeout) {
        return _t(
          'Sem ligação ao servidor. Tente novamente.',
          'No connection to the server. Try again.',
        );
      }
      return _t('Não foi possível validar o PIN.', 'Could not verify the PIN.');
    }
  }

  void _startPinTimer() {
    _pinTimer?.cancel();
    _pinTimer = Timer(const Duration(minutes: 1), () {
      if (!mounted || !_pinDialogOpen) return;
      _pinTimedOut = true;
      Navigator.of(context, rootNavigator: true).pop(false);
    });
  }

  Future<bool?> _askAdminPin({
    required String title,
    required String description,
  }) async {
    _pinTimedOut = false;
    _pinDialogOpen = true;
    _startPinTimer();
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AdminPinDialog(
        title: title,
        description: description,
        verify: _verifyAdminPin,
        t: _t,
        onActivity: _startPinTimer,
      ),
    );
    _pinDialogOpen = false;
    _pinTimer?.cancel();
    _pinTimer = null;
    return ok;
  }

  Future<void> _logoutWithPin() async {
    _idleTimer?.cancel();
    final ok = await _askAdminPin(
      title: _t('Sair do quiosque', 'Exit kiosk'),
      description: _t(
        'Introduza o PIN do proprietário ou gerente para sair.',
        'Enter the owner or manager PIN to sign out.',
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      await widget.session.logout();
    } else if (_pinTimedOut) {
      _goToStart();
    } else {
      _resumeIdleTimer();
    }
  }

  Future<void> _openPrinterSettings() async {
    _idleTimer?.cancel();
    final ok = await _askAdminPin(
      title: _t('Definições de impressão', 'Printer settings'),
      description: _t(
        'Introduza o PIN do proprietário ou gerente para alterar a impressora.',
        'Enter the owner or manager PIN to change the printer.',
      ),
    );
    if (!mounted) return;
    if (ok != true) {
      if (_pinTimedOut) {
        _goToStart();
      } else {
        _resumeIdleTimer();
      }
      return;
    }
    final updated = await showDialog<KioskPrinterConfig>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _KioskPrinterDialog(
        initial: _printerConfig,
        service: _printerService,
        language: _lang,
        restaurantName: _restaurantName(),
      ),
    );
    if (!mounted) return;
    _resumeIdleTimer();
    if (updated == null) return;
    await saveKioskPrinterConfig(widget.session.database, updated);
    if (!mounted) return;
    setState(() => _printerConfig = updated);
    showSnack(
      context,
      _t('Impressora guardada.', 'Printer saved.'),
    );
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    if (_step == _KioskStep.start) return;
    _idleTimer = Timer(const Duration(minutes: 1), () {
      if (!mounted || _step == _KioskStep.start || _submitting) return;
      _goToStart();
    });
  }

  void _noteActivity() {
    if (_step == _KioskStep.start || _submitting) return;
    _startIdleTimer();
  }

  void _resumeIdleTimer() {
    if (_step != _KioskStep.start) _startIdleTimer();
  }

  void _goToStart() {
    _idleTimer?.cancel();
    setState(() {
      _step = _KioskStep.start;
      _cart.clear();
      _category = '__all__';
      _lastOrder = null;
      _lastTicketData = null;
      _printState = _KioskPrintState.idle;
      _printMessage = '';
      _checkoutError = null;
      _submissionId = null;
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _emailCtrl.clear();
      _nifCtrl.clear();
    });
  }

  void _startOrder() {
    if (_submitting) return;
    setState(() {
      _step = _KioskStep.menu;
      _category = '__all__';
    });
    _startIdleTimer();
    unawaited(_saveLanguage());
  }

  void _selectLanguage(String code) {
    if (_lang == code) return;
    setState(() => _lang = code);
    unawaited(_saveLanguage());
  }

  void _backToMenu() {
    if (_submitting) return;
    setState(() {
      _step = _KioskStep.menu;
      _checkoutError = null;
    });
    _startIdleTimer();
  }

  void _newOrder() {
    setState(() {
      _lastOrder = null;
      _lastTicketData = null;
      _printState = _KioskPrintState.idle;
      _printMessage = '';
      _checkoutError = null;
      _step = _KioskStep.menu;
    });
    _startIdleTimer();
  }

  @override
  Widget build(BuildContext context) {
    final restId = _restaurantId;
    if (restId == null) {
      return const Center(child: Text('Sem restaurante'));
    }
    final rest = _restaurant ?? widget.session.selectedRestaurant ?? {};
    final name = _lang == 'pt'
        ? jsonString(rest, 'name')
        : (jsonString(rest, 'name_en').isEmpty
              ? jsonString(rest, 'name')
              : jsonString(rest, 'name_en'));
    final products = jsonMapList(_menu?['products']);
    final categories = jsonMapList(_menu?['categories']);
    final filtered = _category == '__all__'
        ? products
        : products
              .where((p) => jsonString(p, 'category_id') == _category)
              .toList();
    return Container(
      color: _surface,
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(1.05, -0.95),
                    radius: 1.0,
                    colors: [Color(0x2EF59E0B), Color(0x00F59E0B)],
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-1.05, 0.95),
                    radius: 0.95,
                    colors: [Color(0x24EA580C), Color(0x00EA580C)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _noteActivity(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 960;
                  if (_step == _KioskStep.start) {
                    return _startView(rest, name, wide);
                  }
                  final Widget body;
                  if (_step == _KioskStep.done && _lastOrder != null) {
                    body = _doneView();
                  } else if (!wide && _step == _KioskStep.cart) {
                    body = _cartPanel(compact: true);
                  } else if (wide) {
                    body = _wideBody(categories, filtered);
                  } else {
                    body = _narrowMenu(categories, filtered);
                  }
                  return Column(
                    children: [
                      _header(rest, name, compact: !wide),
                      Expanded(child: body),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Start / language -----------------------------------------------------

  Widget _startView(
    Map<String, dynamic> rest,
    String name,
    bool wide,
  ) {
    final logo = _logoUrl(rest);
    final status = jsonString(rest, 'takeaway_open_status');
    final closed = status == 'closed';
    final markSize = wide ? 132.0 : 104.0;
    final Widget markFallback = Container(
      decoration: BoxDecoration(
        color: _K.red,
        borderRadius: BorderRadius.circular(wide ? 24 : 20),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        color: Colors.white,
        size: wide ? 64 : 50,
      ),
    );
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 8, 0),
              child: Row(
                children: [
                  _startBrandMark(logo, 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name.isEmpty ? _t('Quiosque', 'Kiosk') : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _K.espresso,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _startIconButton(
                    tooltip: _t('Impressora', 'Printer'),
                    icon:
                        _printerConfig != null &&
                            _printerConfig!.isConfigured &&
                            _printerConfig!.autoPrint
                        ? Icons.print_rounded
                        : Icons.print_outlined,
                    onTap: _openPrinterSettings,
                  ),
                  _startIconButton(
                    tooltip: _t('Sair', 'Sign out'),
                    icon: Icons.logout_rounded,
                    onTap: _logoutWithPin,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 64, 22, 22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: markSize,
                        height: markSize,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(wide ? 32 : 28),
                          border: Border.all(color: _K.line),
                          boxShadow: _K.cardShadow,
                        ),
                        child: logo.isEmpty
                            ? markFallback
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  wide ? 24 : 20,
                                ),
                                child: Image.network(
                                  logo,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => markFallback,
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _t('QUIOSQUE DE ENCOMENDAS', 'ORDER KIOSK'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _K.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _t('Bem-vindo!', 'Welcome!'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _K.espresso,
                            fontSize: wide ? 46 : 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.2,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t(
                          'Escolha o idioma e faça o seu pedido.',
                          'Choose your language and place your order.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _K.brown,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      if (closed) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _K.lineStrong),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: _K.redDark,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _t(
                                    'Takeaway fechado neste momento',
                                    'Takeaway closed right now',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _K.redDark,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: wide ? 28 : 22),
                      Row(
                        children: [
                          Expanded(
                            child: _languageCard(
                              code: 'pt',
                              title: 'Português',
                              selected: _lang == 'pt',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _languageCard(
                              code: 'en',
                              title: 'English',
                              selected: _lang == 'en',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: wide ? 28 : 22),
                      _startCta(),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            size: 15,
                            color: _K.brownLight,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _t(
                                'Pagamento no balcão · Sem pagamento online',
                                'Pay at the counter · No online payment',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _K.brown,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
      ],
    );
  }

  Widget _startBrandMark(String url, double size) {
    Widget fallback() => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _K.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
    if (url.isEmpty) return fallback();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _K.line),
        boxShadow: _K.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback(),
        ),
      ),
    );
  }

  Widget _startIconButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: _K.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: _K.espresso, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageCard({
    required String code,
    required String title,
    required bool selected,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 118,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF1EE) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected ? _K.red : _K.line,
          width: selected ? 2.5 : 1.5,
        ),
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: Color(0x33C1121F),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                  spreadRadius: -10,
                ),
              ]
            : _K.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _selectLanguage(code),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? _K.red : _K.warmTile,
                        border: selected
                            ? null
                            : Border.all(color: _K.lineStrong, width: 1.5),
                      ),
                      child: Text(
                        code.toUpperCase(),
                        style: TextStyle(
                          color: selected ? Colors.white : _K.espresso,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          maxLines: 1,
                          style: const TextStyle(
                            color: _K.espresso,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: _K.red,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _startCta() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          colors: [Color(0xFF9F0D15), _K.red, _K.redBright],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66C1121F),
            blurRadius: 26,
            offset: Offset(0, 12),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _submitting ? null : _startOrder,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.restaurant_menu_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _t('Começar pedido', 'Start order'),
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Header ---------------------------------------------------------------

  Widget _header(
    Map<String, dynamic> rest,
    String name, {
    required bool compact,
  }) {
    final status = jsonString(rest, 'takeaway_open_status');
    final open = status == 'open';
    final closed = status == 'closed';
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: open
                  ? _K.success
                  : closed
                  ? _K.redDark
                  : _K.brownLight,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status == 'open'
                ? _t('Takeaway aberto', 'Takeaway open')
                : status == 'closed'
                ? _t('Takeaway fechado', 'Takeaway closed')
                : _t('Horário por confirmar', 'Hours to be confirmed'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: open
                  ? _K.success
                  : closed
                  ? _K.redDark
                  : _K.brown,
            ),
          ),
        ],
      ),
    );
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name.isEmpty ? _t('Quiosque', 'Kiosk') : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            fontSize: compact ? 19 : 26,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _t(
            'Encomenda para levar · pagamento no balcão',
            'Takeaway ordering · pay at the counter',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: _K.goldSoft,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ],
    );
    final printer = IconButton(
      tooltip: _t('Impressora', 'Printer'),
      icon: Icon(
        _printerConfig != null &&
                _printerConfig!.isConfigured &&
                _printerConfig!.autoPrint
            ? Icons.print_rounded
            : Icons.print_outlined,
        color: Colors.white,
      ),
      onPressed: _openPrinterSettings,
    );
    final logout = IconButton(
      tooltip: _t('Sair', 'Sign out'),
      icon: const Icon(Icons.logout_rounded, color: Colors.white),
      onPressed: _logoutWithPin,
    );
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF9F0D15), _K.red, _K.redBright],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(bottom: BorderSide(color: Color(0x66FFD166), width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(compact ? 14 : 22, 10, compact ? 6 : 14, 10),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _brandMark(_logoUrl(rest), compact ? 38 : 46),
                    const SizedBox(width: 10),
                    Expanded(child: heading),
                    printer,
                    logout,
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      badge,
                      _langToggle(),
                      PosConnectionIndicator(
                        status: widget.monitor.status,
                        compact: true,
                        onDark: true,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Row(
              children: [
                _brandMark(_logoUrl(rest), 46),
                const SizedBox(width: 12),
                Expanded(child: heading),
                const SizedBox(width: 12),
                badge,
                const SizedBox(width: 12),
                _langToggle(),
                const SizedBox(width: 8),
                PosConnectionIndicator(
                  status: widget.monitor.status,
                  compact: true,
                  onDark: true,
                ),
                printer,
                logout,
              ],
            ),
    );
  }

  Widget _brandMark(String url, double size) {
    Widget fallback() => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
    if (url.isEmpty) return fallback();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D000000),
            blurRadius: 12,
            offset: Offset(0, 5),
            spreadRadius: -6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback(),
        ),
      ),
    );
  }

  Widget _langToggle() {
    return Container(
      height: 34,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in const ['pt', 'en'])
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => _selectLanguage(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _lang == code ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  code.toUpperCase(),
                  style: TextStyle(
                    color: _lang == code ? _K.red : Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Menu -----------------------------------------------------------------

  Widget _wideBody(
    List<Map<String, dynamic>> categories,
    List<Map<String, dynamic>> filtered,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categories.isNotEmpty) _categoryRail(categories),
        Expanded(child: _menuArea(filtered)),
        Container(
          width: 380,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(left: BorderSide(color: _K.line)),
            boxShadow: [
              BoxShadow(
                color: Color(0x143D2A16),
                blurRadius: 24,
                offset: Offset(-6, 0),
                spreadRadius: -16,
              ),
            ],
          ),
          child: _cartPanel(compact: false),
        ),
      ],
    );
  }

  Widget _narrowMenu(
    List<Map<String, dynamic>> categories,
    List<Map<String, dynamic>> filtered,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categories.isNotEmpty) _categoryBar(categories),
        Expanded(child: _menuArea(filtered)),
        _bottomBar(),
      ],
    );
  }

  Widget _menuArea(List<Map<String, dynamic>> filtered) {
    if (_loading && _menu == null) {
      return const Center(
        child: PosLoadingIndicator(label: 'A carregar menu…'),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1000
            ? 4
            : w >= 640
            ? 3
            : w >= 400
            ? 2
            : 1;
        const spacing = 14.0;
        const hPad = 16.0;
        final cardW = (w - hPad * 2 - spacing * (cols - 1)) / cols;
        final imageH = (cardW * 0.75).clamp(110.0, 215.0);
        const infoH = 112.0;
        return CustomScrollView(
          slivers: [
            if (_error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: PosErrorMessage(message: _error!, onRetry: _load),
                ),
              ),
            SliverToBoxAdapter(child: _promoBanner()),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _emptyMenu(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(hPad, 14, hPad, 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _productCard(filtered[i]),
                    childCount: filtered.length,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    mainAxisExtent: imageH + infoH,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _promoBanner() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 520;
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFFC1121F), Color(0xFFB31218), Color(0xFFD9480F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x59C1121F),
                blurRadius: 28,
                offset: Offset(0, 14),
                spreadRadius: -18,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: narrow ? -14 : 10,
                bottom: -22,
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: narrow ? 108 : 128,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  narrow ? 14 : 18,
                  18,
                  narrow ? 14 : 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: _K.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _t(
                              'GRELHADOS NO CARVÃO',
                              'CHARCOAL GRILLED',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _K.goldSoft,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _t(
                        'Peça já e levante no balcão',
                        'Order now, collect at the counter',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: narrow ? 20 : 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: narrow ? -0.5 : -0.9,
                        height: 1.06,
                      ),
                    ),
                    if (!narrow) ...[
                      const SizedBox(height: 4),
                      Text(
                        _t(
                          'Escolha os seus pratos favoritos e nós preparamos.',
                          'Pick your favourites and we will prepare them.',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyMenu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: _placeholder,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restaurant_menu_rounded,
                size: 36,
                color: _K.brownLight,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _t('Sem produtos disponíveis.', 'No products available.'),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: _K.espresso,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryBar(List<Map<String, dynamic>> categories) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _categoryChip(
              label: _t('Todos', 'All'),
              icon: Icons.grid_view_rounded,
              selected: _category == '__all__',
              onTap: () => setState(() => _category = '__all__'),
            ),
          ),
          for (final c in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _categoryChip(
                label: _lang == 'pt'
                    ? jsonString(c, 'name_pt')
                    : jsonString(c, 'name_en'),
                selected: _category == jsonString(c, 'id'),
                onTap: () =>
                    setState(() => _category = jsonString(c, 'id')),
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Material(
      color: selected ? _K.red : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? _K.red : const Color(0xFFE2D5C4)),
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: selected ? Colors.white : _K.brown),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : _K.brown,
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryRail(List<Map<String, dynamic>> categories) {
    return Container(
      width: 216,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: _K.line)),
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _railItem(
            label: _t('Todos', 'All'),
            icon: Icons.grid_view_rounded,
            selected: _category == '__all__',
            onTap: () => setState(() => _category = '__all__'),
          ),
          for (final c in categories)
            _railItem(
              label: _lang == 'pt'
                  ? jsonString(c, 'name_pt')
                  : jsonString(c, 'name_en'),
              icon: Icons.local_dining_rounded,
              selected: _category == jsonString(c, 'id'),
              onTap: () => setState(() => _category = jsonString(c, 'id')),
            ),
        ],
      ),
    );
  }

  Widget _railItem({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? _K.red : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? Colors.white : _K.brownLight,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : _K.espresso,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> p) {
    final id = jsonString(p, 'id');
    final available = jsonBool(p, 'available', true);
    final daily = jsonBool(p, 'daily_special');
    final qty = _cart[id] ?? 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _K.line),
        boxShadow: _K.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: available ? () => _add(id) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: const Color(0xFFF3E7D6)),
                    if (jsonBool(p, 'has_photo'))
                      Image.network(
                        _photoUrl(p),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _photoPlaceholder(p),
                      )
                    else
                      _photoPlaceholder(p),
                    if (daily)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _K.amber,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _t('Especial do dia', 'Daily special')
                                .toUpperCase(),
                            style: const TextStyle(
                              color: _K.espresso,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    if (!available)
                      Positioned.fill(
                        child: Container(
                          color: _K.espresso.withValues(alpha: 0.55),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _K.espresso.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _t('Indisponível', 'Unavailable').toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFFBF7F0),
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _name(p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        fontSize: 15.5,
                        height: 1.15,
                        color: _K.espresso,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _desc(p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.3,
                        color: _K.brown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 38,
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatCents(jsonInt(p, 'price_cents')),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                    fontSize: 18,
                                    color: _K.espresso,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (qty > 0)
                            _stepper(id, qty, available)
                          else
                            _CircleAction(
                              icon: Icons.add_rounded,
                              filled: true,
                              size: 38,
                              onTap: available ? () => _add(id) : null,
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
      ),
    );
  }

  Widget _photoPlaceholder(Map<String, dynamic> p) {
    final name = _name(p).trim();
    final initial = name.isEmpty
        ? ''
        : String.fromCharCode(name.runes.first).toUpperCase();
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.4, -0.6),
          radius: 0.95,
          colors: [Color(0xFFF8E9D2), Color(0xFFEBD7BC)],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          color: _K.warning.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _stepper(String id, int qty, bool available) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CircleAction(
          icon: Icons.remove_rounded,
          onTap: () => _remove(id),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: _K.espresso,
            ),
          ),
        ),
        _CircleAction(
          icon: Icons.add_rounded,
          filled: true,
          onTap: available ? () => _add(id) : null,
        ),
      ],
    );
  }

  // --- Bottom bar (compact menu) --------------------------------------------

  Widget _bottomBar() {
    final count = _cartCount;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _K.line)),
        boxShadow: [
          BoxShadow(color: Color(0x263D2A16), blurRadius: 20, offset: Offset(0, -6), spreadRadius: -8),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Total', 'Total').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: _K.brownLight,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCents(_cartCents),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                      color: _K.espresso,
                    ),
                  ),
                ),
                Text(
                  count == 0
                      ? _t('Carrinho vazio', 'Cart empty')
                      : (count == 1
                            ? _t('1 artigo', '1 item')
                            : _t('$count artigos', '$count items')),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _K.brown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            style: _ctaStyle(),
            onPressed: count == 0
                ? null
                : () => setState(() => _step = _KioskStep.cart),
            icon: const Icon(Icons.shopping_bag_rounded, size: 20),
            label: Text(_t('Ver pedido', 'View order')),
          ),
        ],
      ),
    );
  }

  // --- Cart / checkout panel ------------------------------------------------

  Widget _cartPanel({required bool compact}) {
    final count = _cartCount;
    final canSubmit = _cart.isNotEmpty && _selectedSlot != null && !_submitting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(compact ? 6 : 16, 10, 16, 10),
          child: Row(
            children: [
              if (compact)
                IconButton(
                  tooltip: _t('Voltar ao menu', 'Back to menu'),
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _submitting ? null : _backToMenu,
                )
              else
                const Padding(
                  padding: EdgeInsets.only(left: 2, right: 8),
                  child: Icon(
                    Icons.shopping_bag_rounded,
                    color: _K.red,
                    size: 22,
                  ),
                ),
              Expanded(
                child: Text(
                  _t('O seu pedido', 'Your order'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                    color: _K.espresso,
                  ),
                ),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _K.gold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Color(0xFF2B120D),
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: _K.line),
        Expanded(child: _cartList()),
        if (_checkoutError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: PosErrorMessage(message: _checkoutError!),
          ),
        _cartFooter(canSubmit),
      ],
    );
  }

  Widget _cartList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_cart.isEmpty)
          _emptyCart()
        else ...[
          for (final e in _cart.entries) _cartItemTile(e.key, e.value),
          const SizedBox(height: 8),
          _sectionTitle(_t('Hora de recolha', 'Pickup time')),
          const SizedBox(height: 8),
          _slotPicker(),
          const SizedBox(height: 18),
          _sectionTitle(_t('Os seus dados', 'Your details')),
          const SizedBox(height: 8),
          _kioskField(
            controller: _nameCtrl,
            label: _t('Nome', 'Name'),
            icon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 10),
          _kioskField(
            controller: _phoneCtrl,
            label: _t('Telemóvel', 'Phone'),
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 10),
          _kioskField(
            controller: _emailCtrl,
            label: _t('Email (opcional)', 'Email (optional)'),
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          _kioskField(
            controller: _nifCtrl,
            label: _t('NIF (opcional)', 'NIF (optional)'),
            icon: Icons.badge_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _t(
              'Total a pagar no restaurante: ${formatCents(_cartCents)}. Sem pagamento online.',
              'Total to pay at the restaurant: ${formatCents(_cartCents)}. No online payment.',
            ),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _K.brown,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _emptyCart() {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: _placeholder,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 36,
              color: _K.brownLight,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _t('O seu pedido está vazio', 'Your order is empty'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: _K.espresso,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _t(
              'Toque nos produtos para adicionar.',
              'Tap products to add them.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: _K.brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartThumb(Map<String, dynamic> p) {
    final size = 52.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _K.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: jsonBool(p, 'has_photo')
          ? Image.network(
              _photoUrl(p),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _photoPlaceholder(p),
            )
          : _photoPlaceholder(p),
    );
  }

  Widget _cartItemTile(String id, int qty) {
    final p = _products[id] ?? const <String, dynamic>{};
    final unit = jsonInt(p, 'price_cents');
    final available = jsonBool(p, 'available', true);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _K.warmTile,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _K.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _cartThumb(p),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name(p),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        height: 1.2,
                        color: _K.espresso,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatCents(unit)} / ${_t('un.', 'ea.')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _K.brown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatCents(unit * qty),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: _K.espresso,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Spacer(),
              _CircleAction(
                icon: Icons.remove_rounded,
                size: 32,
                onTap: () => _remove(id),
              ),
              SizedBox(
                width: 26,
                child: Text(
                  '$qty',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: _K.espresso,
                  ),
                ),
              ),
              _CircleAction(
                icon: Icons.add_rounded,
                size: 32,
                filled: true,
                onTap: available ? () => _add(id) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.1,
        color: _K.red,
      ),
    );
  }

  Widget _slotPicker() {
    final selected = _slots.any((s) => s['pickup_at'] == _selectedSlot)
        ? _selectedSlot
        : null;
    return InputDecorator(
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _K.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _K.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          dropdownColor: Colors.white,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: _K.espresso,
          ),
          hint: Text(
            _slots.isEmpty
                ? _t('Sem horários disponíveis', 'No times available')
                : _t('Escolha a hora', 'Choose a time'),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: _K.brownLight,
            ),
          ),
          items: [
            for (final s in _slots)
              DropdownMenuItem(
                value: s['pickup_at'] as String,
                child: Text(
                  jsonString(s, 'label'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _K.espresso,
                  ),
                ),
              ),
          ],
          onChanged: _slots.isEmpty
              ? null
              : (v) => setState(() => _selectedSlot = v),
        ),
      ),
    );
  }

  Widget _kioskField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      onChanged: (_) => _noteActivity(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: _K.brown,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: icon == null
            ? null
            : Icon(icon, color: _K.brownLight),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _K.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _K.red, width: 2),
        ),
      ),
    );
  }

  Widget _cartFooter(bool canSubmit) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _K.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Total', 'Total').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: _K.brownLight,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCents(_cartCents),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.7,
                      color: _K.espresso,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            style: _ctaStyle(),
            onPressed: canSubmit ? _submitOrder : null,
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 20),
            label: Text(
              _submitting
                  ? _t('A enviar…', 'Sending…')
                  : _t('Enviar pedido', 'Submit order'),
            ),
          ),
        ],
      ),
    );
  }

  // --- Confirmation ---------------------------------------------------------

  Widget _doneView() {
    final order = _lastOrder ?? const <String, dynamic>{};
    final ref = jsonString(order, 'reference');
    final pickupAt = order['pickup_at'];
    final totalCents = jsonInt(order, 'total_cents', 0);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: _K.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _K.success.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: _K.success,
                  size: 56,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _t('Pedido recebido!', 'Order received!'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  color: _K.espresso,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t(
                  'Dirija-se ao balcão quando o seu número aparecer no ecrã.',
                  'Go to the counter when your number appears on screen.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: _K.brown,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: _K.line),
                  boxShadow: _K.cardShadow,
                ),
                child: Column(
                  children: [
                    Text(
                      _t('Número do pedido', 'Order number').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: _K.warning,
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        ref,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: _K.red,
                        ),
                      ),
                    ),
                    if (pickupAt != null || totalCents > 0) ...[
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: _K.line),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          if (pickupAt != null)
                            _summaryChip(
                              icon: Icons.schedule_rounded,
                              label:
                                  '${_t('Recolha', 'Pickup')} ${formatClock(pickupAt)}',
                            ),
                          if (totalCents > 0)
                            _summaryChip(
                              icon: Icons.payments_outlined,
                              label: formatCents(totalCents),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              _printStatusBlock(),
              const SizedBox(height: 12),
              Text(
                _t(
                  'Pague no restaurante ao levantar o pedido. Sem pagamento online.',
                  'Pay at the restaurant when collecting. No online payment.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _K.brown,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: _ctaStyle(),
                onPressed: _newOrder,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(_t('Novo pedido', 'New order')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _printStatusBlock() {
    switch (_printState) {
      case _KioskPrintState.printing:
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Text(
                _t('A imprimir o talão…', 'Printing your ticket…'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _K.brown,
                ),
              ),
            ],
          ),
        );
      case _KioskPrintState.printed:
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Center(
            child: _summaryChip(
              icon: Icons.print_rounded,
              label: _t('Talão impresso', 'Ticket printed'),
            ),
          ),
        );
      case _KioskPrintState.failed:
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            children: [
              Text(
                _t(
                  'Não foi possível imprimir o talão: $_printMessage',
                  'Could not print the ticket: $_printMessage',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: PosColors.error,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _reprintTicket,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(_t('Tentar novamente', 'Try again')),
                  ),
                  TextButton.icon(
                    onPressed: _openPrinterSettings,
                    icon: const Icon(Icons.settings_rounded, size: 18),
                    label: Text(_t('Impressora', 'Printer')),
                  ),
                ],
              ),
            ],
          ),
        );
      case _KioskPrintState.idle:
      case _KioskPrintState.skipped:
        return const SizedBox.shrink();
    }
  }

  Widget _summaryChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF1E2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _K.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _K.warning),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: _K.espresso,
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _ctaStyle() {
    return FilledButton.styleFrom(
      backgroundColor: _K.red,
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xFFEADBC8),
      disabledForegroundColor: _K.brownLight,
      elevation: 0,
      minimumSize: const Size(0, 54),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.1,
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    this.onTap,
    this.filled = false,
    this.size = 36,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled
              ? (enabled ? _K.red : const Color(0xFFEADBC8))
              : Colors.white,
          border: filled
              ? null
              : Border.all(color: _K.lineStrong, width: 1.5),
        ),
        child: Icon(
          icon,
          size: size * 0.56,
          color: filled ? Colors.white : _K.espresso,
        ),
      ),
    );
  }
}

class _AdminPinDialog extends StatefulWidget {
  const _AdminPinDialog({
    required this.title,
    required this.description,
    required this.verify,
    required this.t,
    this.onActivity,
  });

  final String title;
  final String description;
  final Future<String?> Function(String pin) verify;
  final String Function(String pt, String en) t;
  final VoidCallback? onActivity;

  @override
  State<_AdminPinDialog> createState() => _AdminPinDialogState();
}

class _AdminPinDialogState extends State<_AdminPinDialog> {
  final _pinCtrl = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final pin = _pinCtrl.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = widget.t('Introduza o PIN.', 'Enter the PIN.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await widget.verify(pin);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _K.creamSoft,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(
            Icons.admin_panel_settings_outlined,
            color: _K.red,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _K.espresso,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.description,
              style: const TextStyle(
                fontSize: 13.5,
                color: _K.brown,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _pinCtrl,
              autofocus: true,
              obscureText: true,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              onChanged: (_) => widget.onActivity?.call(),
              decoration: InputDecoration(
                labelText: 'PIN',
                labelStyle: const TextStyle(color: _K.brown),
                errorText: _error,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _K.lineStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _K.red, width: 2),
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: _K.brown),
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(widget.t('Cancelar', 'Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _K.red,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(widget.t('Confirmar', 'Confirm')),
        ),
      ],
    );
  }
}

class _KioskPrinterDialog extends StatefulWidget {
  const _KioskPrinterDialog({
    required this.initial,
    required this.service,
    required this.language,
    required this.restaurantName,
  });

  final KioskPrinterConfig? initial;
  final KioskPrinterService service;
  final String language;
  final String restaurantName;

  @override
  State<_KioskPrinterDialog> createState() => _KioskPrinterDialogState();
}

class _KioskPrinterDialogState extends State<_KioskPrinterDialog> {
  late KioskPrinterKind _kind;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late bool _autoPrint;
  late int _paperWidth;
  String _deviceAddress = '';
  String _deviceName = '';
  List<KioskPrinterDevice> _bluetoothDevices = [];
  List<KioskPrinterDevice> _usbDevices = [];
  bool _loadingDevices = false;
  int _deviceLoadSeq = 0;
  String? _devicesMessage;
  String? _testStatus;
  bool _testOk = false;
  bool _testing = false;

  String _t(String pt, String en) => widget.language == 'en' ? en : pt;

  @override
  void initState() {
    super.initState();
    final c =
        widget.initial ??
        const KioskPrinterConfig(kind: KioskPrinterKind.lan);
    _kind = c.kind;
    _hostCtrl = TextEditingController(text: c.host);
    _portCtrl = TextEditingController(text: '${c.port}');
    _autoPrint = c.autoPrint;
    _paperWidth = c.paperWidthMm;
    _deviceAddress = c.deviceAddress;
    _deviceName = c.deviceName;
    if (_kind != KioskPrinterKind.lan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDevices());
    }
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  KioskPrinterConfig _currentConfig() {
    final parsedPort = int.tryParse(_portCtrl.text.trim()) ?? 9100;
    return KioskPrinterConfig(
      kind: _kind,
      host: _hostCtrl.text.trim(),
      port: (parsedPort >= 1 && parsedPort <= 65535) ? parsedPort : 9100,
      deviceAddress: _deviceAddress.trim(),
      deviceName: _deviceName.trim(),
      paperWidthMm: _paperWidth,
      autoPrint: _autoPrint,
    );
  }

  Future<void> _loadDevices() async {
    final seq = ++_deviceLoadSeq;
    final kind = _kind;
    setState(() {
      _loadingDevices = kind != KioskPrinterKind.lan;
      _devicesMessage = null;
      if (kind == KioskPrinterKind.bluetooth) {
        _bluetoothDevices = [];
      } else if (kind == KioskPrinterKind.usb) {
        _usbDevices = [];
      }
    });
    if (kind == KioskPrinterKind.lan) return;
    try {
      if (kind == KioskPrinterKind.bluetooth) {
        final devices = await widget.service.listBluetoothDevices();
        if (!mounted || seq != _deviceLoadSeq) return;
        setState(() {
          _bluetoothDevices = devices;
          _loadingDevices = false;
          if (devices.isEmpty) {
            _devicesMessage = _emptyDevicesMessage(bluetooth: true);
          }
        });
      } else {
        final devices = await widget.service.listUsbDevices();
        if (!mounted || seq != _deviceLoadSeq) return;
        setState(() {
          _usbDevices = devices;
          _loadingDevices = false;
          if (devices.isEmpty) {
            _devicesMessage = _emptyDevicesMessage(bluetooth: false);
          }
        });
      }
    } on KioskPrinterException catch (e) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = _deviceError(e);
      });
    } catch (e) {
      if (!mounted || seq != _deviceLoadSeq) return;
      setState(() {
        _loadingDevices = false;
        _devicesMessage = _t(
          'Falha ao listar dispositivos.',
          'Failed to list devices.',
        );
      });
    }
  }

  String _emptyDevicesMessage({required bool bluetooth}) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return bluetooth
            ? _t(
                'Nenhuma impressora Bluetooth BLE encontrada. No iOS, apenas BLE é suportado.',
                'No Bluetooth BLE printer found. iOS supports BLE only.',
              )
            : _t(
                'O iOS não suporta impressão USB direta. Use LAN ou Bluetooth BLE.',
                'iOS does not support direct USB printing. Use LAN or Bluetooth BLE.',
              );
      case TargetPlatform.macOS:
        return bluetooth
            ? _t(
                'Nenhuma impressora Bluetooth no CUPS. Adicione-a em Ajustes do Sistema → Impressoras e Scanners.',
                'No Bluetooth printer in CUPS. Add it in System Settings → Printers & Scanners.',
              )
            : _t(
                'Nenhuma impressora USB no CUPS. Adicione-a em Ajustes do Sistema → Impressoras e Scanners.',
                'No USB printer in CUPS. Add it in System Settings → Printers & Scanners.',
              );
      case TargetPlatform.windows:
        return bluetooth
            ? _t(
                'Nenhuma porta COM Bluetooth encontrada. Emparelhe a impressora nas Definições do Windows.',
                'No Bluetooth COM port found. Pair the printer in Windows Settings.',
              )
            : _t(
                'Nenhuma impressora instalada no Windows.',
                'No printer installed in Windows.',
              );
      case TargetPlatform.linux:
        return bluetooth
            ? _t(
                'Nenhum dispositivo Bluetooth emparelhado no BlueZ.',
                'No Bluetooth device paired in BlueZ.',
              )
            : _t(
                'Nenhuma impressora USB (/dev/usb/lp*) ou fila CUPS USB encontrada.',
                'No USB printer (/dev/usb/lp*) or CUPS USB queue found.',
              );
      default:
        return bluetooth
            ? _t(
                'Nenhum dispositivo Bluetooth emparelhado.',
                'No paired Bluetooth devices.',
              )
            : _t(
                'Nenhuma impressora USB ligada.',
                'No USB printer connected.',
              );
    }
  }

  String? _platformHint() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        if (_kind == KioskPrinterKind.bluetooth) {
          return _t(
            'No iOS apenas impressoras Bluetooth BLE são suportadas; Bluetooth Classic/SPP não aparece.',
            'iOS supports Bluetooth BLE printers only; Bluetooth Classic/SPP is not visible.',
          );
        }
        if (_kind == KioskPrinterKind.usb) {
          return _t(
            'USB direto não é suportado no iOS. Use LAN ou Bluetooth BLE.',
            'Direct USB is not supported on iOS. Use LAN or Bluetooth BLE.',
          );
        }
        return null;
      case TargetPlatform.macOS:
        return _t(
          'Impressoras USB/Bluetooth são enviadas pelo CUPS. Adicione a impressora em Ajustes do Sistema → Impressoras e Scanners.',
          'USB/Bluetooth printers are sent via CUPS. Add the printer in System Settings → Printers & Scanners.',
        );
      case TargetPlatform.windows:
        return _kind == KioskPrinterKind.bluetooth
            ? _t(
                'Emparelhe a impressora no Windows e escolha a porta COM Bluetooth criada.',
                'Pair the printer in Windows and choose the Bluetooth COM port.',
              )
            : _t(
                'Escolha uma impressora instalada no Windows (fila de impressão).',
                'Choose a printer installed in Windows (print queue).',
              );
      case TargetPlatform.linux:
        return _kind == KioskPrinterKind.bluetooth
            ? _t(
                'Emparelhe a impressora no BlueZ e escolha o dispositivo.',
                'Pair the printer in BlueZ and choose the device.',
              )
            : _t(
                'Escolha uma impressora direta /dev/usb/lp* ou uma fila CUPS USB.',
                'Choose a direct /dev/usb/lp* printer or a CUPS USB queue.',
              );
      default:
        return null;
    }
  }

  String _deviceError(KioskPrinterException e) {
    switch (e.code) {
      case 'UNSUPPORTED':
        return _t(
          'Ligação Bluetooth/USB não suportada nesta plataforma.',
          'Bluetooth/USB connection is not supported on this platform.',
        );
      case 'UNSUPPORTED_USB':
        return _t(
          'USB direto não é suportado no iOS. Use LAN ou Bluetooth BLE.',
          'Direct USB printing is not supported on iOS. Use LAN or Bluetooth BLE.',
        );
      case 'UNSUPPORTED_BLUETOOTH':
        return _t(
          'Impressão Bluetooth não disponível neste dispositivo.',
          'Bluetooth printing is not available on this device.',
        );
      case 'DISABLED':
        return _t(
          'Ligue o Bluetooth do dispositivo.',
          'Turn on Bluetooth on this device.',
        );
      case 'PERMISSION':
        return _t(
          'Permissão Bluetooth/USB negada.',
          'Bluetooth/USB permission denied.',
        );
      default:
        return e.message.isEmpty ? e.code : e.message;
    }
  }

  String _errorText(Object e) {
    if (e is KioskPrinterException) {
      switch (e.code) {
        case 'UNSUPPORTED':
          return _t(
            'ligação Bluetooth/USB não suportada',
            'Bluetooth/USB connection not supported',
          );
        case 'UNSUPPORTED_USB':
          return _t(
            'USB direto não suportado no iOS',
            'direct USB not supported on iOS',
          );
        case 'UNSUPPORTED_BLUETOOTH':
          return _t('Bluetooth não disponível', 'Bluetooth not available');
        case 'DISABLED':
          return _t('ligue o Bluetooth do dispositivo', 'turn on Bluetooth on this device');
        case 'PERMISSION':
          return _t('permissão negada', 'permission denied');
        case 'NOT_FOUND':
          return _t('dispositivo não encontrado', 'device not found');
        case 'TIMEOUT':
          return _t('tempo esgotado', 'timed out');
        default:
          return e.message.isEmpty ? _t('erro desconhecido', 'unknown error') : e.message;
      }
    }
    if (e is TimeoutException) {
      return _t('tempo esgotado', 'timed out');
    }
    return _t('erro desconhecido', 'unknown error');
  }

  Future<void> _testPrint() async {
    final config = _currentConfig();
    if (!config.isConfigured) {
      setState(() {
        _testOk = false;
        _testStatus = _t(
          'Indique a impressora primeiro.',
          'Set the printer first.',
        );
      });
      return;
    }
    setState(() {
      _testing = true;
      _testStatus = null;
    });
    try {
      final bytes = buildKioskTestPage(
        restaurantName: widget.restaurantName,
        paperWidthMm: config.paperWidthMm,
        language: widget.language,
      );
      final sending = widget.service.send(config, bytes);
      // System permission prompts must not be cut off by the client timeout.
      if (devicePrinterWaitsForPermission(config)) {
        await sending;
      } else {
        await sending.timeout(devicePrinterTimeout);
      }
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testOk = true;
        _testStatus = _t('Talão de teste enviado.', 'Test ticket sent.');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testOk = false;
        _testStatus =
            _t('Falha no teste: ', 'Test failed: ') + _errorText(e);
      });
    }
  }

  void _save() {
    final config = _currentConfig();
    if (!config.isConfigured) {
      setState(() {
        _testOk = false;
        _testStatus = _t(
          'Indique a impressora primeiro.',
          'Set the printer first.',
        );
      });
      return;
    }
    Navigator.of(context).pop(config);
  }

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.1,
        color: _K.warning,
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _K.brown),
        hintText: hint,
        prefixIcon: icon == null
            ? null
            : Icon(icon, color: _K.brownLight),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _K.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _K.red, width: 2),
        ),
      ),
    );
  }

  List<Widget> _lanFields() {
    return [
      _field(
        controller: _hostCtrl,
        label: _t('Endereço IP / anfitrião', 'IP address / host'),
        hint: '192.168.1.50',
        icon: Icons.lan_rounded,
        keyboardType: TextInputType.url,
      ),
      const SizedBox(height: 10),
      _field(
        controller: _portCtrl,
        label: _t('Porta', 'Port'),
        hint: '9100',
        icon: Icons.settings_ethernet_rounded,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
      ),
    ];
  }

  List<Widget> _deviceFields() {
    final isBluetooth = _kind == KioskPrinterKind.bluetooth;
    final devices = isBluetooth ? _bluetoothDevices : _usbDevices;
    final selectedId = isBluetooth ? _deviceAddress : _deviceName;
    if (_loadingDevices) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                _t('A procurar dispositivos…', 'Looking for devices…'),
                style: const TextStyle(
                  fontSize: 13,
                  color: _K.brown,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    final hint = _platformHint();
    return [
      if (hint != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: _K.red.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: _K.red,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(fontSize: 12, color: _K.brown),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
      Row(
        children: [
          Expanded(
            child: Text(
              _devicesMessage ??
                  (isBluetooth
                      ? _t(
                          'Escolha uma impressora emparelhada:',
                          'Choose a paired printer:',
                        )
                      : _t(
                          'Escolha uma impressora USB:',
                          'Choose a USB printer:',
                        )),
              style: const TextStyle(
                fontSize: 12.5,
                color: _K.brown,
              ),
            ),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: _K.red),
            onPressed: _loadDevices,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(_t('Atualizar', 'Refresh')),
          ),
        ],
      ),
      const SizedBox(height: 4),
      for (final d in devices)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: selectedId == d.id
                ? _K.red.withValues(alpha: 0.08)
                : _K.warmTile,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selectedId == d.id ? _K.red : _K.line,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() {
                if (isBluetooth) {
                  _deviceAddress = d.id;
                } else {
                  _deviceName = d.id;
                }
                _testStatus = null;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedId == d.id
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: selectedId == d.id
                          ? _K.red
                          : _K.brownLight,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: _K.espresso,
                            ),
                          ),
                          if (d.detail.isNotEmpty)
                            Text(
                              d.detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: _K.brown,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (selectedId.isNotEmpty && !devices.any((d) => d.id == selectedId))
        Text(
          _t('Selecionado: $selectedId', 'Selected: $selectedId'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _K.brown,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    final segmentStyle = SegmentedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: _K.espresso,
      selectedBackgroundColor: _K.red,
      selectedForegroundColor: Colors.white,
      side: const BorderSide(color: _K.lineStrong),
      textStyle: const TextStyle(fontWeight: FontWeight.w800),
    );
    return Dialog(
      backgroundColor: _K.creamSoft,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.print_rounded, color: _K.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _t('Impressora do quiosque', 'Kiosk printer'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                        color: _K.espresso,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _t('Fechar', 'Close'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _K.line),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionLabel(_t('Ligação', 'Connection')),
                    const SizedBox(height: 8),
                    SegmentedButton<KioskPrinterKind>(
                      showSelectedIcon: false,
                      style: segmentStyle,
                      segments: const [
                        ButtonSegment(
                          value: KioskPrinterKind.lan,
                          label: Text('LAN'),
                        ),
                        ButtonSegment(
                          value: KioskPrinterKind.bluetooth,
                          label: Text('Bluetooth'),
                        ),
                        ButtonSegment(
                          value: KioskPrinterKind.usb,
                          label: Text('USB'),
                        ),
                      ],
                      selected: {kind},
                      onSelectionChanged: (selection) {
                        final next = selection.first;
                        if (next == kind) return;
                        setState(() {
                          _kind = next;
                          _devicesMessage = null;
                          _testStatus = null;
                        });
                        if (next != KioskPrinterKind.lan) _loadDevices();
                      },
                    ),
                    const SizedBox(height: 14),
                    if (kind == KioskPrinterKind.lan)
                      ..._lanFields()
                    else
                      ..._deviceFields(),
                    const SizedBox(height: 14),
                    _sectionLabel(_t('Papel', 'Paper')),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      style: segmentStyle,
                      segments: const [
                        ButtonSegment(value: 58, label: Text('58 mm')),
                        ButtonSegment(value: 80, label: Text('80 mm')),
                      ],
                      selected: {_paperWidth},
                      onSelectionChanged: (selection) =>
                          setState(() => _paperWidth = selection.first),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t(
                                  'Imprimir talão automaticamente',
                                  'Auto-print ticket',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: _K.espresso,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _t(
                                  'Imprime o talão do cliente depois de cada encomenda.',
                                  'Prints the customer ticket after each order.',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _K.brown,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _autoPrint,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _K.red,
                          onChanged: (v) => setState(() => _autoPrint = v),
                        ),
                      ],
                    ),
                    if (_testStatus != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: (_testOk ? PosColors.success : PosColors.error)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _testOk
                                  ? Icons.check_circle_rounded
                                  : Icons.error_outline_rounded,
                              size: 18,
                              color: _testOk
                                  ? PosColors.success
                                  : PosColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _testStatus!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: _K.espresso,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: _K.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: _K.red),
                    onPressed: _testing ? null : _testPrint,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.receipt_long_rounded, size: 18),
                    label: Text(_t('Testar', 'Test print')),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _K.red,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    onPressed: _testing ? null : _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(_t('Guardar', 'Save')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
