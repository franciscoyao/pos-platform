import { useMemo } from 'react';
import { formatMoney } from '../lib/format';
import { useI18n } from '../lib/i18n';
import type { MenuCategory, PublicMenu, PublicProduct } from '../types';
import { ProductPhoto } from './ProductPhoto';

interface MenuCatalogProps {
  menu: PublicMenu;
  currency: string;
  search: string;
  onSearchChange: (value: string) => void;
  categoryId: string;
  onCategoryChange: (id: string) => void;
  canOrder: boolean;
  onSelectProduct: (product: PublicProduct) => void;
  compact?: boolean;
  searchId?: string;
  emptyTitle: string;
  emptyDescription?: string;
}

interface CategoryNode {
  category: MenuCategory;
  children: MenuCategory[];
}

interface MenuSection {
  key: string;
  titlePt: string;
  titleEn: string;
  parentPt?: string;
  parentEn?: string;
  level: 'parent' | 'child';
  products: PublicProduct[];
}

function buildCategoryTree(categories: MenuCategory[]): CategoryNode[] {
  const sorted = [...categories].sort((a, b) => a.sort_order - b.sort_order);
  const byId = new Map(sorted.map((category) => [category.id, category]));
  const parentIdOf = (category: MenuCategory): string | null => {
    const parentId = category.parent_id ?? '';
    if (!parentId || parentId === category.id || !byId.has(parentId)) return null;
    return parentId;
  };
  const topLevel = sorted.filter((category) => {
    const parentId = parentIdOf(category);
    if (!parentId) return true;
    const parent = byId.get(parentId);
    return !!parent && parentIdOf(parent) !== null;
  });
  return topLevel.map((category) => ({
    category,
    children: sorted
      .filter((child) => parentIdOf(child) === category.id)
      .sort((a, b) => a.sort_order - b.sort_order),
  }));
}

function matchesSearch(product: PublicProduct, query: string): boolean {
  if (!query) return true;
  return [product.name_pt, product.name_en, product.description_pt, product.description_en]
    .join(' ')
    .toLowerCase()
    .includes(query);
}

