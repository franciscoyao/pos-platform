import uberEatsLogo from './assets/delivery/ubereats.svg';
import glovoLogo from './assets/delivery/glovo.svg';
import boltFoodLogo from './assets/delivery/bolt-food.png';

const pictureModules = import.meta.glob('../pictures/**/*.{jpg,jpeg,png,webp,avif}', {
  eager: true,
  query: '?url',
  import: 'default',
}) as Record<string, string>;

const IMAGE_EXTENSIONS = ['jpg', 'jpeg', 'png', 'webp', 'avif'];
const GALLERY_PREFIX = '../pictures/gallery/';
const PRODUCTS_PREFIX = '../pictures/products/';

function findPicture(baseName: string): string {
  for (const extension of IMAGE_EXTENSIONS) {
    const url = pictureModules[`../pictures/${baseName}.${extension}`];
    if (url) return url;
  }
  return '';
}

function slugify(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

function filesInFolder(prefix: string): [string, string][] {
  return Object.entries(pictureModules).filter(([path]) => {
    if (!path.startsWith(prefix)) return false;
    const name = path.slice(prefix.length);
    return name.length > 0 && !name.includes('/');
  });
}

const productPictures = new Map<string, string>();
for (const [path, url] of filesInFolder(PRODUCTS_PREFIX)) {
  const name = path.slice(PRODUCTS_PREFIX.length).replace(/\.[^.]+$/, '');
  if (name) productPictures.set(slugify(name), url);
}

export function localProductPhoto(...names: (string | null | undefined)[]): string {
  for (const name of names) {
    if (!name) continue;
    const url = productPictures.get(slugify(name));
    if (url) return url;
  }
  return '';
}

export const galleryImages = filesInFolder(GALLERY_PREFIX)
  .sort(([a], [b]) => a.localeCompare(b))
  .map(([, url]) => url)
  .slice(0, 4);

function svgDataUrl(svg: string): string {
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`;
}

function fallbackLogo(brand: string): string {
  const initials =
    brand
      .split(/\s+/)
      .filter(Boolean)
      .map((word) => word[0])
      .join('')
      .slice(0, 2)
      .toUpperCase() || 'R';
  return svgDataUrl(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128"><rect width="128" height="128" rx="28" fill="#C1121F"/><text x="64" y="80" text-anchor="middle" font-family="Arial,Helvetica,sans-serif" font-size="52" font-weight="800" fill="#FFF7EA">${initials}</text></svg>`,
  );
}

const fallbackHero = svgDataUrl(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 900"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#C1121F"/><stop offset="0.55" stop-color="#D9480F"/><stop offset="1" stop-color="#F59E0B"/></linearGradient></defs><rect width="1600" height="900" fill="url(#g)"/></svg>',
);

const brand = (import.meta.env.VITE_SITE_BRAND ?? 'Brasa de Miraflores').trim();

const envBasePath = (import.meta.env.VITE_SITE_BASE_PATH ?? '/brasa-de-miraflores').trim();
const normalizedBasePath = envBasePath === '/' ? '/' : `/${envBasePath.replace(/^\/+|\/+$/g, '')}`;

export const site = {
  slug: 'brasa-de-miraflores',
  basePath: normalizedBasePath,
  restaurantName:
    (import.meta.env.VITE_RESTAURANT_NAME ?? 'Brasa de Miraflores').trim(),
  logo: findPicture('logo') || fallbackLogo(brand),
  hero: findPicture('hero') || fallbackHero,
  brand,
  content: {
    location: 'Algés',
    taglinePt: 'Os melhores grelhados no carvão em Algés',
    taglineEn: 'The best charcoal-grilled food in Algés',
    pickupPt: 'Pode levantar a sua refeição no nosso balcão',
    pickupEn: 'You can collect your meal at our counter',
    onlineBadgePt: 'NOVO!',
    onlineBadgeEn: 'NEW!',
    onlineTitlePt: 'Pedidos Online',
    onlineTitleEn: 'Online Orders',
    onlinePt:
      'Pedidos online para levantamento no restaurante estão AGORA ativos. Apenas diga-nos o que você desejar e prepararemos o mais rápido que pudermos. Todos os pedidos são confirmados manualmente diretamente por nós. Descubra em tempo real quando sua refeição estiver pronta.',
    onlineEn:
      'Online orders for restaurant pickup are NOW active. Just tell us what you would like and we will prepare it as quickly as we can. All orders are confirmed manually by us. Track in real time when your meal is ready.',
    priceNotePt: 'Nota: Preços no website apenas para pedidos Take-Away e comida para fora.',
    priceNoteEn: 'Note: Prices on this website are for Take-Away and takeout orders only.',
    legalPt: ['Política de privacidade', 'Termos de serviço', 'Alterações à Política de Cookies'],
    legalEn: ['Privacy policy', 'Terms of service', 'Cookie Policy changes'],
    keywordsPt: 'Takeaway de Cozinha Churrasco em Algés · Takeaway de Cozinha Frango em Algés · Takeaway de Cozinha Bbq em Algés',
    keywordsEn: 'Charcoal Grill Kitchen Takeaway in Algés · Chicken Kitchen Takeaway in Algés · BBQ Kitchen Takeaway in Algés',
  delivery: [
    {
      name: 'Uber Eats',
      url: 'https://www.ubereats.com/pt/store/brasa-de-miraflores/FIx8NAofQPGEhAtu6Eg9iw?diningMode=DELIVERY&pl=JTdCJTIyYWRkcmVzcyUyMiUzQSUyMlJ1YSUyMGRvJTIwTWlyYWRvdXJvJTIyJTJDJTIycmVmZXJlbmNlJTIyJTNBJTIyRWlaU0xpQmtieUJOYVhKaFpHOTFjbThzSURFME1EQWdUR2x6WW05aExDQlFiM0owZFdkaGJDSXVLaXdLRkFvU0NVZUEyT3laekI0TkVjajBRdWU4bkRmTUVoUUtFZ2s3OC1SaEdqTVpEUkhRTnBEa3Zlc0FCQSUyMiUyQyUyMnJlZmVyZW5jZVR5cGUlMjIlM0ElMjJnb29nbGVfcGxhY2VzJTIyJTJDJTIybGF0aXR1ZGUlMjIlM0EzOC43MTYzNzk2JTJDJTIybG9uZ2l0dWRlJTIyJTNBLTkuMjE3MzYxNyU3RA%3D%3D',
      logo: uberEatsLogo,
      tileClass: 'bg-white',
      logoClass: 'h-11 w-11',
    },
    {
      name: 'Glovo',
      url: 'https://glovoapp.com/pt/pt/lisboa/stores/churrasqueira-yao-lis',
      logo: glovoLogo,
      tileClass: 'bg-white',
      logoClass: 'h-12 w-12',
    },
    {
      name: 'Bolt Food',
      url: 'https://food.bolt.eu/pt-pt/386-lisbon/p/5307-brasa-de-miraflores/',
      logo: boltFoodLogo,
      tileClass: 'bg-white',
      logoClass: 'h-12 w-12 rounded-[0.85rem]',
    },
  ],
  mapsUrl: 'https://www.google.com/maps/place/Yao+Steakhouse/@38.7126549,-9.2276041,17z/data=!3m1!4b1!4m6!3m5!1s0xd1ecc841159c5f9:0xc848f08045d0d067!8m2!3d38.7126549!4d-9.2276041!16s%2Fg%2F1tfvv6b5?entry=ttu&g_ep=EgoyMDI2MTIxNi4wIKXMDSoASAFQAw%3D%3D',
  },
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
