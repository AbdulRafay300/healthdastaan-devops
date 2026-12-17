"use client";

import { useTranslations } from "next-intl";
import {
  cloneElement,
  forwardRef,
  useState,
  type ReactElement,
  type ComponentPropsWithoutRef,
} from "react";
import { Button } from "./button";
import { Input } from "./input";
import { Label } from "./label";

export function FormField({
  id,
  label,
  hint,
  error,
  required,
  children,
}: {
  id: string;
  label: string;
  hint?: string;
  error?: string;
  required?: boolean;
  children: ReactElement<{
    id?: string;
    "aria-required"?: boolean;
    "aria-invalid"?: boolean;
    "aria-describedby"?: string;
  }>;
}) {
  const describedBy = [hint && id + "-hint", error && id + "-error"]
    .filter(Boolean)
    .join(" ");
  return (
    <div className="min-w-0 space-y-2">
      <div className="flex items-baseline gap-1">
        <Label htmlFor={id}>{label}</Label>
        {required && <span aria-hidden="true">*</span>}
      </div>
      {cloneElement(children, {
        id,
        "aria-required": required,
        "aria-invalid": error ? true : undefined,
        "aria-describedby": describedBy || undefined,
      })}
      {hint && (
        <p id={id + "-hint"} className="text-hd-small text-hd-text-secondary">
          {hint}
        </p>
      )}
      {error && (
        <p id={id + "-error"} className="text-hd-small text-hd-danger" role="alert">
          {error}
        </p>
      )}
    </div>
  );
}

type InputProps = ComponentPropsWithoutRef<typeof Input>;

export const LabeledInput = forwardRef<
  HTMLInputElement,
  InputProps & { id: string; label: string; hint?: string; error?: string }
>(({ id, label, hint, error, required, ...props }, ref) => (
  <div className="space-y-2">
    <Label htmlFor={id}>
      {label}
      {required && " *"}
    </Label>
    <Input
      id={id}
      ref={ref}
      required={required}
      aria-invalid={Boolean(error)}
      aria-describedby={error ? id + "-error" : hint ? id + "-hint" : undefined}
      {...props}
    />
    {hint && (
      <p id={id + "-hint"} className="text-hd-small text-hd-text-secondary">
        {hint}
      </p>
    )}
    {error && (
      <p id={id + "-error"} className="text-hd-small text-hd-danger">
        {error}
      </p>
    )}
  </div>
));
LabeledInput.displayName = "LabeledInput";

export const OtpInput = forwardRef<HTMLInputElement, InputProps>((props, ref) => (
  <Input
    {...props}
    ref={ref}
    inputMode="numeric"
    maxLength={6}
    autoComplete="one-time-code"
    dir="ltr"
  />
));
OtpInput.displayName = "OtpInput";

export const PasswordField = forwardRef<
  HTMLInputElement,
  InputProps & { showLabel?: string; hideLabel?: string }
>(({ showLabel, hideLabel, className, ...props }, ref) => {
  const t = useTranslations("workspace");
  const [visible, setVisible] = useState(false);
  return (
    <div className="relative">
      <Input
        {...props}
        ref={ref}
        className={["min-w-0 pe-28", className].filter(Boolean).join(" ")}
        type={visible ? "text" : "password"}
      />
      <Button
        type="button"
        variant="ghost"
        size="sm"
        className="text-hd-caption text-hd-info dark:text-hd-primary absolute inset-y-1 end-1 h-auto min-h-0 px-2.5"
        aria-pressed={visible}
        onClick={() => setVisible(!visible)}
      >
        {visible ? (hideLabel ?? t("hidePassword")) : (showLabel ?? t("showPassword"))}
      </Button>
    </div>
  );
});
PasswordField.displayName = "PasswordField";

export const Select = forwardRef<HTMLSelectElement, ComponentPropsWithoutRef<"select">>(
  ({ className, ...props }, ref) => (
    <select
      {...props}
      ref={ref}
      className={[
        "min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface text-hd-body focus-visible:outline-hd-focus-ring border px-3",
        className,
      ]
        .filter(Boolean)
        .join(" ")}
    />
  )
);
Select.displayName = "Select";
