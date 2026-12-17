import * as React from "react";
import { cn } from "@/lib/utils";

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?:
    "default" | "secondary" | "outline" | "ghost" | "destructive" | "gradient" | "link";
  size?: "default" | "sm" | "md" | "lg" | "icon";
}

export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant = "default", size = "default", ...props }, ref) => {
    return (
      <button
        ref={ref}
        className={buttonClassName({ variant, size, className })}
        {...props}
      />
    );
  }
);
Button.displayName = "Button";

export function buttonClassName({
  variant = "default",
  size = "default",
  className,
}: Pick<ButtonProps, "variant" | "size" | "className"> = {}) {
  const baseStyles =
    "inline-flex min-h-hd-target cursor-pointer items-center justify-center rounded-hd-field px-4 text-hd-small font-semibold transition-colors duration-[var(--hd-motion-fast)] ease-[var(--hd-ease-standard)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-hd-focus-ring disabled:cursor-not-allowed disabled:opacity-50";
  const variantStyles = {
    default: "bg-hd-primary text-hd-primary-foreground",
    gradient: "bg-hd-primary text-hd-primary-foreground",
    secondary: "bg-hd-secondary text-hd-secondary-foreground",
    outline: "border border-hd-border text-hd-primary",
    ghost: "text-hd-primary hover:bg-hd-surface-muted",
    destructive: "bg-hd-destructive-fill text-hd-destructive-foreground",
    link: "text-hd-primary underline",
  };
  const sizeStyles = {
    default: "",
    sm: "px-3",
    md: "min-h-[var(--hd-space-10)] px-5",
    lg: "min-h-[var(--hd-space-11)] px-6",
    icon: "min-w-hd-target px-0",
  };

  return cn(baseStyles, variantStyles[variant], sizeStyles[size], className);
}
