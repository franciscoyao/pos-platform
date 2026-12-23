const envBasePath = (import.meta.env.VITE_SITE_BASE_PATH ?? '/brasa-quente').trim();
const normalizedBasePath = envBasePath === '/' ? '/' : `/${envBasePath.replace(/^\/+|\/+$/g, '')}`;

export const site = {
  slug: 'brasa-quente',
  basePath: normalizedBasePath,
  restaurantName:
    (import.meta.env.VITE_RESTAURANT_NAME ?? 'Brasa Quente').trim(),
  brand: (import.meta.env.VITE_SITE_BRAND ?? 'Brasa Quente').trim(),
};

export function isSiteRestaurant(restaurant: { name: string }): boolean {
  if (!site.restaurantName) return true;
  return (
    restaurant.name.trim().toLocaleLowerCase('pt') ===
    site.restaurantName.trim().toLocaleLowerCase('pt')
  );
}

export function routerBasename(): string | undefined {
  return site.basePath === '/' ? undefined : site.basePath;
}
