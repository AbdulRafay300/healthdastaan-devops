import { NextIntlClientProvider } from "next-intl";
import messages from "../../../messages/en.json";
import { render, screen } from "@testing-library/react";
import { expect, it, vi } from "vitest";
import { DashboardCounts } from "./dashboard-counts";
import { apiClient } from "@/lib/api-client";

vi.mock("@/lib/api-client", () => ({
  apiClient: vi.fn(),
  getUserFacingErrorMessage: () => "We could not load dashboard data.",
}));

it("shows a paginated total, an empty list, and an error without inventing counts", async () => {
  vi.mocked(apiClient).mockImplementation(async <T,>(path: string) => {
    if (path === "/v1/shared/patients")
      return { data: [{ id: "test" }], meta: { total: 42 } } as T;
    if (path === "/v1/consents/received") return [] as T;
    throw new Error("fixture outage");
  });
  render(
    <NextIntlClientProvider locale="en" messages={messages}>
      <DashboardCounts title="Organization workspace" organization />
    </NextIntlClientProvider>
  );
  expect(await screen.findByText("42")).toBeInTheDocument();
  expect(await screen.findByText("No records.")).toBeInTheDocument();
  expect(await screen.findByRole("alert")).toHaveTextContent(
    "We could not load dashboard data."
  );
  expect(screen.getByRole("link", { name: "Open" })).toHaveAttribute(
    "href",
    "/org/audits"
  );
  expect(screen.queryByText("100%")).not.toBeInTheDocument();
});
