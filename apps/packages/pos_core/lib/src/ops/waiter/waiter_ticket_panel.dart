import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../ops_helpers.dart';
import 'waiter_models.dart';

/// Right-hand order rail on desktop/tablet and basket sheet body on phones.
/// On wide dine-in screens it offers a 2-tab toggle between the live draft
/// basket and the table's sent rounds so waiters never lose track of either.
class WaiterTicketPanel extends StatelessWidget {
  const WaiterTicketPanel({
    super.key,
    required this.takeawayMode,
    required this.sessionId,
    required this.sessionDetail,
    required this.basket,
    required this.basketStatus,
    required this.basketError,
    required this.basketSubmissionId,
    required this.sending,
    required this.inSheet,
    required this.railTab,
    required this.onRailTabChanged,
    required this.onCloseSheet,
    required this.onDecrementItem,
    required this.onIncrementItem,
    required this.onEditItem,
    required this.onRemoveItem,
    required this.onClearBasket,
    required this.onSend,
    required this.onDiscardFailed,
    required this.ordersContent,
  });

  final bool takeawayMode;
  final String? sessionId;
  final Map<String, dynamic>? sessionDetail;
  final List<BasketItem> basket;
  final String? basketStatus;
  final String? basketError;
  final String? basketSubmissionId;
  final bool sending;
  final bool inSheet;
  final int railTab; // 0 Carrinho, 1 Pedidos
  final ValueChanged<int> onRailTabChanged;
  final VoidCallback? onCloseSheet;
  final ValueChanged<int> onDecrementItem;
  final ValueChanged<int> onIncrementItem;
  final ValueChanged<int> onEditItem;
  final ValueChanged<int> onRemoveItem;
  final VoidCallback onClearBasket;
  final VoidCallback onSend;
  final VoidCallback onDiscardFailed;
  final Widget? ordersContent;

  int get _basketTotal => basket.fold(0, (sum, it) => sum + it.lineTotal);
  int get _basketQty => basket.fold(0, (sum, it) => sum + it.quantity);

