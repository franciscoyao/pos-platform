import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../ops_helpers.dart';
import 'waiter_models.dart';

/// Compact, high-density floor view designed for instant table scanning
/// and one-hand table opening on handheld phones, tablets and desktops.
class WaiterFloorView extends StatelessWidget {
  const WaiterFloorView({
    super.key,
    required this.compact,
    required this.loadingFloor,
    required this.floorError,
    required this.floorZones,
    required this.floorFilter,
    required this.pendingQrOrders,
    required this.reservations,
    required this.tableNumberController,
    required this.tableInputError,
    required this.openingTable,
    required this.onSelectTakeaway,
    required this.onSubmitTableNumber,
    required this.onOpenKeypad,
    required this.onFilterChanged,
    required this.onRefreshFloor,
    required this.onReloadAll,
    required this.onTapTable,
    required this.onSelectSession,
    required this.onRefreshReservations,
    required this.onConfirmReservation,
    required this.onSeatReservation,
    required this.onNoShowReservation,
    this.trailingSection,
  });

  final bool compact;
  final bool loadingFloor;
  final String? floorError;
  final List<Map<String, dynamic>> floorZones;
  final int floorFilter;
  final List<Map<String, dynamic>> pendingQrOrders;
  final List<Map<String, dynamic>> reservations;
  final TextEditingController tableNumberController;
  final String? tableInputError;
  final bool openingTable;
  final VoidCallback onSelectTakeaway;
  final VoidCallback onSubmitTableNumber;
  final VoidCallback onOpenKeypad;
  final ValueChanged<int> onFilterChanged;
  final VoidCallback onRefreshFloor;
  final VoidCallback onReloadAll;
  final ValueChanged<Map<String, dynamic>> onTapTable;
  final ValueChanged<String> onSelectSession;
  final VoidCallback onRefreshReservations;
  final ValueChanged<Map<String, dynamic>> onConfirmReservation;
  final ValueChanged<Map<String, dynamic>> onSeatReservation;
  final ValueChanged<Map<String, dynamic>> onNoShowReservation;
  final Widget? trailingSection;

  Map<int, int> _filterCounts() {
    final counts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
    for (final z in floorZones) {
      for (final t in jsonMapList(z['tables'])) {
        final bucket = tableFilterBucket(t);
        if (counts.containsKey(bucket)) {
          counts[bucket] = counts[bucket]! + 1;
        }
      }
    }
    return counts;
  }

