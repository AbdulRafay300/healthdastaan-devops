import { useTranslations } from "next-intl";
import type { ReactNode } from "react";
import { cn } from "@/lib/utils";
import { Button } from "./button";

export function PageHeader({
  title,
  action,
  description,
  className,
  size = "page",
}: {
  title: string;
  action?: ReactNode;
  description?: ReactNode;
  className?: string;
  size?: "compact" | "page" | "display";
}) {
  const sizes = {
    compact: "text-hd-h2",
    page: "text-hd-h1",
    display: "text-hd-h1 sm:text-hd-display",
  };
  return (
    <header
      className={cn("flex flex-wrap items-center justify-between gap-4", className)}
    >
      <div className="min-w-0 flex-1">
        <h1 className={cn("text-hd-primary font-bold", sizes[size])}>{title}</h1>
        {description && (
          <p className="text-hd-small text-hd-text-secondary mt-1">{description}</p>
        )}
      </div>
      {action}
    </header>
  );
}
export function EmptyState({
  children,
  icon,
  title,
  action,
}: {
  children?: ReactNode;
  icon?: ReactNode;
  title?: string;
  action?: ReactNode;
}) {
  return (
    <div className="rounded-hd-xlarge border-hd-border bg-hd-surface-muted/40 text-hd-text-secondary flex flex-col items-start gap-2 border p-5">
      {icon && (
        <span aria-hidden="true" className="text-hd-secondary">
          {icon}
        </span>
      )}
      {title && (
        <p className="text-hd-small text-hd-text-primary font-semibold">{title}</p>
      )}
      {children && <div className="text-hd-small">{children}</div>}
      {action && <div className="pt-1">{action}</div>}
    </div>
  );
}
export function ErrorState({
  children,
  retry,
}: {
  children: ReactNode;
  retry?: () => void;
}) {
  const t = useTranslations("workspace");
  return (
    <div
      role="alert"
      className="rounded-hd-field bg-hd-danger-background text-hd-danger space-y-2 p-4"
    >
      <div>{children}</div>
      {retry && (
        <Button variant="outline" onClick={retry}>
          {t("retry")}
        </Button>
      )}
    </div>
  );
}
export function LoadingSkeleton({ rows = 1 }: { rows?: number }) {
  const t = useTranslations("workspace");
  return (
    <div aria-label={t("loading")} role="status" className="space-y-3">
      {Array.from({ length: rows }).map((_, idx) => (
        <div
          key={idx}
          className="min-h-hd-target rounded-hd-field bg-hd-surface-muted animate-pulse motion-reduce:animate-none"
        />
      ))}
    </div>
  );
}