  @override
  Widget build(BuildContext context) {
    final targetReady = takeawayMode || sessionId != null;
    final status = jsonString(sessionDetail ?? {}, 'status');
    final sessionOpen =
        takeawayMode || status == 'open' || status == 'bill_requested';
    final label = takeawayMode
        ? 'Takeaway'
        : (sessionDetail == null
              ? 'Selecione uma mesa'
              : 'Mesa ${jsonString(sessionDetail!, 'table_label')}');
    final failed = basketStatus == 'failed';
    final orders = jsonMapList(sessionDetail?['orders']);
    final nextRound = orders.length + 1;
    final showDualTabs = !inSheet && !takeawayMode && ordersContent != null;
    final activeTab = showDualTabs ? railTab : 0;

    return Container(
      decoration: BoxDecoration(
        color: PosColors.white,
        border: inSheet
            ? null
            : const Border(left: BorderSide(color: PosColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (inSheet)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PosColors.border,
                    borderRadius: PosRadii.pillBorder,
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              inSheet ? 8 : 14,
              inSheet ? 6 : 10,
              8,
            ),
            child: Row(
              children: [
                Icon(
                  takeawayMode
                      ? Icons.shopping_bag_outlined
                      : Icons.receipt_long_outlined,
                  size: 20,
                  color: PosColors.blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: PosColors.darkNavy,
                        ),
                      ),
                      if (!takeawayMode && sessionDetail != null)
                        Text(
                          '${statusLabel(status)} · ${orders.length} ${orders.length == 1 ? 'rodada' : 'rodadas'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PosColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (basketStatus != null && basketStatus != 'failed')
                  PosStatusBadge(
                    label: statusLabel(basketStatus!),
                    tone: toneForStatus(basketStatus!),
                  ),
                if (activeTab == 0 && basket.isNotEmpty && !failed)
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: PosColors.error,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: sending ? null : onClearBasket,
                    child: const Text('Limpar'),
                  ),
                if (inSheet)
                  IconButton(
                    tooltip: 'Fechar',
                    onPressed:
                        onCloseSheet ?? () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          if (showDualTabs) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: PosColors.background,
                  borderRadius: PosRadii.mdBorder,
                  border: Border.all(color: PosColors.border),
                ),
                child: Row(
                  children: [
                    _railTabButton(
                      label: _basketQty > 0
                          ? 'Carrinho ($_basketQty)'
                          : 'Carrinho',
                      selected: activeTab == 0,
                      onTap: () => onRailTabChanged(0),
                    ),
                    const SizedBox(width: 4),
                    _railTabButton(
                      label: orders.isNotEmpty
                          ? 'Pedidos (${orders.length})'
                          : 'Pedidos',
                      selected: activeTab == 1,
                      onTap: () => onRailTabChanged(1),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Divider(height: 1),
          if (activeTab == 1 && ordersContent != null)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: ordersContent!,
              ),
            )
          else ...[
            if (failed && basketError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PosColors.error.withValues(alpha: 0.08),
                    border: Border.all(
                      color: PosColors.error.withValues(alpha: 0.3),
                    ),
                    borderRadius: PosRadii.smBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: PosColors.error,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Envio não confirmado',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: PosColors.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(basketError!, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 6),
                      Text(
                        'Submission ID: ${shortId(basketSubmissionId ?? '')}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: PosColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: basket.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: PosColors.background,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shopping_basket_outlined,
                                size: 26,
                                color: PosColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              targetReady
                                  ? 'Carrinho vazio'
                                  : 'Nenhuma mesa ativa',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PosColors.darkNavy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              targetReady
                                  ? 'Toque nos produtos para adicionar itens a esta rodada.'
                                  : 'Escolha Mesa ou Takeaway para começar.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: PosColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      itemCount: basket.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final it = basket[index];
                        return _basketItemCard(it, index, failed);
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: const BoxDecoration(
                color: PosColors.white,
                border: Border(top: BorderSide(color: PosColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total estimado ($_basketQty ${_basketQty == 1 ? 'item' : 'itens'})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PosColors.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        formatCents(_basketTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          color: PosColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 2, bottom: 10),
                    child: Text(
                      'IVA incluído · totais finais calculados pelo servidor.',
                      style: TextStyle(
                        fontSize: 11,
                        color: PosColors.textMuted,
                      ),
                    ),
                  ),
                  if (failed) ...[
                    PosButton(
                      label: 'Repetir envio seguro',
                      icon: Icons.refresh_rounded,
                      expand: true,
                      isLoading: sending,
                      onPressed: onSend,
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: onDiscardFailed,
                      child: const Text('Descartar rascunho não confirmado'),
                    ),
                  ] else
                    PosButton(
                      label: takeawayMode
                          ? 'Enviar Takeaway'
                          : (orders.isNotEmpty
                                ? 'Enviar Ronda $nextRound'
                                : 'Enviar nova rodada'),
                      icon: Icons.send_rounded,
                      expand: true,
                      size: PosButtonSize.large,
                      isLoading: sending,
                      onPressed: (basket.isEmpty ||
                              !targetReady ||
                              !sessionOpen ||
                              sending)
                          ? null
                          : onSend,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _railTabButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? PosColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x14102A43),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? PosColors.darkNavy : PosColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _basketItemCard(BasketItem it, int index, bool failed) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 8, 8),
      decoration: BoxDecoration(
        color: PosColors.background,
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5, right: 6),
                child: stationDot(it.station),
              ),
              Expanded(
                child: Text(
                  it.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatCents(it.lineTotal),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: PosColors.darkNavy,
                ),
              ),
            ],
          ),
          if (it.modifierNames.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3, left: 14),
              child: Text(
                it.modifierNames.join(', '),
                style: const TextStyle(
                  fontSize: 12,
                  color: PosColors.textSecondary,
                ),
              ),
            ),
          if (it.course.isNotEmpty || it.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 14),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (it.course.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: PosColors.blue.withValues(alpha: 0.1),
                        borderRadius: PosRadii.pillBorder,
                      ),
                      child: Text(
                        courseLabel(it.course),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: PosColors.blue,
                        ),
                      ),
                    ),
                  if (it.notes.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: PosColors.warning.withValues(alpha: 0.12),
                        borderRadius: PosRadii.pillBorder,
                      ),
                      child: Text(
                        it.notes,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: PosColors.warning,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: PosColors.white,
                  borderRadius: PosRadii.smBorder,
                  border: Border.all(color: PosColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: PosRadii.smBorder,
                      onTap: failed ? null : () => onDecrementItem(index),
                      child: const SizedBox(
                        width: 32,
                        height: 30,
                        child: Icon(Icons.remove_rounded, size: 17),
                      ),
                    ),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${it.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: PosColors.darkNavy,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: PosRadii.smBorder,
                      onTap: failed ? null : () => onIncrementItem(index),
                      child: const SizedBox(
                        width: 32,
                        height: 30,
                        child: Icon(Icons.add_rounded, size: 17),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Editar nota ou fase',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: const Icon(
                  Icons.edit_note_rounded,
                  size: 20,
                  color: PosColors.textSecondary,
                ),
                onPressed: failed ? null : () => onEditItem(index),
              ),
              IconButton(
                tooltip: 'Remover',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: PosColors.error,
                ),
                onPressed: failed ? null : () => onRemoveItem(index),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared view of a table's bill summary, grouped actions, merged tables and
/// sent rounds. Rendered in the phone `Pedidos` tab and in the desktop right
/// rail `Pedidos` tab.
class WaiterOrdersContent extends StatelessWidget {
  const WaiterOrdersContent({
    super.key,
    required this.detail,
    required this.compact,
    required this.onAddItems,
    required this.onMerge,
    required this.onSeparateShortcut,
    required this.onSeparateMerged,
    required this.onTransfer,
    required this.onSwitchTable,
    required this.onRequestBill,
    required this.onViewBill,
    required this.onOpenCashier,
    required this.onCancelOrderItem,
    this.submissionsSection,
  });

  final Map<String, dynamic> detail;
  final bool compact;
  final VoidCallback onAddItems;
  final VoidCallback onMerge;
  final VoidCallback onSeparateShortcut;
  final ValueChanged<Map<String, dynamic>> onSeparateMerged;
  final VoidCallback onTransfer;
  final VoidCallback onSwitchTable;
  final VoidCallback onRequestBill;
  final VoidCallback onViewBill;
  final ValueChanged<String> onOpenCashier;
  final void Function(Map<String, dynamic> item, Map<String, dynamic> order)
  onCancelOrderItem;
  final Widget? submissionsSection;

  @override
  Widget build(BuildContext context) {
    final status = jsonString(detail, 'status');
    final orders = jsonMapList(detail['orders']);
    final merged = jsonMapList(detail['merged_sessions']);
    final bill = detail['bill'] == null ? null : jsonMap(detail['bill']);
    final billId = bill == null ? '' : jsonString(bill, 'id');
    final billTotal = bill == null ? 0 : jsonInt(bill, 'total_cents');
    final billPaid = bill == null ? 0 : jsonInt(bill, 'paid_cents');
    final billRemaining = bill == null
        ? 0
        : (jsonInt(bill, 'remaining_cents') > 0
              ? jsonInt(bill, 'remaining_cents')
              : (billTotal - billPaid).clamp(0, billTotal));
    final targetLabel = jsonString(detail, 'table_label');
    final sessionId = jsonString(detail, 'id');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bill != null && billTotal > 0) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PosColors.darkNavy,
              borderRadius: PosRadii.lgBorder,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total da conta',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: PosColors.textOnNavyMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatCents(billTotal),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: PosColors.white,
                        ),
                      ),
                      if (billPaid > 0)
                        Text(
                          'Pago ${formatCents(billPaid)} · Falta ${formatCents(billRemaining)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PosColors.textOnNavyMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (billId.isNotEmpty)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: PosColors.blue,
                      foregroundColor: PosColors.white,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => onOpenCashier(billId),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                    label: const Text('Cobrar'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        _actionGroup('Pedido', [
          _actionTile(
            label: 'Adicionar itens',
            icon: Icons.add_shopping_cart_rounded,
            primary: true,
            onPressed: onAddItems,
          ),
        ]),
        const SizedBox(height: 10),
        _actionGroup('Mesa', [
          _actionTile(
            label: 'Juntar mesa',
            icon: Icons.merge_type,
            onPressed: onMerge,
          ),
          if (merged.isNotEmpty)
            _actionTile(
              label: 'Separar mesa',
              icon: Icons.call_split_rounded,
              onPressed: onSeparateShortcut,
            ),
          _actionTile(
            label: 'Transferir',
            icon: Icons.swap_horiz,
            onPressed: onTransfer,
          ),
          _actionTile(
            label: 'Trocar mesa',
            icon: Icons.grid_view_rounded,
            onPressed: onSwitchTable,
          ),
        ]),
        const SizedBox(height: 10),
        _actionGroup('Conta e pagamento', [
          if (status == 'open')
            _actionTile(
              label: 'Pedir conta',
              icon: Icons.request_quote_outlined,
              onPressed: onRequestBill,
            ),
          _actionTile(
            label: 'Ver conta',
            icon: Icons.receipt_long_outlined,
            onPressed: onViewBill,
          ),
          if (billId.isNotEmpty)
            _actionTile(
              label: 'Cobrar',
              icon: Icons.point_of_sale_rounded,
              primary: true,
              onPressed: () => onOpenCashier(billId),
            ),
        ]),
        if (merged.isNotEmpty) ...[
          const SizedBox(height: 12),
          PosCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.link_rounded,
                      size: 18,
                      color: PosColors.blue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Mesas juntadas (${merged.length})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Os pedidos destas mesas entram na conta da Mesa $targetLabel. Ao separar, escolha os itens que passam para a conta dessa mesa.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PosColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (final m in merged)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: PosColors.background,
                      borderRadius: PosRadii.smBorder,
                      border: Border.all(color: PosColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mesa ${jsonString(m, 'table_label')}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${jsonInt(m, 'order_count')} pedido${jsonInt(m, 'order_count') == 1 ? '' : 's'} próprio${jsonInt(m, 'order_count') == 1 ? '' : 's'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PosColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 36,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () => onSeparateMerged(m),
                            icon: const Icon(
                              Icons.call_split_rounded,
                              size: 16,
                            ),
                            label: const Text('Separar'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Ainda não há rodadas enviadas para esta mesa. Escolha produtos no menu e envie a primeira rodada.',
              style: TextStyle(color: PosColors.textSecondary),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: Text(
              'Rodadas enviadas (${orders.length})',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: PosColors.textSecondary,
              ),
            ),
          ),
          for (final o in orders) _orderTicketCard(o, sessionId, merged),
        ],
        if (submissionsSection != null) ...[
          const SizedBox(height: 12),
          submissionsSection!,
        ],
      ],
    );
  }

  Widget _actionGroup(String title, List<Widget> actions) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: PosColors.textSecondary,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, c) {
            const spacing = 8.0;
            final w = (c.maxWidth - spacing) / 2;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final a in actions) SizedBox(width: w, child: a),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _actionTile({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool primary = false,
  }) {
    const minSize = Size(0, 42);
    const padding = EdgeInsets.symmetric(horizontal: 8);
    const textStyle = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700);
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    return SizedBox(
      height: 42,
      child: primary
          ? FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: minSize,
                padding: padding,
                textStyle: textStyle,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: onPressed,
              child: child,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: minSize,
                padding: padding,
                textStyle: textStyle,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: onPressed,
              child: child,
            ),
    );
  }

  Widget _orderTicketCard(
    Map<String, dynamic> o,
    String sessionId,
    List<Map<String, dynamic>> merged,
  ) {
    final orderSessionId = jsonString(o, 'session_id');
    var mergedLabel = '';
    if (orderSessionId.isNotEmpty && orderSessionId != sessionId) {
      for (final m in merged) {
        if (jsonString(m, 'session_id') == orderSessionId) {
          mergedLabel = jsonString(m, 'table_label');
          break;
        }
      }
    }
    final items = jsonMapList(o['items']);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: PosColors.white,
        borderRadius: PosRadii.mdBorder,
        border: Border.all(color: PosColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: const BoxDecoration(
              color: PosColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
              border: Border(bottom: BorderSide(color: PosColors.border)),
            ),
            child: Row(
              children: [
                Text(
                  'Rodada ${jsonInt(o, 'round_number')}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  formatClock(o['created_at']),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PosColors.textMuted,
                  ),
                ),
                const Spacer(),
                if (mergedLabel.isNotEmpty)
                  PosStatusBadge(
                    label: 'Mesa $mergedLabel',
                    tone: PosBadgeTone.info,
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(10),
              child: Text(
                'Sem itens visíveis nesta rodada.',
                style: TextStyle(fontSize: 12, color: PosColors.textMuted),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                children: [
                  for (final it in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    decoration:
                                        jsonString(it, 'status') == 'cancelled'
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color:
                                        jsonString(it, 'status') == 'cancelled'
                                        ? PosColors.textMuted
                                        : PosColors.darkNavy,
                                  ),
                                ),
                                if (jsonMapList(it['modifiers']).isNotEmpty)
                                  Text(
                                    jsonMapList(it['modifiers'])
                                        .map(
                                          (m) => jsonString(
                                            m,
                                            'option_name_pt',
                                          ),
                                        )
                                        .join(', '),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: PosColors.textSecondary,
                                    ),
                                  ),
                                if (jsonString(it, 'notes').isNotEmpty)
                                  Text(
                                    'Nota: ${jsonString(it, 'notes')}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: PosColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                if (jsonStringList(it['allergens']).isNotEmpty)
                                  Text(
                                    'Alergénios: ${jsonStringList(it['allergens']).join(', ')}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: PosColors.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          PosStatusBadge(
                            label: statusLabel(jsonString(it, 'status')),
                            tone: toneForStatus(jsonString(it, 'status')),
                          ),
                          if (jsonString(it, 'status') != 'cancelled')
                            IconButton(
                              tooltip: 'Cancelar item',
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: const Icon(
                                Icons.cancel_outlined,
                                size: 18,
                                color: PosColors.error,
                              ),
                              onPressed: () => onCancelOrderItem(it, o),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Handheld thumb-friendly bottom dock with quick restart, live cart pill and
/// primary send action.
class WaiterPhoneBottomBar extends StatelessWidget {
  const WaiterPhoneBottomBar({
    super.key,
    required this.basketQty,
    required this.basketTotal,
    required this.basketStatus,
    required this.targetReady,
    required this.sessionOpen,
    required this.sending,
    required this.onNewOrder,
    required this.onOpenBasket,
    required this.onSend,
  });

  final int basketQty;
  final int basketTotal;
  final String? basketStatus;
  final bool targetReady;
  final bool sessionOpen;
  final bool sending;
  final VoidCallback onNewOrder;
  final VoidCallback onOpenBasket;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final failed = basketStatus == 'failed';
    final canSend = basketQty > 0 && targetReady && sessionOpen && !sending;
    return Container(
      decoration: const BoxDecoration(
        color: PosColors.white,
        border: Border(top: BorderSide(color: PosColors.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14102A43),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              Tooltip(
                message: 'Novo pedido',
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(54, 54),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: sending ? null : onNewOrder,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline_rounded, size: 20),
                        SizedBox(height: 1),
                        Text(
                          'Novo',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.centerLeft,
                      backgroundColor: basketQty > 0
                          ? const Color(0xFFF0F6FF)
                          : PosColors.white,
                      side: BorderSide(
                        color: failed
                            ? PosColors.error
                            : (basketQty > 0
                                  ? PosColors.blue
                                  : PosColors.border),
                        width: basketQty > 0 || failed ? 1.4 : 1,
                      ),
                    ),
                    onPressed: onOpenBasket,
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              Icons.shopping_basket_outlined,
                              size: 22,
                              color: failed
                                  ? PosColors.error
                                  : (basketQty > 0
                                        ? PosColors.blue
                                        : PosColors.darkNavy),
                            ),
                            if (basketQty > 0)
                              Positioned(
                                right: -7,
                                top: -6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: failed
                                        ? PosColors.error
                                        : PosColors.blue,
                                    borderRadius: PosRadii.pillBorder,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                  ),
                                  child: Text(
                                    '$basketQty',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: PosColors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                failed ? 'Envio não confirmado' : 'Carrinho',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: PosColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                basketQty == 0
                                    ? 'Vazio'
                                    : '$basketQty ${basketQty == 1 ? 'item' : 'itens'} · ${formatCents(basketTotal)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: failed
                                      ? PosColors.error
                                      : PosColors.darkNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.expand_less_rounded,
                          size: 20,
                          color: PosColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 54),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    backgroundColor: failed ? PosColors.error : PosColors.blue,
                  ),
                  onPressed: canSend ? onSend : null,
                  icon: sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: PosColors.white,
                          ),
                        )
                      : Icon(
                          failed ? Icons.refresh_rounded : Icons.send_rounded,
                          size: 18,
                        ),
                  label: Text(failed ? 'Repetir' : 'Enviar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WaiterSubmissionsCard extends StatelessWidget {
  const WaiterSubmissionsCard({
    super.key,
    required this.submissions,
    required this.onRetry,
    required this.onDismiss,
  });

  final List<Map<String, dynamic>> submissions;
  final ValueChanged<Map<String, dynamic>> onRetry;
  final ValueChanged<String> onDismiss;

  @override
  Widget build(BuildContext context) {
    if (submissions.isEmpty) return const SizedBox.shrink();
    final recent = submissions.take(8).toList();
    return PosCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.history_toggle_off_rounded,
                size: 17,
                color: PosColors.textSecondary,
              ),
              SizedBox(width: 6),
              Text(
                'Envios desta estação',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final s in recent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${jsonString(s, 'table_label').isEmpty ? (jsonString(s, 'type') == 'takeaway' ? 'Takeaway' : 'Mesa') : jsonString(s, 'table_label')} · ${jsonInt(s, 'item_count')} itens · ${formatCents(jsonInt(s, 'total_cents'))}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${shortId(jsonString(s, 'submission_id'))}${jsonString(s, 'error').isEmpty ? '' : ' · ${jsonString(s, 'error')}'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PosStatusBadge(
                    label: statusLabel(jsonString(s, 'status')),
                    tone: toneForStatus(jsonString(s, 'status')),
                  ),
                  if (jsonString(s, 'status') == 'failed')
                    TextButton(
                      onPressed: () => onRetry(s),
                      child: const Text('Repetir'),
                    ),
                  IconButton(
                    tooltip: 'Limpar registo',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => onDismiss(jsonString(s, 'submission_id')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
