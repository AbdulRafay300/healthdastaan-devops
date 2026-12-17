import * as React from "react";
import { cn } from "@/lib/utils";

export interface AlertProps extends React.HTMLAttributes<HTMLDivElement> {
  variant?: "default" | "destructive" | "warning" | "info" | "success";
}

export const Alert = React.forwardRef<HTMLDivElement, AlertProps>(
  ({ className, variant = "default", ...props }, ref) => {
    const variantStyles = {
      default: "bg-hd-surface-muted border-hd-border text-hd-text-primary",
      destructive: "bg-hd-danger-background border-hd-danger text-hd-danger",
      warning: "bg-hd-warning-background border-hd-warning text-hd-warning",
      info: "bg-hd-primary/10 border-hd-primary/20 text-hd-primary dark:bg-hd-surface-muted/30 dark:border-hd-border/30 dark:text-hd-text-primary",
      success:
        "bg-hd-surface-muted/10 border-hd-border/25 text-hd-text-primary dark:bg-hd-surface-muted/15 dark:border-hd-border/30 dark:text-hd-text-primary",
    };

    return (
      <div
        ref={ref}
        role="alert"
        className={cn(
          "rounded-hd-field text-hd-small relative w-full border p-4 [&>svg]:absolute [&>svg]:start-4 [&>svg]:top-4 [&>svg+div]:translate-y-[-3px] [&>svg~*]:ps-7",
          variantStyles[variant],
          className
        )}
        {...props}
      />
    );
  }
);
Alert.displayName = "Alert";

export const AlertTitle = React.forwardRef<
  HTMLParagraphElement,
  React.HTMLAttributes<HTMLHeadingElement>
>(({ className, ...props }, ref) => (
  <h5
    ref={ref}
    className={cn("mb-1 leading-none font-semibold tracking-tight", className)}
    {...props}
  />
));
AlertTitle.displayName = "AlertTitle";

export const AlertDescription = React.forwardRef<
  HTMLParagraphElement,
  React.HTMLAttributes<HTMLParagraphElement>
>(({ className, ...props }, ref) => (
  <div
    ref={ref}
    className={cn("text-hd-small opacity-90 [&_p]:leading-relaxed", className)}
    {...props}
  />
));
AlertDescription.displayName = "AlertDescription";
