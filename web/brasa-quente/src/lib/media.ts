import { mediaUrl } from './api';
import type { PublicRestaurant } from '../types';

export function restaurantLogoUrl(restaurant: PublicRestaurant): string {
  if (restaurant.has_logo_image && restaurant.logo_image_url) {
    return mediaUrl(restaurant.logo_image_url);
  }
  return restaurant.logo_url ? mediaUrl(restaurant.logo_url) : '';
}

export function restaurantCoverUrl(restaurant: PublicRestaurant): string {
  if (restaurant.has_cover_image && restaurant.cover_image_url) {
    return mediaUrl(restaurant.cover_image_url);
  }
  return '';
}
