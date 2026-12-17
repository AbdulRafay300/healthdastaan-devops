"use client";

import { useEffect, useId, useMemo, useRef, useState } from "react";
import { Check, ChevronDown, Search, X } from "lucide-react";
import { Input } from "@/components/ui/input";
import { cn } from "@/lib/utils";

export interface SearchableOption {
  value: string;
  label: string;
}

interface SharedProps {
  id: string;
  options: SearchableOption[];
  placeholder?: string;
  searchPlaceholder?: string;
  emptyText?: string;
  disabled?: boolean;
  error?: boolean;
}

export function SearchableSingleSelect({
  id,
  options,
  value,
  onChange,
  placeholder = "Select an option",
  searchPlaceholder = "Search...",
  emptyText = "No matching options",
  disabled = false,
  error = false,
}: SharedProps & {
  value: string;
  onChange: (value: string) => void;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const containerRef = useRef<HTMLDivElement>(null);
  const searchRef = useRef<HTMLInputElement>(null);
  const listboxId = useId();

  useEffect(() => {
    if (!open) return;
    searchRef.current?.focus();
    const onPointerDown = (e: MouseEvent) => {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    document.addEventListener("mousedown", onPointerDown);
    document.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("mousedown", onPointerDown);
      document.removeEventListener("keydown", onKeyDown);
    };
  }, [open]);

  const selectedOption = options.find((opt) => opt.value === value);
  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return options;
    return options.filter(
      (opt) => opt.label.toLowerCase().includes(q) || opt.value.toLowerCase().includes(q)
    );
  }, [options, query]);

  return (
    <div ref={containerRef} className="relative">
      <button
        id={id}
        type="button"
        disabled={disabled}
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-controls={listboxId}
        onClick={() => {
          setOpen((prev) => !prev);
          setQuery("");
        }}
        className={cn(
          "min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface text-hd-small text-hd-text-primary focus-visible:outline-hd-focus-ring flex w-full items-center justify-between gap-2 border px-3 text-start transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-50",
          error && "border-hd-danger"
        )}
      >
        <span className={cn("truncate", !selectedOption && "text-hd-text-secondary")}>
          {selectedOption ? selectedOption.label : placeholder}
        </span>
        <ChevronDown
          aria-hidden="true"
          className={cn("h-4 w-4 shrink-0 transition-transform", open && "rotate-180")}
        />
      </button>

      {open && (
        <div className="rounded-hd-field border-hd-border bg-hd-surface shadow-clinical-2 absolute z-40 mt-1 w-full border p-2">
          <div className="relative mb-2">
            <Search
              aria-hidden="true"
              className="text-hd-text-secondary pointer-events-none absolute start-2.5 top-1/2 h-4 w-4 -translate-y-1/2"
            />
            <Input
              ref={searchRef}
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder={searchPlaceholder}
              aria-label={searchPlaceholder}
              className="ps-8"
            />
          </div>
          <ul
            id={listboxId}
            role="listbox"
            className="max-h-56 overflow-y-auto overscroll-contain py-1"
          >
            {filtered.length === 0 ? (
              <li className="text-hd-caption text-hd-text-secondary px-3 py-2">
                {emptyText}
              </li>
            ) : (
              filtered.map((opt) => {
                const isSelected = opt.value === value;
                return (
                  <li key={opt.value} role="option" aria-selected={isSelected}>
                    <button
                      type="button"
                      onClick={() => {
                        onChange(opt.value);
                        setOpen(false);
                      }}
                      className={cn(
                        "min-h-hd-target rounded-hd-field text-hd-small flex w-full items-center justify-between gap-2 px-3 py-2 text-start transition-colors",
                        isSelected
                          ? "bg-hd-primary/10 text-hd-primary dark:bg-hd-secondary/20 dark:text-hd-text-primary font-semibold"
                          : "text-hd-text-primary hover:bg-hd-surface-muted"
                      )}
                    >
                      <span className="truncate">{opt.label}</span>
                      {isSelected && (
                        <Check aria-hidden="true" className="h-4 w-4 shrink-0" />
                      )}
                    </button>
                  </li>
                );
              })
            )}
          </ul>
        </div>
      )}
    </div>
  );
}

