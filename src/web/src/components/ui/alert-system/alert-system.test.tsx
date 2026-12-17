import { NextIntlClientProvider } from "next-intl";
import messages from "../../../../messages/en.json";
import "@testing-library/jest-dom/vitest";
import { render, screen, fireEvent, act } from "@testing-library/react";
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { AlertProvider, useAlert } from "./index";

function TestComponent() {
  const alert = useAlert();

  return (
    <div>
      <button
        onClick={() => alert.success("Action Succeeded", "Operation finished cleanly")}
      >
        Trigger Success
      </button>
      <button onClick={() => alert.error("Action Failed", "Something broke")}>
        Trigger Error
      </button>
      <button onClick={() => alert.warning("Warning Caution", "Check inputs")}>
        Trigger Warning
      </button>
      <button onClick={() => alert.info("Information Notice", "Background task active")}>
        Trigger Info
      </button>
      <button onClick={() => alert.clear()}>Clear All</button>
    </div>
  );
}

describe("HealthDastaan Alert System", () => {
  beforeEach(() => {
    vi.useFakeTimers();
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("renders success alert with title and message", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <TestComponent />
        </AlertProvider>
      </NextIntlClientProvider>
    );

    fireEvent.click(screen.getByText("Trigger Success"));

    expect(screen.getByText("Action Succeeded")).toBeInTheDocument();
    expect(screen.getByText("Operation finished cleanly")).toBeInTheDocument();
  });

  it("renders error alert with assertive role", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <TestComponent />
        </AlertProvider>
      </NextIntlClientProvider>
    );

    fireEvent.click(screen.getByText("Trigger Error"));

    expect(screen.getByRole("alert")).toBeInTheDocument();
    expect(screen.getByText("Action Failed")).toBeInTheDocument();
  });

  it("dismisses an alert when close button is clicked", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <TestComponent />
        </AlertProvider>
      </NextIntlClientProvider>
    );

    fireEvent.click(screen.getByText("Trigger Info"));
    expect(screen.getByText("Information Notice")).toBeInTheDocument();

    const closeBtn = screen.getByLabelText("Dismiss alert");
    fireEvent.click(closeBtn);

    expect(screen.queryByText("Information Notice")).not.toBeInTheDocument();
  });

  it("auto-dismisses alert after duration elapses", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <TestComponent />
        </AlertProvider>
      </NextIntlClientProvider>
    );

    fireEvent.click(screen.getByText("Trigger Success"));
    expect(screen.getByText("Action Succeeded")).toBeInTheDocument();

    // Advance timers past default 4500ms duration
    act(() => {
      vi.advanceTimersByTime(5000);
    });

    expect(screen.queryByText("Action Succeeded")).not.toBeInTheDocument();
  });

  it("clears all alerts on clear() call", () => {
    render(
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <TestComponent />
        </AlertProvider>
      </NextIntlClientProvider>
    );

    fireEvent.click(screen.getByText("Trigger Success"));
    fireEvent.click(screen.getByText("Trigger Warning"));

    expect(screen.getByText("Action Succeeded")).toBeInTheDocument();
    expect(screen.getByText("Warning Caution")).toBeInTheDocument();

    fireEvent.click(screen.getByText("Clear All"));

    expect(screen.queryByText("Action Succeeded")).not.toBeInTheDocument();
    expect(screen.queryByText("Warning Caution")).not.toBeInTheDocument();
  });
});
