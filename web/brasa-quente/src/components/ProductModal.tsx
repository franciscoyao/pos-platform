import { useEffect, useMemo, useState } from 'react';
import { ProductPhoto } from './ProductPhoto';
import type { CartItem, CartModifier } from '../lib/cart';
import { makeItemKey, modifierUnitCents } from '../lib/cart';
import { formatMoney } from '../lib/format';
import { useI18n } from '../lib/i18n';
import { localProductPhoto } from '../site';
import type { PublicProduct } from '../types';

interface ProductModalProps {
  product: PublicProduct;
  currency: string;
  initialModifiers?: CartModifier[];
  initialQuantity?: number;
  initialNotes?: string;
  confirmLabel?: string;
  orderable?: boolean;
  readOnlyLabel?: string;
  readOnlyNote?: string;
  onClose: () => void;
  onConfirm: (item: CartItem) => void;
}

function initialSelections(
  product: PublicProduct,
  modifiers: CartModifier[] | undefined,
): Record<string, string[]> {
  const out: Record<string, string[]> = {};
  for (const mod of modifiers ?? []) {
    out[mod.group_id] = [...(out[mod.group_id] ?? []), mod.option_id];
  }
  return out;
}

export function ProductModal({
  product,
  currency,
  initialModifiers,
  initialQuantity = 1,
  initialNotes = '',
  confirmLabel,
  orderable = true,
  readOnlyLabel,
  readOnlyNote,
  onClose,
  onConfirm,
}: ProductModalProps) {
  const { t, lang, pick } = useI18n();
  const [selections, setSelections] = useState<Record<string, string[]>>(() =>
    initialSelections(product, initialModifiers),
  );
  const [quantity, setQuantity] = useState(Math.max(1, initialQuantity));
  const [notes, setNotes] = useState(initialNotes);
  const [error, setError] = useState('');

  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (event.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  const groups = useMemo(
    () =>
      [...(product.modifier_groups ?? [])].sort((a, b) => a.sort_order - b.sort_order),
    [product.modifier_groups],
  );

  const selectedModifiers = useMemo<CartModifier[]>(() => {
    const out: CartModifier[] = [];
    for (const group of groups) {
      const chosen = selections[group.id] ?? [];
      for (const option of group.options) {
        if (chosen.includes(option.id)) {
          out.push({
            group_id: group.id,
            option_id: option.id,
            name_pt: option.name_pt,
            name_en: option.name_en,
            price_adjustment_cents: option.price_adjustment_cents,
          });
        }
      }
    }
    return out;
  }, [groups, selections]);

  const unitCents = modifierUnitCents({
    base_price_cents: product.price_cents,
    modifiers: selectedModifiers,
  });

  function toggleOption(groupId: string, optionId: string, maxSelections: number) {
    setError('');
    setSelections((prev) => {
      const current = prev[groupId] ?? [];
      const isSelected = current.includes(optionId);
      if (maxSelections === 1) {
        return { ...prev, [groupId]: isSelected ? [] : [optionId] };
      }
      if (isSelected) {
        return { ...prev, [groupId]: current.filter((id) => id !== optionId) };
      }
      if (maxSelections > 0 && current.length >= maxSelections) {
        return prev;
      }
      return { ...prev, [groupId]: [...current, optionId] };
    });
  }

  function validate(): boolean {
    for (const group of groups) {
      const count = (selections[group.id] ?? []).length;
      const min = group.min_selections;
      if ((group.required || count > 0) && count < min) {
        setError(`${pick(group.name_pt, group.name_en)}: ${t('chooseAtLeast')} ${min}`);
        return false;
      }
      if (group.max_selections > 0 && count > group.max_selections) {
        setError(`${pick(group.name_pt, group.name_en)}: ${t('maxGroup')}`);
        return false;
      }
    }
    return true;
  }

  function confirm() {
    if (!orderable || !validate()) return;
    const modifierIds = selectedModifiers.map((m) => m.option_id);
    const trimmedNotes = notes.trim().slice(0, 200);
    onConfirm({
      key: makeItemKey(product.id, modifierIds, trimmedNotes),
      product_id: product.id,
      name_pt: product.name_pt,
      name_en: product.name_en,
      base_price_cents: product.price_cents,
      vat_rate_bps: product.vat_rate_bps,
      station: product.station,
      quantity,
      notes: trimmedNotes,
      allergens: product.allergens ?? [],
      modifiers: selectedModifiers,
    });
  }

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-[#171513]/55 p-0 backdrop-blur-sm sm:items-center sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-label={pick(product.name_pt, product.name_en)}
    >
      <button
        type="button"
        className="absolute inset-0 h-full w-full cursor-default"
        aria-label={t('close')}
        onClick={onClose}
      />
      <div className="relative flex max-h-[92vh] w-full max-w-2xl flex-col overflow-hidden rounded-t-[1.75rem] border border-[#E9DFD1] bg-[#FFFDF9] shadow-2xl sm:rounded-[1.75rem]">
        <div className="flex items-start justify-between gap-3 border-b border-[#E9DFD1] px-5 pb-4 pt-5">
          <div className="min-w-0">
            <h2 className="font-display text-2xl leading-tight text-[#1B1714] sm:text-[1.7rem]">
              {pick(product.name_pt, product.name_en)}
            </h2>
            <p className="mt-1 text-sm font-semibold text-[#8A5A20]">
              {formatMoney(product.price_cents, currency, lang)}
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="shrink-0 rounded-full border border-[#E2D5C4] bg-white px-3.5 py-1.5 text-sm font-semibold text-[#6B5B4B] transition hover:bg-[#F8F0E3]"
          >
            {t('close')}
          </button>
        </div>

        <div className="flex-1 space-y-5 overflow-y-auto px-5 py-5">
          {!orderable ? (
            <p className="rounded-xl border border-[#E9DFD1] bg-[#F8F0E3] px-3.5 py-2.5 text-xs leading-relaxed text-[#8A5A20]">
              {readOnlyNote ?? t('dineInOrderNote')}
            </p>
          ) : null}

          {product.has_photo || localProductPhoto(product.name_pt, product.name_en) ? (
            <ProductPhoto
              product={product}
              size="full"
              className="aspect-[16/9] w-full rounded-2xl"
            />
          ) : null}

          {pick(product.description_pt, product.description_en) ? (
            <p className="text-sm leading-relaxed text-[#5F4F3F]">
              {pick(product.description_pt, product.description_en)}
            </p>
          ) : null}

          {product.allergens?.length ? (
            <p className="text-xs leading-relaxed text-[#9A8875]">
              <span className="font-semibold text-[#6B5B4B]">{t('allergens')}: </span>
              {product.allergens.join(', ')}
            </p>
          ) : null}

          {groups.map((group) => {
            const chosen = selections[group.id] ?? [];
            const min = group.min_selections;
            const single = group.max_selections === 1;
            return (
              <fieldset
                key={group.id}
                className="rounded-2xl border border-[#E9DFD1] bg-white p-4"
              >
                <legend className="px-1.5 text-sm font-bold text-[#1B1714]">
                  {pick(group.name_pt, group.name_en)}
                  {group.required ? (
                    <span className="ml-2 rounded-full bg-[#F8F0E3] px-2 py-0.5 text-[10px] font-bold uppercase tracking-wide text-[#B45309]">
                      {t('required')}
                    </span>
                  ) : null}
                </legend>
                <p className="mb-2.5 text-xs text-[#9A8875]">
                  {group.max_selections > 1
                    ? `${t('chooseUpTo')} ${group.max_selections}`
                    : min > 0
                      ? `${t('chooseAtLeast')} ${min}`
                      : pick('Escolha uma opção', 'Choose an option')}
                </p>
                <div className="space-y-1.5">
                  {group.options.map((option) => {
                    const checked = chosen.includes(option.id);
                    const atMax =
                      !single &&
                      !checked &&
                      group.max_selections > 0 &&
                      chosen.length >= group.max_selections;
                    return (
                      <label
                        key={option.id}
                        className={`flex cursor-pointer items-center justify-between gap-3 rounded-xl border px-3 py-2.5 text-sm transition ${
                          checked
                            ? 'border-[#E8B98B] bg-[#FFF4E8]'
                            : 'border-[#F1E7DA] hover:bg-[#FAF4EA]'
                        } ${atMax ? 'cursor-not-allowed opacity-50' : ''}`}
                      >
                        <span className="flex items-center gap-2.5">
                          <input
                            type="checkbox"
                            checked={checked}
                            disabled={atMax}
                            onChange={() =>
                              toggleOption(group.id, option.id, group.max_selections)
                            }
                            className="h-4 w-4 accent-[#C1121F]"
                          />
                          <span className="text-[#1B1714]">
                            {pick(option.name_pt, option.name_en)}
                          </span>
                        </span>
                        {option.price_adjustment_cents !== 0 ? (
                          <span className="shrink-0 text-xs font-semibold text-[#8A5A20]">
                            +{formatMoney(option.price_adjustment_cents, currency, lang)}
                          </span>
                        ) : null}
                      </label>
                    );
                  })}
                </div>
              </fieldset>
            );
          })}

          <div>
            <label
              className="mb-1.5 block text-sm font-semibold text-[#1B1714]"
              htmlFor="item-notes"
            >
              {t('notes')}
            </label>
            <textarea
              id="item-notes"
              value={notes}
              onChange={(event) => setNotes(event.target.value)}
              maxLength={200}
              rows={2}
              placeholder={t('notesPlaceholder')}
              className="w-full rounded-xl border border-[#DCCDB9] bg-white px-3 py-2 text-sm text-[#1B1714] placeholder:text-[#9A8875]"
            />
          </div>

          {error ? (
            <p
              className="rounded-xl border border-[#FECACA] bg-[#FEF2F2] px-3 py-2 text-sm text-[#B91C1C]"
              role="alert"
            >
              {error}
            </p>
          ) : null}
        </div>

        <div className="border-t border-[#E9DFD1] bg-[#FFFDF9] px-5 py-4">
          <div className="flex items-center justify-between gap-3">
            {orderable ? (
              <div className="flex items-center gap-2">
                <span className="text-sm font-medium text-[#6B5B4B]">{t('quantity')}</span>
                <button
                  type="button"
                  aria-label="Decrease quantity"
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  className="h-9 w-9 rounded-full border border-[#DCCDB9] text-lg font-semibold text-[#1B1714] transition hover:bg-[#F8F0E3]"
                >
                  −
                </button>
                <span
                  data-testid="modal-quantity"
                  className="w-6 text-center text-sm font-semibold text-[#1B1714]"
                >
                  {quantity}
                </span>
                <button
                  type="button"
                  aria-label="Increase quantity"
                  onClick={() => setQuantity((q) => Math.min(99, q + 1))}
                  className="h-9 w-9 rounded-full border border-[#DCCDB9] text-lg font-semibold text-[#1B1714] transition hover:bg-[#F8F0E3]"
                >
                  +
                </button>
              </div>
            ) : (
              <span className="text-xs font-medium text-[#8A5A20]">
                {pick('Pré-visualização', 'Preview')}
              </span>
            )}
            <button
              type="button"
              onClick={confirm}
              disabled={!product.available || !orderable}
              className="inline-flex min-h-11 flex-1 items-center justify-center rounded-full bg-[#C1121F] px-5 text-sm font-semibold text-white transition hover:bg-[#8F0E18] disabled:cursor-not-allowed disabled:bg-[#E5D9C9] disabled:text-[#9A8875] sm:flex-none"
            >
              {!product.available
                ? t('soldOut')
                : !orderable
                  ? (readOnlyLabel ?? pick('Encomende na mesa', 'Order at table'))
                  : `${confirmLabel ?? t('addToCart')} · ${formatMoney(unitCents * quantity, currency, lang)}`}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