export function SearchableMultiSelect({
  id,
  options,
  values,
  onChange,
  placeholder = "Select options",
  searchPlaceholder = "Search...",
  emptyText = "No matching options",
  disabled = false,
  error = false,
}: SharedProps & {
  values: string[];
  onChange: (values: string[]) => void;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const containerRef = useRef<HTMLDivElement>(null);
  const searchRef = useRef<HTMLInputElement>(null);
  const listboxId = useId();

  useEffect(() => {
    if (!open) return;
    searchRef.current?.focus();
    const onPointerDown = (e: MouseEvent) => {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    document.addEventListener("mousedown", onPointerDown);
    document.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("mousedown", onPointerDown);
      document.removeEventListener("keydown", onKeyDown);
    };
  }, [open]);

  const selectedOptions = options.filter((opt) => values.includes(opt.value));
  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return options;
    return options.filter(
      (opt) => opt.label.toLowerCase().includes(q) || opt.value.toLowerCase().includes(q)
    );
  }, [options, query]);

  const toggle = (val: string) => {
    if (values.includes(val)) {
      onChange(values.filter((v) => v !== val));
    } else {
      onChange([...values, val]);
    }
  };

  return (
    <div ref={containerRef} className="space-y-2">
      <div className="relative">
        <button
          id={id}
          type="button"
          disabled={disabled}
          aria-haspopup="listbox"
          aria-expanded={open}
          aria-controls={listboxId}
          onClick={() => {
            setOpen((prev) => !prev);
            setQuery("");
          }}
          className={cn(
            "min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface text-hd-small text-hd-text-primary focus-visible:outline-hd-focus-ring flex w-full items-center justify-between gap-2 border px-3 text-start transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-50",
            error && "border-hd-danger"
          )}
        >
          <span
            className={cn(
              "truncate",
              selectedOptions.length === 0 && "text-hd-text-secondary"
            )}
          >
            {selectedOptions.length > 0
              ? selectedOptions.map((o) => o.label).join(", ")
              : placeholder}
          </span>
          <ChevronDown
            aria-hidden="true"
            className={cn("h-4 w-4 shrink-0 transition-transform", open && "rotate-180")}
          />
        </button>

        {open && (
          <div className="rounded-hd-field border-hd-border bg-hd-surface shadow-clinical-2 absolute z-40 mt-1 w-full border p-2">
            <div className="relative mb-2">
              <Search
                aria-hidden="true"
                className="text-hd-text-secondary pointer-events-none absolute start-2.5 top-1/2 h-4 w-4 -translate-y-1/2"
              />
              <Input
                ref={searchRef}
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder={searchPlaceholder}
                aria-label={searchPlaceholder}
                className="ps-8"
              />
            </div>
            <ul
              id={listboxId}
              role="listbox"
              aria-multiselectable="true"
              className="max-h-56 overflow-y-auto overscroll-contain py-1"
            >
              {filtered.length === 0 ? (
                <li className="text-hd-caption text-hd-text-secondary px-3 py-2">
                  {emptyText}
                </li>
              ) : (
                filtered.map((opt) => {
                  const isSelected = values.includes(opt.value);
                  return (
                    <li key={opt.value} role="option" aria-selected={isSelected}>
                      <button
                        type="button"
                        onClick={() => toggle(opt.value)}
                        className={cn(
                          "min-h-hd-target rounded-hd-field text-hd-small flex w-full items-center justify-between gap-2 px-3 py-2 text-start transition-colors",
                          isSelected
                            ? "bg-hd-primary/10 text-hd-primary dark:bg-hd-secondary/20 dark:text-hd-text-primary font-semibold"
                            : "text-hd-text-primary hover:bg-hd-surface-muted"
                        )}
                      >
                        <span className="truncate">{opt.label}</span>
                        {isSelected && (
                          <Check aria-hidden="true" className="h-4 w-4 shrink-0" />
                        )}
                      </button>
                    </li>
                  );
                })
              )}
            </ul>
          </div>
        )}
      </div>

      {selectedOptions.length > 0 && (
        <div className="flex flex-wrap gap-1.5">
          {selectedOptions.map((opt) => (
            <button
              key={opt.value}
              type="button"
              disabled={disabled}
              onClick={() => toggle(opt.value)}
              className="rounded-hd-pill border-hd-border bg-hd-surface-muted text-hd-caption text-hd-text-primary hover:border-hd-danger inline-flex min-h-8 items-center gap-1 border px-2.5 py-0.5 font-medium"
            >
              <span>{opt.label}</span>
              <X aria-hidden="true" className="h-3.5 w-3.5" />
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
