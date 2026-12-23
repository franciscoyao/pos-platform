import { useState } from 'react';
import { productPhotoUrl } from '../lib/api';
import type { PublicProduct } from '../types';

interface ProductPhotoProps {
  product: PublicProduct;
  size?: 'thumb' | 'full';
  className?: string;
}

export function ProductPhoto({ product, size = 'thumb', className = '' }: ProductPhotoProps) {
  const [failed, setFailed] = useState(false);
  if (!product.has_photo || failed) {
    return (
      <div
        className={`flex items-center justify-center bg-gradient-to-br from-slate-100 to-page text-3xl font-bold text-navy/20 ${className}`}
      >
        {product.name_pt.slice(0, 1).toUpperCase()}
      </div>
    );
  }
  return (
    <img
      src={productPhotoUrl(product.id, size)}
      alt=""
      loading={size === 'thumb' ? 'lazy' : undefined}
      onError={() => setFailed(true)}
      className={`object-cover ${className}`}
    />
  );
}
