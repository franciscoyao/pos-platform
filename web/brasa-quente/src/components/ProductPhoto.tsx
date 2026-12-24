import { useEffect, useState } from 'react';
import { productPhotoUrl } from '../lib/api';
import type { PublicProduct } from '../types';

interface ProductPhotoProps {
  product: PublicProduct;
  size?: 'thumb' | 'full';
  className?: string;
}

export function ProductPhoto({ product, size = 'thumb', className = '' }: ProductPhotoProps) {
  const [failed, setFailed] = useState(false);
  const [loaded, setLoaded] = useState(false);
  const src = product.has_photo
    ? productPhotoUrl(product.id, size, product.photo_updated_at)
    : '';

  useEffect(() => {
    setFailed(false);
    setLoaded(false);
  }, [src]);

  if (!src || failed) {
    return (
      <div
        className={`flex items-center justify-center bg-[radial-gradient(circle_at_30%_20%,#F8E9D2,#EBD7BC_75%)] ${className}`}
      >
        <span className="font-display text-5xl font-semibold text-[#B45309]/35">
          {product.name_pt.slice(0, 1).toUpperCase()}
        </span>
      </div>
    );
  }

  return (
    <img
      src={src}
      alt=""
      loading={size === 'thumb' ? 'lazy' : undefined}
      onLoad={() => setLoaded(true)}
      onError={() => setFailed(true)}
      className={`bg-[#F3E7D6] object-cover transition-opacity duration-300 ${
        loaded ? 'opacity-100' : 'opacity-0'
      } ${className}`}
    />
  );
}
