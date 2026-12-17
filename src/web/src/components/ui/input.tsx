import * as React from "react";
import { cn } from "@/lib/utils";

export type InputProps = React.InputHTMLAttributes<HTMLInputElement>;

export const Input = React.forwardRef<HTMLInputElement, InputProps>(
  ({ className, type = "text", ...props }, ref) => {
    return (
      <input
        type={type}
        className={cn(
          "min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface text-hd-body text-hd-text-primary placeholder:text-hd-text-secondary focus-visible:outline-hd-focus-ring flex w-full border px-3 focus-visible:outline-2 disabled:opacity-50",
          className
        )}
        ref={ref}
        {...props}
      />
    );
  }
);
Input.displayName = "Input";
