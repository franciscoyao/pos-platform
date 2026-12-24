import logoImage from './assets/logo.png';
import heroImage from './assets/hero.jpg';
import uberEatsLogo from './assets/delivery/ubereats.svg';
import glovoLogo from './assets/delivery/glovo.svg';
import boltFoodLogo from './assets/delivery/bolt-food.png';

const galleryModules = import.meta.glob('./assets/gallery/*.{jpg,jpeg,png,webp,avif}', {
  eager: true,
  query: '?url',
  import: 'default',
}) as Record<string, string>;

export const galleryImages = Object.entries(galleryModules)
  .sort(([a], [b]) => a.localeCompare(b))
  .map(([, url]) => url)
  .slice(0, 4);

const envBasePath = (import.meta.env.VITE_SITE_BASE_PATH ?? '/brasa-de-miraflores').trim();
const normalizedBasePath = envBasePath === '/' ? '/' : `/${envBasePath.replace(/^\/+|\/+$/g, '')}`;

export const site = {
  slug: 'brasa-de-miraflores',
  basePath: normalizedBasePath,
  restaurantName:
    (import.meta.env.VITE_RESTAURANT_NAME ?? 'Brasa de Miraflores').trim(),
  logo: logoImage,
  hero: heroImage,
  brand: (import.meta.env.VITE_SITE_BRAND ?? 'Brasa de Miraflores').trim(),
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
