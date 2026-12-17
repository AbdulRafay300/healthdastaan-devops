import Link from "next/link";
import type { ComponentProps } from "react";
import { buttonClassName, type ButtonProps } from "./button";

export function ButtonLink({
  variant,
  size,
  className,
  ...props
}: ComponentProps<typeof Link> & Pick<ButtonProps, "variant" | "size">) {
  return <Link className={buttonClassName({ variant, size, className })} {...props} />;
}
