const envBasePath = (import.meta.env.VITE_SITE_BASE_PATH ?? '/brasa-de-miraflores').trim();
const normalizedBasePath = envBasePath === '/' ? '/' : `/${envBasePath.replace(/^\/+|\/+$/g, '')}`;

export const site = {
  slug: 'brasa-de-miraflores',
  basePath: normalizedBasePath,
  restaurantName:
    (import.meta.env.VITE_RESTAURANT_NAME ?? 'Brasa de Miraflores').trim(),
  brand: (import.meta.env.VITE_SITE_BRAND ?? 'Brasa de Miraflores').trim(),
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
