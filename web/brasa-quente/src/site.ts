import logoImage from './assets/logo.jpg';
import heroImage from './assets/hero.jpg';
import uberEatsLogo from './assets/delivery/ubereats.svg';

const galleryModules = import.meta.glob('./assets/gallery/*.{jpg,jpeg,png,webp,avif}', {
  eager: true,
  query: '?url',
  import: 'default',
}) as Record<string, string>;

export const galleryImages = Object.entries(galleryModules)
  .sort(([a], [b]) => a.localeCompare(b))
  .map(([, url]) => url)
  .slice(0, 4);

const envBasePath = (import.meta.env.VITE_SITE_BASE_PATH ?? '/brasa-quente').trim();
const normalizedBasePath = envBasePath === '/' ? '/' : `/${envBasePath.replace(/^\/+|\/+$/g, '')}`;

export const site = {
  slug: 'brasa-quente',
  basePath: normalizedBasePath,
  restaurantName:
    (import.meta.env.VITE_RESTAURANT_NAME ?? 'Brasa Quente').trim(),
  logo: logoImage,
  hero: heroImage,
  brand: (import.meta.env.VITE_SITE_BRAND ?? 'Brasa Quente').trim(),
  content: {
    location: 'Alfragide',
    taglinePt: 'Os melhores grelhados no carvão em Alfragide',
    taglineEn: 'The best charcoal-grilled food in Alfragide',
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
    keywordsPt: 'Takeaway de Cozinha Churrasco em Alfragide · Takeaway de Cozinha Frango em Alfragide · Takeaway de Cozinha Bbq em Alfragide',
    keywordsEn: 'Charcoal Grill Kitchen Takeaway in Alfragide · Chicken Kitchen Takeaway in Alfragide · BBQ Kitchen Takeaway in Alfragide',
  delivery: [
    {
      name: 'Uber Eats',
      url: 'https://www.ubereats.com/store/restaurante-brasa-quente/U3SpntjCQwKKv_tcZihWIA?diningMode=DELIVERY&mod=merchantUnavailable&modctx=%257B%2522storeUuid%2522%253A%25225374a99e-d8c2-4302-8abf-fb5c66285620%2522%257D&pl=JTdCJTIyYWRkcmVzcyUyMiUzQSUyMlJ1YSUyMGRvJTIwTWlyYWRvdXJvJTIyJTJDJTIycmVmZXJlbmNlJTIyJTNBJTIyRWlaU0xpQmtieUJOYVhKaFpHOTFjbThzSURFME1EQWdUR2x6WW05aExDQlFiM0owZFdkaGJDSXVLaXdLRkFvU0NVZUEyT3laekI0TkVjajBRdWU4bkRmTUVoUUtFZ2s3OC1SaEdqTVpEUkhRTnBEa3Zlc0FCQSUyMiUyQyUyMnJlZmVyZW5jZVR5cGUlMjIlM0ElMjJnb29nbGVfcGxhY2VzJTIyJTJDJTIybGF0aXR1ZGUlMjIlM0EzOC43MTYzNzk2JTJDJTIybG9uZ2l0dWRlJTIyJTNBLTkuMjE3MzYxNyU3RA%3D%3D&ps=1',
      logo: uberEatsLogo,
      tileClass: 'bg-white',
      logoClass: 'h-11 w-11',
    },
  ],
  mapsUrl: 'https://www.google.com/maps/place//data=!4m2!3m1!1s0xd1ecd00f1e41533:0xc2d56d9204c92bc?sa=X&ved=1t:8290&ictx=111',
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
