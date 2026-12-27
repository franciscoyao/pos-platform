import 'package:material_ui/material_ui.dart';
import 'package:pos_core/pos_core.dart';

import '../ops_helpers.dart';
import '../ops_session.dart';
import 'waiter_models.dart';

/// Fast numeric keypad sheet so waiters can open or jump to any table
/// with one hand without wrestling with a QWERTY keyboard.
Future<String?> showTableKeypadSheet(
  BuildContext context, {
  required List<Map<String, dynamic>> tables,
  String initial = '',
}) async {
  var value = initial.trim();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final key = tableLookupKey(value);
        Map<String, dynamic>? match;
        if (key.isNotEmpty) {
          for (final t in tables) {
            final label = jsonString(t, 'label');
            if (tableLookupKey(label) == key ||
                label.trim().toLowerCase() == value.trim().toLowerCase()) {
              match = t;
              break;
            }
          }
        }
        final matchStatus = match == null ? '' : jsonString(match, 'status');
        final matchDisabled = match != null && jsonBool(match, 'disabled');
        final matchMerged =
            matchStatus == 'merged' &&
            jsonString(match!, 'merged_into_session_id').isNotEmpty;
        final matchMergedLabel = match == null
            ? ''
            : jsonString(match, 'merged_into_table_label');
        final matchTotal = match == null ? 0 : jsonInt(match, 'bill_total_cents');
        final matchCap = match == null ? 0 : jsonInt(match, 'capacity');

        void press(String ch) {
          if (value.length >= 8) return;
          setLocal(() => value += ch);
        }

        void backspace() {
          if (value.isEmpty) return;
          setLocal(() => value = value.substring(0, value.length - 1));
        }

        String previewText() {
          if (value.isEmpty) return 'Introduza o número da mesa';
          if (match == null) return 'Mesa "$value" não encontrada';
          final label = jsonString(match, 'label');
          if (matchDisabled) return 'Mesa $label · Desativada';
          if (matchMerged) {
            return matchMergedLabel.isEmpty
                ? 'Mesa $label · Juntada'
                : 'Mesa $label · Juntada → Mesa $matchMergedLabel';
          }
          if (matchStatus == 'free') {
            return matchCap > 0
                ? 'Mesa $label · Livre ($matchCap lug.)'
                : 'Mesa $label · Livre';
          }
          final extra = matchTotal > 0 ? ' · ${formatCents(matchTotal)}' : '';
          return 'Mesa $label · ${statusLabel(matchStatus)}$extra';
        }

        Color previewColor() {
          if (value.isEmpty) return PosColors.textMuted;
          if (match == null || matchDisabled) return PosColors.error;
          return tableAccentColor(match);
        }

        final ctaLabel = match == null || matchDisabled
            ? 'Entrar'
            : (matchStatus == 'free'
                  ? 'Abrir Mesa ${jsonString(match, 'label')}'
                  : (matchMerged && matchMergedLabel.isNotEmpty
                        ? 'Ir para Mesa $matchMergedLabel'
                        : 'Abrir conta · Mesa ${jsonString(match, 'label')}'));

        Widget digitKey(String digit) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Material(
              color: PosColors.background,
              borderRadius: PosRadii.mdBorder,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => press(digit),
                child: SizedBox(
                  height: 54,
                  child: Center(
                    child: Text(
                      digit,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: PosColors.darkNavy,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        Widget actionKey({
          required IconData icon,
          required VoidCallback onTap,
          VoidCallback? onLongPress,
          required String tooltip,
          Color color = PosColors.darkNavy,
        }) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Tooltip(
              message: tooltip,
              child: Material(
                color: PosColors.background,
                borderRadius: PosRadii.mdBorder,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  onLongPress: onLongPress,
                  child: SizedBox(
                    height: 54,
                    child: Center(child: Icon(icon, size: 22, color: color)),
                  ),
                ),
              ),
            ),
          ),
        );

        return Container(
          decoration: const BoxDecoration(
            color: PosColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PosColors.border,
                    borderRadius: PosRadii.pillBorder,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ir para mesa',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: PosColors.darkNavy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: PosColors.background,
                  borderRadius: PosRadii.lgBorder,
                  border: Border.all(
                    color: value.isEmpty ? PosColors.border : previewColor(),
                    width: value.isEmpty ? 1 : 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      value.isEmpty ? '—' : value,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: value.isEmpty
                            ? PosColors.textMuted
                            : PosColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (match != null && !matchDisabled)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: previewColor(),
                              shape: BoxShape.circle,
                            ),
                          ),
                        Flexible(
                          child: Text(
                            previewText(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: previewColor(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [digitKey('1'), digitKey('2'), digitKey('3')]),
              Row(children: [digitKey('4'), digitKey('5'), digitKey('6')]),
              Row(children: [digitKey('7'), digitKey('8'), digitKey('9')]),
              Row(
                children: [
                  actionKey(
                    icon: Icons.clear_rounded,
                    tooltip: 'Limpar',
                    color: PosColors.textSecondary,
                    onTap: () => setLocal(() => value = ''),
                  ),
                  digitKey('0'),
                  actionKey(
                    icon: Icons.backspace_outlined,
                    tooltip: 'Apagar',
                    onTap: backspace,
                    onLongPress: () => setLocal(() => value = ''),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: value.isEmpty || matchDisabled
                      ? null
                      : () => Navigator.pop(ctx, value),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(ctaLabel),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Modern modifier customizer with single-select cards, multi-select counters,
/// course chips, quick kitchen note chips and sticky quantity + total bar.
Future<BasketItem?> showProductModifierSheet(
  BuildContext context, {
  required Map<String, dynamic> product,
  required List<Map<String, dynamic>> groups,
}) async {
  final productId = jsonString(product, 'id');
  final productName = jsonString(product, 'name_pt');
  final description = jsonString(product, 'description_pt');
  final basePrice = jsonInt(product, 'price_cents');
  final station = jsonString(product, 'station', 'kitchen');
  final allergens = jsonStringList(product['allergens']);

  final selected = <String, Set<String>>{};
  var qty = 1;
  var course = '';
  final notes = TextEditingController();
  String? error;

  int modsTotal() {
    var total = 0;
    for (final g in groups) {
      final gid = jsonString(g, 'id');
      for (final o in jsonMapList(g['options'])) {
        if (selected[gid]?.contains(o['id']) ?? false) {
          total += jsonInt(o, 'price_adjustment_cents');
        }
      }
    }
    return total;
  }

  int minRequired(Map<String, dynamic> g) {
    final min = jsonInt(g, 'min_selections');
    return jsonBool(g, 'required') ? (min < 1 ? 1 : min) : min;
  }

  BasketItem? validateAndBuild(StateSetter setLocal) {
    final optionIds = <String>[];
    final optionNames = <String>[];
    for (final g in groups) {
      final gid = jsonString(g, 'id');
      final chosen = selected[gid] ?? <String>{};
      final minSel = minRequired(g);
      if (chosen.length < minSel) {
        setLocal(
          () => error =
              'Escolha pelo menos $minSel opção(ões) em ${jsonString(g, 'name_pt')}.',
        );
        return null;
      }
      for (final o in jsonMapList(g['options'])) {
        if (chosen.contains(o['id'])) {
          optionIds.add(jsonString(o, 'id'));
          optionNames.add(
            '${jsonString(g, 'name_pt')}: ${jsonString(o, 'name_pt')}',
          );
        }
      }
    }
    return BasketItem(
      productId: productId,
      name: productName,
      station: station,
      unitBaseCents: basePrice,
      modifiersCents: modsTotal(),
      quantity: qty,
      course: course,
      notes: notes.text.trim(),
      optionIds: optionIds,
      modifierNames: optionNames,
    );
  }

  Widget buildBody(StateSetter setLocal) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (error != null) ...[
          PosErrorMessage(message: error!),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PosStatusBadge(
              label: shortStationLabel(station),
              tone: station == 'bar'
                  ? PosBadgeTone.warning
                  : PosBadgeTone.info,
            ),
            Text(
              'Base ${formatCents(basePrice)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PosColors.textSecondary,
              ),
            ),
            if (allergens.isNotEmpty)
              PosStatusBadge(
                label: 'Alerg: ${allergens.join(', ')}',
                tone: PosBadgeTone.error,
              ),
          ],
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: PosColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (final g in groups) ...[
          Builder(
            builder: (_) {
              final gid = jsonString(g, 'id');
              final maxSel = jsonInt(g, 'max_selections', 1);
              final minSel = minRequired(g);
              final isSingle = maxSel == 1;
              final chosen = selected[gid] ?? const <String>{};
              final satisfied = chosen.length >= minSel;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          jsonString(g, 'name_pt'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: PosColors.darkNavy,
                          ),
                        ),
                      ),
                      if (minSel > 0)
                        PosStatusBadge(
                          label: satisfied
                              ? 'OK'
                              : (isSingle
                                    ? 'Obrigatório'
                                    : '${chosen.length}/$minSel obrig.'),
                          tone: satisfied
                              ? PosBadgeTone.success
                              : PosBadgeTone.warning,
                        )
                      else
                        Text(
                          isSingle ? 'Opcional · 1' : '${chosen.length}/$maxSel',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: PosColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final o in jsonMapList(g['options']))
                        Builder(
                          builder: (_) {
                            final oid = jsonString(o, 'id');
                            final adj = jsonInt(o, 'price_adjustment_cents');
                            final active = chosen.contains(oid);
                            return InkWell(
                              borderRadius: PosRadii.mdBorder,
                              onTap: () {
                                final set = selected.putIfAbsent(
                                  gid,
                                  () => <String>{},
                                );
                                if (active) {
                                  set.remove(oid);
                                  setLocal(() => error = null);
                                } else if (isSingle) {
                                  set
                                    ..clear()
                                    ..add(oid);
                                  setLocal(() => error = null);
                                } else if (set.length < maxSel) {
                                  set.add(oid);
                                  setLocal(() => error = null);
                                } else {
                                  setLocal(
                                    () => error =
                                        'Máximo de $maxSel opções em ${jsonString(g, 'name_pt')}.',
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? PosColors.blue.withValues(alpha: 0.1)
                                      : PosColors.white,
                                  borderRadius: PosRadii.mdBorder,
                                  border: Border.all(
                                    color: active
                                        ? PosColors.blue
                                        : PosColors.border,
                                    width: active ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isSingle
                                          ? (active
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_unchecked)
                                          : (active
                                                ? Icons.check_box_rounded
                                                : Icons
                                                      .check_box_outline_blank_rounded),
                                      size: 18,
                                      color: active
                                          ? PosColors.blue
                                          : PosColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        jsonString(o, 'name_pt'),
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: PosColors.darkNavy,
                                        ),
                                      ),
                                    ),
                                    if (adj > 0) ...[
                                      const SizedBox(width: 6),
                                      Text(
                                        '+${formatCents(adj)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: PosColors.blue,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              );
            },
          ),
        ],
        const Text(
          'Fase da refeição',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: PosColors.darkNavy,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in kCourseOptions)
              ChoiceChip(
                label: Text(c.$2),
                selected: course == c.$1,
                visualDensity: const VisualDensity(
                  horizontal: -2,
                  vertical: -2,
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected: (_) => setLocal(() => course = c.$1),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'Notas rápidas para cozinha/bar',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: PosColors.darkNavy,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final n in kQuickOrderNotes)
              FilterChip(
                label: Text(n),
                selected: hasQuickNote(notes.text, n),
                visualDensity: const VisualDensity(
                  horizontal: -2,
                  vertical: -3,
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setLocal(() => toggleQuickNote(notes, n)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: notes,
          onChanged: (_) => setLocal(() {}),
          decoration: const InputDecoration(
            hintText: 'Outra nota (ex.: alergia a frutos secos)',
            isDense: true,
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget buildFooter(BuildContext ctx, StateSetter setLocal) {
    final total = (basePrice + modsTotal()) * qty;
    return Row(
      children: [
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: PosColors.background,
            borderRadius: PosRadii.mdBorder,
            border: Border.all(color: PosColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Diminuir',
                onPressed: qty > 1 ? () => setLocal(() => qty--) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$qty',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PosColors.darkNavy,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar',
                onPressed: qty < 99 ? () => setLocal(() => qty++) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                final item = validateAndBuild(setLocal);
                if (item != null) Navigator.pop(ctx, item);
              },
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
              label: Text(
                'Adicionar · ${formatCents(total)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }

  final phone = MediaQuery.sizeOf(context).width < 700;
  final result = phone
      ? await showModalBottomSheet<BasketItem>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setLocal) {
              final viewInsets = MediaQuery.viewInsetsOf(ctx).bottom;
              final screenH = MediaQuery.sizeOf(ctx).height;
              final sheetH = (screenH - viewInsets - 16).clamp(
                340.0,
                screenH * 0.92,
              );
              return Padding(
                padding: EdgeInsets.only(bottom: viewInsets),
                child: Container(
                  height: sheetH,
                  decoration: const BoxDecoration(
                    color: PosColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: PosColors.border,
                            borderRadius: PosRadii.pillBorder,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 6, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                productName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: PosColors.darkNavy,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Fechar',
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: buildBody(setLocal),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        decoration: const BoxDecoration(
                          color: PosColors.white,
                          border: Border(
                            top: BorderSide(color: PosColors.border),
                          ),
                        ),
                        child: buildFooter(ctx, setLocal),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      : await showDialog<BasketItem>(
          context: context,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Row(
                children: [
                  Expanded(child: Text(productName)),
                  IconButton(
                    tooltip: 'Fechar',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              content: SizedBox(
                width: 520,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.62,
                  ),
                  child: SingleChildScrollView(child: buildBody(setLocal)),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              actions: [
                SizedBox(width: 520, child: buildFooter(ctx, setLocal)),
              ],
            ),
          ),
        );
  notes.dispose();
  return result;
}

/// Quick editor for a basket line item so waiters can attach notes or change
/// the meal course without deleting and re-adding the product.
Future<bool> showBasketItemEditSheet(
  BuildContext context, {
  required BasketItem item,
}) async {
  var qty = item.quantity;
  var course = item.course;
  final notes = TextEditingController(text: item.notes);

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final viewInsets = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets),
          child: Container(
            decoration: const BoxDecoration(
              color: PosColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: PosColors.border,
                        borderRadius: PosRadii.pillBorder,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: PosColors.darkNavy,
                          ),
                        ),
                      ),
                      Text(
                        formatCents(item.unitCents * qty),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: PosColors.blue,
                        ),
                      ),
                    ],
                  ),
                  if (item.modifierNames.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.modifierNames.join(', '),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PosColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Quantidade',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: PosColors.darkNavy,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          color: PosColors.background,
                          borderRadius: PosRadii.mdBorder,
                          border: Border.all(color: PosColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: qty > 1
                                  ? () => setLocal(() => qty--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            SizedBox(
                              width: 28,
                              child: Text(
                                '$qty',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: qty < 99
                                  ? () => setLocal(() => qty++)
                                  : null,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Fase da refeição',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: PosColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in kCourseOptions)
                        ChoiceChip(
                          label: Text(c.$2),
                          selected: course == c.$1,
                          visualDensity: const VisualDensity(
                            horizontal: -2,
                            vertical: -2,
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          onSelected: (_) => setLocal(() => course = c.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Notas rápidas',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: PosColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final n in kQuickOrderNotes)
                        FilterChip(
                          label: Text(n),
                          selected: hasQuickNote(notes.text, n),
                          visualDensity: const VisualDensity(
                            horizontal: -2,
                            vertical: -3,
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          labelStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setLocal(() => toggleQuickNote(notes, n)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notes,
                    onChanged: (_) => setLocal(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Notas (ex.: sem cebola, alergia)',
                      isDense: true,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Guardar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  if (saved == true) {
    item.quantity = qty;
    item.course = course;
    item.notes = notes.text.trim();
  }
  notes.dispose();
  return saved == true;
}

Future<void> showWaiterQuickNavSheet(
  BuildContext context, {
  required int currentSection,
  required bool sending,
  required String tableLabel,
  required bool hasMergedSessions,
  required VoidCallback onNewOrder,
  required VoidCallback onSeparate,
  required ValueChanged<int> onSelectSection,
  required VoidCallback onOpenSettings,
}) async {
  const sections = [
    (0, 'Mesas', Icons.table_restaurant_outlined),
    (1, 'Contas', Icons.receipt_long_outlined),
    (2, 'Histórico', Icons.history_rounded),
    (3, 'Turno / Caixa', Icons.point_of_sale_outlined),
    (4, 'Takeaway online', Icons.delivery_dining_outlined),
  ];
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Material(
      color: PosColors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: PosColors.border,
                  borderRadius: PosRadii.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Menu rápido',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PosColors.darkNavy,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: sending
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        onNewOrder();
                      },
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: const Text('Novo pedido'),
              ),
            ),
            if (hasMergedSessions) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onSeparate();
                  },
                  icon: const Icon(Icons.call_split_rounded, size: 18),
                  label: Text(
                    tableLabel.isEmpty
                        ? 'Separar mesa por itens'
                        : 'Separar Mesa $tableLabel por itens',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            for (final s in sections) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: currentSection == s.$1
                      ? PosColors.blue.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: PosRadii.mdBorder,
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: Icon(
                      s.$3,
                      size: 21,
                      color: currentSection == s.$1
                          ? PosColors.blue
                          : PosColors.textSecondary,
                    ),
                    title: Text(
                      s.$2,
                      style: TextStyle(
                        fontWeight: currentSection == s.$1
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: currentSection == s.$1
                            ? PosColors.blue
                            : PosColors.darkNavy,
                      ),
                    ),
                    trailing: currentSection == s.$1
                        ? const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: PosColors.blue,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelectSection(s.$1);
                    },
                  ),
                ),
              ),
            ],
            const Divider(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              dense: true,
              leading: const Icon(
                Icons.settings_outlined,
                size: 21,
                color: PosColors.textSecondary,
              ),
              title: const Text(
                'Ajustes',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Restaurante, utilizador e ligação',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () {
                Navigator.pop(ctx);
                onOpenSettings();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showWaiterSettingsSheet(
  BuildContext context, {
  required OpsSession session,
  required ApiConnectionMonitor monitor,
  required String currentRestaurantId,
  required Future<void> Function() onRefresh,
  VoidCallback? onLogout,
  VoidCallback? onOpenPrinterSettings,
}) async {
  final user = session.user ?? const <String, dynamic>{};
  final name = jsonString(user, 'name');
  final email = jsonString(user, 'email');
  final role = waiterRoleLabel(session.roleFor(currentRestaurantId));
  final restaurants = [
    for (final r in session.restaurants)
      if (session.roleFor(jsonString(r, 'id')).isNotEmpty) r,
  ];
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Material(
      color: PosColors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: PosColors.border,
                  borderRadius: PosRadii.pillBorder,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajustes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PosColors.darkNavy,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: PosColors.background,
                borderRadius: PosRadii.lgBorder,
                border: Border.all(color: PosColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: PosColors.blue.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: PosColors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'Utilizador' : name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: PosColors.darkNavy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [role, if (email.isNotEmpty) email].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: PosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Restaurante',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: PosColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            for (final r in restaurants)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Material(
                  color: jsonString(r, 'id') == currentRestaurantId
                      ? PosColors.blue.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: PosRadii.mdBorder,
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: Icon(
                      Icons.storefront_outlined,
                      size: 21,
                      color: jsonString(r, 'id') == currentRestaurantId
                          ? PosColors.blue
                          : PosColors.textSecondary,
                    ),
                    title: Text(
                      jsonString(r, 'name'),
                      style: TextStyle(
                        fontWeight: jsonString(r, 'id') == currentRestaurantId
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: jsonString(r, 'id') == currentRestaurantId
                            ? PosColors.blue
                            : PosColors.darkNavy,
                      ),
                    ),
                    subtitle: Text(
                      waiterRoleLabel(
                        session.roleFor(jsonString(r, 'id')),
                      ),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: jsonString(r, 'id') == currentRestaurantId
                        ? const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: PosColors.blue,
                          )
                        : null,
                    onTap: jsonString(r, 'id') == currentRestaurantId
                        ? null
                        : () async {
                            final id = jsonString(r, 'id');
                            Navigator.pop(ctx);
                            await session.selectRestaurant(id);
                            if (!context.mounted) return;
                            showSnack(
                              context,
                              'Restaurante alterado para ${jsonString(r, 'name')}.',
                            );
                          },
                  ),
                ),
              ),
            const Divider(height: 16),
            ListenableBuilder(
              listenable: monitor,
              builder: (context, _) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                dense: true,
                leading: const Icon(
                  Icons.wifi_rounded,
                  size: 21,
                  color: PosColors.textSecondary,
                ),
                title: Text(
                  'Ligação · ${PosConnectionIndicator.labelFor(monitor.status)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  PosConnectionIndicator.descriptionFor(monitor.status),
                  style: const TextStyle(fontSize: 11.5),
                ),
                trailing: TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await onRefresh();
                    if (!context.mounted) return;
                    showSnack(context, 'Dados atualizados.');
                  },
                  child: const Text('Atualizar'),
                ),
              ),
            ),
            if (onOpenPrinterSettings != null) ...[
              const Divider(height: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                dense: true,
                leading: const Icon(
                  Icons.print_outlined,
                  size: 21,
                  color: PosColors.textSecondary,
                ),
                title: const Text(
                  'Impressora',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Configurar impressora Bluetooth, LAN ou USB',
                  style: TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: PosColors.textSecondary,
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  onOpenPrinterSettings();
                },
              ),
            ],
            if (onLogout != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PosColors.error,
                    side: const BorderSide(color: PosColors.error),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final ok = await confirmDialog(
                      context,
                      title: 'Terminar sessão',
                      message: 'Quer sair da conta neste dispositivo?',
                      confirmLabel: 'Sair',
                      destructive: true,
                    );
                    if (ok) onLogout();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Terminar sessão'),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

Future<List<String>?> showSeparateTableDialog(
  BuildContext context, {
  required String sourceSessionId,
  required String sourceLabel,
  required String targetLabel,
  required Map<String, dynamic> targetSession,
}) {
  final targetId = jsonString(targetSession, 'id');
  final bill = targetSession['bill'] == null
      ? null
      : jsonMap(targetSession['bill']);
  final billItems = bill == null
      ? <Map<String, dynamic>>[]
      : jsonMapList(bill['items']);
  final orderSession = <String, String>{};
  final orderTableLabel = <String, String>{};
  for (final o in jsonMapList(targetSession['orders'])) {
    final orderId = jsonString(o, 'id');
    final sessionId = jsonString(o, 'session_id');
    orderSession[orderId] = sessionId;
    if (sessionId == targetId) {
      orderTableLabel[orderId] = targetLabel;
    } else {
      var mergedLabel = '';
      for (final m in jsonMapList(targetSession['merged_sessions'])) {
        if (jsonString(m, 'session_id') == sessionId) {
          mergedLabel = jsonString(m, 'table_label');
          break;
        }
      }
      orderTableLabel[orderId] = mergedLabel;
    }
  }
  final selected = <String>{
    for (final it in billItems)
      if (orderSession[jsonString(it, 'order_id')] == sourceSessionId &&
          jsonString(it, 'id').isNotEmpty)
        jsonString(it, 'id'),
  };
  return showDialog<List<String>?>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final selectedTotal = billItems
            .where((it) => selected.contains(jsonString(it, 'id')))
            .fold<int>(0, (sum, it) => sum + jsonInt(it, 'line_total_cents'));
        final allSelected =
            billItems.isNotEmpty && selected.length == billItems.length;
        return AlertDialog(
          title: Text('Separar Mesa $sourceLabel'),
          content: SizedBox(
            width: 460,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.56,
              ),
              child: billItems.isEmpty
                  ? Text(
                      'A Mesa $sourceLabel não tem itens na conta. A mesa será separada da Mesa $targetLabel sem itens.',
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Escolha os itens que passam para a conta da Mesa $sourceLabel. Os restantes ficam na Mesa $targetLabel.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: PosColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: PosColors.background,
                            borderRadius: PosRadii.smBorder,
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              Text(
                                '${selected.length} de ${billItems.length} itens · ${formatCents(selectedTotal)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: PosColors.darkNavy,
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  textStyle: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onPressed: () => setLocal(() {
                                  if (allSelected) {
                                    selected.clear();
                                  } else {
                                    selected.addAll([
                                      for (final it in billItems)
                                        if (jsonString(it, 'id').isNotEmpty)
                                          jsonString(it, 'id'),
                                    ]);
                                  }
                                }),
                                child: Text(
                                  allSelected ? 'Limpar' : 'Selecionar todos',
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 4, bottom: 2),
                            child: Text(
                              'Nenhum item selecionado: a mesa fica separada sem itens.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: PosColors.textSecondary,
                              ),
                            ),
                          ),
                        const SizedBox(height: 4),
                        const Divider(height: 1),
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: billItems.length,
                            itemBuilder: (_, index) {
                              final it = billItems[index];
                              final itemId = jsonString(it, 'id');
                              final checked = selected.contains(itemId);
                              final origin =
                                  orderTableLabel[jsonString(it, 'order_id')] ??
                                  '';
                              final modifiers = jsonString(
                                it,
                                'modifiers_text',
                              );
                              void toggle() => setLocal(() {
                                if (checked) {
                                  selected.remove(itemId);
                                } else if (itemId.isNotEmpty) {
                                  selected.add(itemId);
                                }
                              });
                              return InkWell(
                                onTap: itemId.isEmpty ? null : toggle,
                                child: Container(
                                  color: checked
                                      ? PosColors.blue.withValues(alpha: 0.05)
                                      : Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 2,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Checkbox(
                                        value: checked,
                                        onChanged: itemId.isEmpty
                                            ? null
                                            : (_) => toggle(),
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${jsonInt(it, 'quantity')}× ${jsonString(it, 'name_pt')}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: PosColors.darkNavy,
                                              ),
                                            ),
                                            if (modifiers.isNotEmpty)
                                              Text(
                                                modifiers,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      PosColors.textSecondary,
                                                ),
                                              ),
                                            if (origin.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 2,
                                                ),
                                                child: Text(
                                                  'Mesa $origin',
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: PosColors.blue,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        formatCents(
                                          jsonInt(it, 'line_total_cents'),
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: PosColors.darkNavy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected.toList()),
              child: const Text('Separar mesa'),
            ),
          ],
        );
      },
    ),
  );
}
