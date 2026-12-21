import { NextIntlClientProvider } from "next-intl";
import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import messages from "../../../messages/en.json";
import { PublicFooter } from "./PublicFooter";

vi.mock("next/link", () => ({
  default: ({
    children,
    href,
    ...props
  }: React.AnchorHTMLAttributes<HTMLAnchorElement> & { href: string }) => (
    <a href={href} {...props}>
      {children}
    </a>
  ),
}));

describe("PublicFooter", () => {
  it("shows the current public application version", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <PublicFooter />
      </NextIntlClientProvider>
    );

    expect(screen.getByText("App Version: v1.0.3 - Live Change Verified")).toBeInTheDocument();
  });
});