  List<Map<String, dynamic>> _visibleTables(Map<String, dynamic> zone) {
    final tables = jsonMapList(zone['tables']);
    if (floorFilter == 0) return tables;
    return tables.where((t) => tableFilterBucket(t) == floorFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCommandBar(context),
        if (pendingQrOrders.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildQrBanner(context),
        ],
        const SizedBox(height: 10),
        _buildFloorGrid(context),
        if (reservations.isNotEmpty || !compact) ...[
          const SizedBox(height: 12),
          _buildReservations(context),
        ],
        if (trailingSection != null) ...[
          const SizedBox(height: 12),
          trailingSection!,
        ],
      ],
    );
  }

  Widget _buildCommandBar(BuildContext context) {
    final modeToggle = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: PosColors.white,
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.border),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
        children: [
          _segmentedButton(
            label: 'Mesa',
            icon: Icons.table_restaurant_outlined,
            selected: true,
            expand: compact,
            onTap: () {},
          ),
          const SizedBox(width: 4),
          _segmentedButton(
            label: 'Takeaway',
            icon: Icons.shopping_bag_outlined,
            selected: false,
            expand: compact,
            onTap: onSelectTakeaway,
          ),
        ],
      ),
    );

    final tableEntry = Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: PosColors.white,
        borderRadius: PosRadii.mdBorder,
        border: Border.all(
          color: tableInputError != null ? PosColors.error : PosColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: tableNumberController,
                  enabled: !openingTable,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => onSubmitTableNumber(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: PosColors.darkNavy,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Nº da mesa (ex.: 12)',
                    prefixIcon: Icon(Icons.tag, size: 18),
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: 'Teclado numérico',
                child: InkWell(
                  borderRadius: PosRadii.smBorder,
                  onTap: openingTable ? null : onOpenKeypad,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: PosColors.background,
                      borderRadius: PosRadii.smBorder,
                      border: Border.all(color: PosColors.border),
                    ),
                    child: const Icon(
                      Icons.dialpad_rounded,
                      size: 19,
                      color: PosColors.darkNavy,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                height: 40,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: openingTable ? null : onSubmitTableNumber,
                  icon: openingTable
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: PosColors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Entrar'),
                ),
              ),
            ],
          ),
          if (tableInputError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 8, 2),
              child: Text(
                tableInputError!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: PosColors.error,
                ),
              ),
            ),
        ],
      ),
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [modeToggle, const SizedBox(height: 8), tableEntry],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        modeToggle,
        const SizedBox(width: 10),
        Expanded(child: tableEntry),
      ],
    );
  }

  Widget _segmentedButton({
    required String label,
    required IconData icon,
    required bool selected,
    required bool expand,
    required VoidCallback onTap,
  }) {
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: compact ? 38 : 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? PosColors.darkNavy : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 17,
            color: selected ? PosColors.white : PosColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? PosColors.white : PosColors.darkNavy,
              ),
            ),
          ),
        ],
      ),
    );
    final tappable = InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: child,
    );
    return expand ? Expanded(child: tappable) : tappable;
  }

  Widget _buildQrBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: PosColors.warning.withValues(alpha: 0.1),
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.warning.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                size: 18,
                color: PosColors.warning,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pedidos QR por aceitar (${pendingQrOrders.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final o in pendingQrOrders)
                InkWell(
                  borderRadius: PosRadii.pillBorder,
                  onTap: () {
                    final sid = jsonString(o, 'session_id');
                    if (sid.isNotEmpty) onSelectSession(sid);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PosColors.white,
                      borderRadius: PosRadii.pillBorder,
                      border: Border.all(
                        color: PosColors.warning.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'Mesa ${jsonString(o, 'table_label', '?')} · ${formatCents(jsonInt(o, 'total_cents'))}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PosColors.darkNavy,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFloorGrid(BuildContext context) {
    if (loadingFloor) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: PosLoadingIndicator(),
      );
    }
    if (floorError != null) {
      return PosErrorMessage(message: floorError!, onRetry: onReloadAll);
    }
    if (floorZones.isEmpty) {
      return const PosEmptyState(
        icon: Icons.table_restaurant_outlined,
        title: 'Sem mesas',
        message: 'O responsável ainda não configurou zonas e mesas.',
      );
    }
    final counts = _filterCounts();
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    final filters = <(int, String, int, Color)>[
      (0, 'Todas', total, PosColors.darkNavy),
      (1, 'Livres', counts[1]!, PosColors.success),
      (2, 'Ocupadas', counts[2]!, PosColors.blue),
      (3, 'A pagar', counts[3]!, PosColors.warning),
      if (counts[4]! > 0) (4, 'Juntadas', counts[4]!, PosColors.textMuted),
    ];
    final visibleZones = [
      for (final z in floorZones)
        if (_visibleTables(z).isNotEmpty) z,
    ];

    Widget filterPill((int, String, int, Color) f) {
      final selected = floorFilter == f.$1;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: InkWell(
          borderRadius: PosRadii.pillBorder,
          onTap: () => onFilterChanged(f.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? f.$4 : PosColors.white,
              borderRadius: PosRadii.pillBorder,
              border: Border.all(color: selected ? f.$4 : PosColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (f.$1 != 0 && !selected) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: f.$4,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  '${f.$2} ${f.$3}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? PosColors.white : PosColors.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [for (final f in filters) filterPill(f)]),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Atualizar',
              visualDensity: VisualDensity.compact,
              onPressed: onRefreshFloor,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visibleZones.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              color: PosColors.white,
              borderRadius: PosRadii.lgBorder,
              border: Border.all(color: PosColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.filter_alt_off_outlined,
                  color: PosColors.textMuted,
                  size: 28,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sem mesas neste filtro.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: PosColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => onFilterChanged(0),
                  child: const Text('Mostrar todas'),
                ),
              ],
            ),
          ),
        for (final z in visibleZones) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 7),
            child: Row(
              children: [
                Text(
                  jsonString(z, 'name'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: PosColors.textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: PosColors.border.withValues(alpha: 0.6),
                    borderRadius: PosRadii.pillBorder,
                  ),
                  child: Text(
                    '${_visibleTables(z).length}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: PosColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, c) {
              final spacing = compact ? 8.0 : 10.0;
              final cols = compact
                  ? (c.maxWidth >= 560 ? 4 : (c.maxWidth >= 310 ? 3 : 2))
                  : (c.maxWidth >= 1040
                        ? 6
                        : c.maxWidth >= 820
                        ? 5
                        : c.maxWidth >= 600
                        ? 4
                        : 3);
              final w = (c.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final t in _visibleTables(z))
                    SizedBox(width: w, child: _tableCard(t)),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _tableCard(Map<String, dynamic> t) {
    final status = jsonString(t, 'status', 'free');
    final disabled = jsonBool(t, 'disabled');
    final mergedInto = jsonString(t, 'merged_into_session_id');
    final mergedIntoLabel = jsonString(t, 'merged_into_table_label');
    final isMerged = status == 'merged' && mergedInto.isNotEmpty;
    final label = jsonString(t, 'label');
    final billTotal = jsonInt(t, 'bill_total_cents');
    final billPaid = jsonInt(t, 'bill_paid_cents');
    final capacity = jsonInt(t, 'capacity');
    final guests = jsonInt(t, 'guest_count');
    final elapsed = compactElapsed(t['opened_at']);
    final accent = tableAccentColor(t);
    final bg = tableSurfaceColor(t);

    final statusText = disabled
        ? 'Desativada'
        : (isMerged ? 'Juntada' : statusLabel(status));

    return Material(
      color: bg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: PosRadii.mdBorder,
        side: BorderSide(
          color: status == 'bill_requested'
              ? PosColors.warning.withValues(alpha: 0.7)
              : (status == 'occupied'
                    ? PosColors.blue.withValues(alpha: 0.45)
                    : PosColors.border),
        ),
      ),
      child: InkWell(
        onTap: disabled ? null : () => onTapTable(t),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 8 : 10,
                    compact ? 9 : 11,
                    compact ? 7 : 10,
                    compact ? 9 : 11,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: compact ? 58 : 70),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Mesa $label',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: compact ? 13.5 : 15,
                                  fontWeight: FontWeight.w800,
                                  color: disabled
                                      ? PosColors.textMuted
                                      : PosColors.darkNavy,
                                ),
                              ),
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (isMerged)
                          Text(
                            mergedIntoLabel.isEmpty
                                ? 'Juntada'
                                : '→ Mesa $mergedIntoLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: PosColors.textSecondary,
                            ),
                          )
                        else
                          Text(
                            statusText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 11 : 12,
                              fontWeight: FontWeight.w700,
                              color: disabled ? PosColors.textMuted : accent,
                            ),
                          ),
                        const SizedBox(height: 4),
                        if (status == 'free' && !disabled)
                          Text(
                            capacity > 0 ? '$capacity lug.' : 'Toque para abrir',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: PosColors.textMuted,
                            ),
                          )
                        else if (billTotal > 0)
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  formatCents(billTotal),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: compact ? 12 : 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: PosColors.darkNavy,
                                  ),
                                ),
                              ),
                              if (!compact && elapsed.isNotEmpty)
                                Text(
                                  elapsed,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: PosColors.textMuted,
                                  ),
                                ),
                            ],
                          )
                        else if (!isMerged && (guests > 0 || elapsed.isNotEmpty))
                          Row(
                            children: [
                              if (guests > 0) ...[
                                const Icon(
                                  Icons.people_outline_rounded,
                                  size: 13,
                                  color: PosColors.textMuted,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '$guests',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: PosColors.textMuted,
                                  ),
                                ),
                              ],
                              if (guests > 0 && elapsed.isNotEmpty)
                                const SizedBox(width: 6),
                              if (elapsed.isNotEmpty)
                                Text(
                                  elapsed,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: PosColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        if (!compact && billPaid > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'Pago ${formatCents(billPaid)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: PosColors.success,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _sortedReservations() {
    return [...reservations]..sort(
      (a, b) =>
          ('${jsonString(a, 'local_date')} ${jsonString(a, 'local_time')}')
              .compareTo(
                '${jsonString(b, 'local_date')} ${jsonString(b, 'local_time')}',
              ),
    );
  }

  Widget _reservationRow(Map<String, dynamic> r) {
    final pending = jsonString(r, 'status') == 'pending';
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: PosColors.background,
        borderRadius: PosRadii.smBorder,
        border: Border.all(color: PosColors.border),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${jsonString(r, 'local_time')} · ${jsonString(r, 'customer_name')} · ${jsonInt(r, 'party_size')}p'
            '${jsonString(r, 'table_label').isEmpty ? '' : ' · Mesa ${jsonString(r, 'table_label')}'}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: PosColors.darkNavy,
            ),
          ),
          PosStatusBadge(
            label: pending ? 'Pendente' : 'Confirmada',
            tone: pending ? PosBadgeTone.warning : PosBadgeTone.success,
          ),
          if (pending)
            SizedBox(
              height: 36,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => onConfirmReservation(r),
                child: const Text('Confirmar'),
              ),
            )
          else
            SizedBox(
              height: 36,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => onSeatReservation(r),
                child: const Text('Sentar'),
              ),
            ),
          SizedBox(
            height: 36,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () => onNoShowReservation(r),
              child: const Text('Não compareceu'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservations(BuildContext context) {
    final rows = _sortedReservations();
    if (compact) {
      return PosCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: const Icon(
            Icons.event_seat_outlined,
            size: 20,
            color: PosColors.blue,
          ),
          title: Text(
            'Reservas e chegadas (${rows.length})',
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
          ),
          children: [for (final r in rows) _reservationRow(r)],
        ),
      );
    }
    return PosCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_seat_outlined,
                size: 18,
                color: PosColors.blue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reservas e chegadas (${rows.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Atualizar reservas',
                visualDensity: VisualDensity.compact,
                onPressed: onRefreshReservations,
                icon: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Sem reservas pendentes ou confirmadas para hoje.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: PosColors.textSecondary,
                ),
              ),
            )
          else
            for (final r in rows) _reservationRow(r),
        ],
      ),
    );
  }
}
