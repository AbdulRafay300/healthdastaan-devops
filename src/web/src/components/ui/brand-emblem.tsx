import * as React from "react";
import Image from "next/image";
import { cn } from "@/lib/utils";

interface BrandEmblemProps extends React.HTMLAttributes<HTMLSpanElement> {
  size?: number;
  decorative?: boolean;
}

export function BrandEmblem({
  size = 36,
  decorative = false,
  className,
  style,
  ...props
}: BrandEmblemProps) {
  return (
    <span
      role={decorative ? undefined : "img"}
      aria-label={decorative ? undefined : "HealthDastaan"}
      aria-hidden={decorative ? true : undefined}
      className={cn("relative block shrink-0 overflow-hidden drop-shadow-xs", className)}
      {...props}
      style={{ width: size, height: size, ...style }}
    >
      <Image
        src="/emblem.png"
        alt={decorative ? "" : "HealthDastaan"}
        fill
        sizes={`${size}px`}
        className="absolute inset-0 h-full w-full object-contain dark:hidden"
        priority
      />
      <Image
        src="/emblem-white.png"
        alt={decorative ? "" : "HealthDastaan"}
        fill
        sizes={`${size}px`}
        className="absolute inset-0 hidden h-full w-full object-contain dark:block"
        priority
      />
    </span>
  );
}

interface BrandLogoProps extends React.HTMLAttributes<HTMLSpanElement> {
  height?: number;
  decorative?: boolean;
}

export function BrandLogo({
  height = 40,
  decorative = false,
  className,
  style,
  ...props
}: BrandLogoProps) {
  const width = Math.round(height * 3.4);
  return (
    <span
      role={decorative ? undefined : "img"}
      aria-label={decorative ? undefined : "HealthDastaan"}
      aria-hidden={decorative ? true : undefined}
      className={cn("relative block shrink-0 overflow-hidden", className)}
      {...props}
      style={{ width, height, ...style }}
    >
      <Image
        src="/logo.png"
        alt={decorative ? "" : "HealthDastaan"}
        fill
        sizes={`${width}px`}
        className="object-contain dark:hidden"
        priority
      />
      <Image
        src="/logo-white.png"
        alt={decorative ? "" : "HealthDastaan"}
        fill
        sizes={`${width}px`}
        className="hidden object-contain dark:block"
        priority
      />
    </span>
  );
}
