import * as React from "react";
import { cn } from "@/lib/utils";

export interface CardProps extends React.HTMLAttributes<HTMLDivElement> {
  telemetryAccent?: "cleared" | "monitoring" | "attention" | "critical" | "none";
  accent?: "cleared" | "monitoring" | "attention" | "critical" | "none";
}

export const Card = React.forwardRef<HTMLDivElement, CardProps>(
  ({ className, telemetryAccent, accent, ...props }, ref) => {
    const effectiveAccent = accent || telemetryAccent || "none";
    const accentBorder = {
      none: "",
      cleared: "border-s-3 border-s-hd-success",
      monitoring: "border-s-3 border-s-hd-secondary",
      attention: "border-s-3 border-s-hd-info",
      critical: "border-s-3 border-s-hd-danger",
    };

    return (
      <div
        ref={ref}
        className={cn(
          "rounded-hd-xlarge border-hd-border bg-hd-surface text-hd-text-primary border shadow-[var(--hd-shadow-raised)]",
          accentBorder[effectiveAccent],
          className
        )}
        {...props}
      />
    );
  }
);
Card.displayName = "Card";

export const CardHeader = React.forwardRef<
  HTMLDivElement,
  React.HTMLAttributes<HTMLDivElement>
>(({ className, ...props }, ref) => (
  <div ref={ref} className={cn("flex flex-col space-y-1.5 p-6", className)} {...props} />
));
CardHeader.displayName = "CardHeader";

export const CardTitle = React.forwardRef<
  HTMLHeadingElement,
  React.HTMLAttributes<HTMLHeadingElement>
>(({ className, ...props }, ref) => (
  <h3
    ref={ref}
    className={cn(
      "text-hd-primary dark:text-hd-text-primary leading-none font-bold tracking-tight",
      className
    )}
    {...props}
  />
));
CardTitle.displayName = "CardTitle";

export const CardDescription = React.forwardRef<
  HTMLParagraphElement,
  React.HTMLAttributes<HTMLParagraphElement>
>(({ className, ...props }, ref) => (
  <p
    ref={ref}
    className={cn(
      "text-hd-text-secondary dark:text-hd-text-primary text-hd-small leading-relaxed",
      className
    )}
    {...props}
  />
));
CardDescription.displayName = "CardDescription";

export const CardContent = React.forwardRef<
  HTMLDivElement,
  React.HTMLAttributes<HTMLDivElement>
>(({ className, ...props }, ref) => (
  <div ref={ref} className={cn("p-6 pt-0", className)} {...props} />
));
CardContent.displayName = "CardContent";

export const CardFooter = React.forwardRef<
  HTMLDivElement,
  React.HTMLAttributes<HTMLDivElement>
>(({ className, ...props }, ref) => (
  <div ref={ref} className={cn("flex items-center p-6 pt-0", className)} {...props} />
));
CardFooter.displayName = "CardFooter";