export function MenuCatalog({
  menu,
  currency,
  search,
  onSearchChange,
  categoryId,
  onCategoryChange,
  canOrder,
  onSelectProduct,
  compact = false,
  searchId = 'menu-search',
  emptyTitle,
  emptyDescription,
}: MenuCatalogProps) {
  const { t, lang, pick } = useI18n();
  const tree = useMemo(() => buildCategoryTree(menu.categories ?? []), [menu.categories]);

  const products = useMemo(() => {
    const query = search.trim().toLowerCase();
    return [...(menu.products ?? [])]
      .filter((product) => matchesSearch(product, query))
      .sort((a, b) => a.sort_order - b.sort_order);
  }, [menu.products, search]);

  const activeParent = useMemo(() => {
    if (categoryId === 'all') return null;
    for (const node of tree) {
      if (node.category.id === categoryId) return node;
      if (node.children.some((child) => child.id === categoryId)) return node;
    }
    return null;
  }, [tree, categoryId]);

  const sections = useMemo<MenuSection[]>(() => {
    const categoriesById = new Map(
      (menu.categories ?? []).map((category) => [category.id, category]),
    );
    if (tree.length === 0) {
      return products.length > 0
        ? [
            {
              key: 'all',
              titlePt: '',
              titleEn: '',
              level: 'parent',
              products,
            },
          ]
        : [];
    }

    const byCategory = new Map<string, PublicProduct[]>();
    const unassigned: PublicProduct[] = [];
    for (const product of products) {
      if (!product.category_id || !categoriesById.has(product.category_id)) {
        unassigned.push(product);
        continue;
      }
      const list = byCategory.get(product.category_id) ?? [];
      list.push(product);
      byCategory.set(product.category_id, list);
    }

    let groups: CategoryNode[] = [];
    if (categoryId === 'all') {
      groups = tree;
    } else if (activeParent) {
      if (categoryId === activeParent.category.id) {
        groups = [activeParent];
      } else {
        groups = [
          {
            category: activeParent.category,
            children: activeParent.children.filter((child) => child.id === categoryId),
          },
        ];
      }
    } else {
      groups = tree;
    }

    const out: MenuSection[] = [];
    for (const node of groups) {
      const parentProducts =
        categoryId === 'all' || categoryId === node.category.id
          ? byCategory.get(node.category.id) ?? []
          : [];
      if (parentProducts.length > 0) {
        out.push({
          key: node.category.id,
          titlePt: node.category.name_pt,
          titleEn: node.category.name_en,
          level: 'parent',
          products: parentProducts,
        });
      }
      for (const child of node.children) {
        const childProducts = byCategory.get(child.id) ?? [];
        if (childProducts.length === 0) continue;
        out.push({
          key: `${node.category.id}:${child.id}`,
          parentPt: node.category.name_pt,
          parentEn: node.category.name_en,
          titlePt: child.name_pt,
          titleEn: child.name_en,
          level: 'child',
          products: childProducts,
        });
      }
    }
    if (unassigned.length > 0) {
      out.push({
        key: 'unassigned',
        titlePt: 'Outros',
        titleEn: 'Other',
        level: 'parent',
        products: unassigned,
      });
    }
    return out;
  }, [activeParent, categoryId, menu.categories, products, tree]);

  const gridClass = compact
    ? 'grid gap-4 sm:grid-cols-2'
    : 'grid gap-5 sm:grid-cols-2 xl:grid-cols-3';

  return (
    <div>
      <div className="sticky top-[6.5rem] md:top-20 z-20 -mx-4 border-y border-[#EAD9C2] bg-[#FFF7EA]/95 px-4 py-3 backdrop-blur sm:-mx-6 sm:px-6">
        <div className="mx-auto w-full max-w-6xl">
          <label htmlFor={searchId} className="sr-only">
            {t('searchPlaceholder')}
          </label>
          <div className="relative">
            <svg
              viewBox="0 0 24 24"
              fill="none"
              className="pointer-events-none absolute left-4 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9A8875]"
              aria-hidden="true"
            >
              <circle cx="11" cy="11" r="6.5" stroke="currentColor" strokeWidth="1.7" />
              <path d="m16 16 4 4" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
            </svg>
            <input
              id={searchId}
              type="search"
              value={search}
              onChange={(event) => onSearchChange(event.target.value)}
              placeholder={t('searchPlaceholder')}
              className="min-h-11 w-full rounded-full border border-[#DCCDB9] bg-white pl-11 pr-4 text-sm text-[#1B1714] placeholder:text-[#9A8875]"
            />
          </div>

          {tree.length > 0 ? (
            <div className="mt-3 space-y-2">
              <div className="flex gap-2 overflow-x-auto pb-1">
                <button
                  type="button"
                  onClick={() => onCategoryChange('all')}
                  aria-pressed={categoryId === 'all'}
                  className={`min-h-9 shrink-0 rounded-full px-4 text-sm font-semibold transition ${
                    categoryId === 'all'
                      ? 'bg-[#C1121F] text-white'
                      : 'border border-[#E2D5C4] bg-white text-[#6B5B4B] hover:bg-[#FFF1D6]'
                  }`}
                >
                  {t('all')}
                </button>
                {tree.map((node) => {
                  const active =
                    categoryId === node.category.id ||
                    node.children.some((child) => child.id === categoryId);
                  return (
                    <button
                      key={node.category.id}
                      type="button"
                      onClick={() => onCategoryChange(node.category.id)}
                      aria-pressed={
                        categoryId === node.category.id ||
                        node.category.id === activeParent?.category.id
                      }
                      className={`min-h-9 shrink-0 rounded-full px-4 text-sm font-semibold transition ${
                        active
                          ? 'bg-[#C1121F] text-white'
                          : 'border border-[#E2D5C4] bg-white text-[#6B5B4B] hover:bg-[#FFF1D6]'
                      }`}
                    >
                      {pick(node.category.name_pt, node.category.name_en)}
                    </button>
                  );
                })}
              </div>
              {activeParent && activeParent.children.length > 0 ? (
                <div className="flex flex-wrap gap-2">
                  {activeParent.children.map((child) => {
                    const active = categoryId === child.id;
                    return (
                      <button
                        key={child.id}
                        type="button"
                        onClick={() => onCategoryChange(child.id)}
                        aria-pressed={active}
                        className={`min-h-8 rounded-full px-3.5 text-xs font-semibold transition ${
                          active
                            ? 'bg-[#C1121F] text-white'
                            : 'border border-[#E9DFD1] bg-[#FFF8EE] text-[#8A5A20] hover:bg-white'
                        }`}
                      >
                        {pick(child.name_pt, child.name_en)}
                      </button>
                    );
                  })}
                </div>
              ) : null}
            </div>
          ) : null}
        </div>
      </div>

      {sections.length === 0 ? (
        <div className="mt-8 rounded-[1.5rem] border border-dashed border-[#DFD2C0] bg-white/60 px-6 py-12 text-center">
          <p className="font-display text-2xl text-[#1B1714]">{emptyTitle}</p>
          {emptyDescription ? (
            <p className="mx-auto mt-2 max-w-md text-sm leading-relaxed text-[#6B5B4B]">
              {emptyDescription}
            </p>
          ) : null}
        </div>
      ) : (
        <div className="mt-7 space-y-11">
          {sections.map((section) => (
            <section key={section.key}>
              {section.titlePt || section.titleEn ? (
                section.level === 'child' ? (
                  <div className="border-l-[3px] border-[#F2B35A] pl-4">
                    <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-[#B45309]">
                      {pick(section.parentPt ?? '', section.parentEn ?? '')}
                    </p>
                    <h2 className="mt-0.5 font-display text-xl text-[#1B1714] sm:text-2xl">
                      {pick(section.titlePt, section.titleEn)}
                    </h2>
                  </div>
                ) : (
                  <div className="flex items-baseline justify-between gap-3 border-b border-[#E9DFD1] pb-2.5">
                    <h2 className="font-display text-2xl text-[#1B1714] sm:text-3xl">
                      {pick(section.titlePt, section.titleEn)}
                    </h2>
                    <span className="shrink-0 text-xs font-semibold uppercase tracking-wider text-[#9A8875]">
                      {section.products.length} {t('items')}
                    </span>
                  </div>
                )
              ) : null}

              <div className={`${section.level === 'child' ? 'mt-4' : 'mt-5'} ${gridClass}`}>
                {section.products.map((product) => {
                  const unavailable = !product.available || !product.in_stock;
                  const groups = product.modifier_groups ?? [];
                  const description = pick(product.description_pt, product.description_en);
                  const buttonLabel = unavailable
                    ? t('soldOut')
                    : groups.length > 0
                      ? canOrder
                        ? pick('Escolher opções', 'Choose options')
                        : pick('Ver opções', 'View options')
                      : canOrder
                        ? t('addToCart')
                        : pick('Ver detalhes', 'View details');
                  return (
                    <article
                      key={product.id}
                      className={`flex flex-col overflow-hidden rounded-[1.5rem] border border-[#E9DFD1] bg-white shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] transition ${
                        unavailable ? 'opacity-80' : 'hover:-translate-y-0.5 hover:shadow-[0_28px_50px_-34px_rgba(61,42,22,0.6)]'
                      }`}
                    >
                      <div className="relative">
                        <ProductPhoto product={product} size="thumb" className="aspect-[4/3] w-full" />
                        {product.daily_special ? (
                          <span className="absolute left-3 top-3 rounded-full bg-[#F2B35A] px-2.5 py-1 text-[11px] font-bold uppercase tracking-wide text-[#1B1714]">
                            {t('dailySpecial')}
                          </span>
                        ) : null}
                        {unavailable ? (
                          <span className="absolute right-3 top-3 rounded-full bg-[#1B1714]/85 px-2.5 py-1 text-[11px] font-bold uppercase tracking-wide text-[#FBF7F0]">
                            {t('soldOut')}
                          </span>
                        ) : null}
                      </div>
                      <div className="flex flex-1 flex-col p-4 sm:p-5">
                        <div className="flex items-start justify-between gap-3">
                          <h3 className="font-display text-xl leading-snug text-[#1B1714]">
                            {pick(product.name_pt, product.name_en)}
                          </h3>
                          <span className="shrink-0 text-sm font-bold text-[#1B1714] sm:text-base">
                            {formatMoney(product.price_cents, currency, lang)}
                          </span>
                        </div>
                        {description ? (
                          <p className="mt-1.5 line-clamp-2 text-sm leading-relaxed text-[#6B5B4B]">
                            {description}
                          </p>
                        ) : null}
                        {groups.length > 0 ? (
                          <div className="mt-3 flex flex-wrap gap-1.5">
                            {groups.slice(0, 2).map((group) => (
                              <span
                                key={group.id}
                                className="rounded-full bg-[#F8F0E3] px-2.5 py-1 text-[11px] font-semibold text-[#8A5A20]"
                              >
                                {pick(group.name_pt, group.name_en)}
                              </span>
                            ))}
                            {groups.length > 2 ? (
                              <span className="rounded-full bg-[#F8F0E3] px-2.5 py-1 text-[11px] font-semibold text-[#8A5A20]">
                                +{groups.length - 2}
                              </span>
                            ) : null}
                          </div>
                        ) : null}
                        {product.allergens?.length ? (
                          <p className="mt-2.5 text-xs leading-relaxed text-[#9A8875]">
                            <span className="font-semibold">{t('allergens')}: </span>
                            {product.allergens.join(', ')}
                          </p>
                        ) : null}
                        <div className="mt-auto pt-4">
                          <button
                            type="button"
                            disabled={unavailable}
                            onClick={() => onSelectProduct(product)}
                            className={`min-h-11 w-full rounded-full px-4 text-sm font-semibold transition disabled:cursor-not-allowed disabled:border-transparent disabled:bg-[#EFE6D9] disabled:text-[#9A8875] ${
                              canOrder
                                ? 'bg-[#C1121F] text-white hover:bg-[#8F0E18]'
                                : 'border border-[#DCCDB9] bg-[#FBF7F0] text-[#1B1714] hover:bg-white'
                            }`}
                          >
                            {buttonLabel}
                          </button>
                        </div>
                      </div>
                    </article>
                  );
                })}
              </div>
            </section>
          ))}
        </div>
      )}
    </div>
  );
}
