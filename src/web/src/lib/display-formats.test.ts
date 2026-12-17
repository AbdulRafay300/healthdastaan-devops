import { describe, expect, it } from "vitest";
import {
  addDaysToPktDayKey,
  buildBulkSlotPayloads,
  formatCurrencyPkr,
  formatDate,
  formatPakistanDateTime,
  formatPakistanPhone,
  formatPakistanTimeRange,
  formatVitalValue,
  getPakistanDayKey,
  getPakistanWeekDays,
  getPakistanWeekStart,
  maskContactNumber,
  pakistanWallClockToIsoUtc,
} from "./display-formats";

describe("display formats", () => {
  it("keeps calendar dates stable and converts timestamps to Pakistan time", () => {
    expect(formatDate("2026-12-05", "en")).toBe("05 Dec 2026");
    expect(formatDate("2026-12-05T20:00:00Z", "en")).toBe("06 Dec 2026");
    expect(formatDate("2026-12-05", "ur")).toMatch(/^05 .* 2026$/);
  });

  it("formats phone numbers and never reveals a saved national identifier", () => {
    expect(formatPakistanPhone("03001234567")).toBe("+92 300 1234567");
    expect(maskContactNumber("+923001234567")).toBe("+92 3XX XXXXX67");
    expect(maskContactNumber("12345-1234567-3")).toBe("XXXXX-XXXXXXX-3");
    expect(maskContactNumber("XXXXX-XXXXXXX-X")).toBe("XXXXX-XXXXXXX-X");
    expect(maskContactNumber("test@example.test")).toBe("test@example.test");
  });

  it("formats PKR fees in English and Urdu and returns em-dash for empty amounts", () => {
    expect(formatCurrencyPkr(1500, "en")).toBe("Rs 1,500");
    expect(formatCurrencyPkr(2500, "ur")).toBe("2,500 روپے");
    expect(formatCurrencyPkr(100, "en", "USD")).toBe("USD 100");
    expect(formatCurrencyPkr(null, "en")).toBe("—");
    expect(formatCurrencyPkr(undefined, "en")).toBe("—");
  });

  it("handles Asia/Karachi week math, UTC conversion, and bulk slot generation", () => {
    // 2026-12-10T20:00:00Z is 2026-12-11 01:00 AM in Asia/Karachi (+05:00)
    expect(getPakistanDayKey("2026-12-10T20:00:00Z")).toBe("2026-12-11");
    expect(addDaysToPktDayKey("2026-12-31", 1)).toBe("2027-01-01");

    // 2026-12-10 is Thursday -> Monday-start week is 2026-12-07
    expect(getPakistanWeekStart("2026-12-10")).toBe("2026-12-07");
    expect(getPakistanWeekDays("2026-12-07")).toEqual([
      "2026-12-07",
      "2026-12-08",
      "2026-12-09",
      "2026-12-10",
      "2026-12-11",
      "2026-12-12",
      "2026-12-13",
    ]);

    const startIso = pakistanWallClockToIsoUtc("2026-12-10", "09:00");
    const endIso = pakistanWallClockToIsoUtc("2026-12-10", "10:00");
    expect(startIso).toBe("2026-12-10T04:00:00.000Z");
    expect(endIso).toBe("2026-12-10T05:00:00.000Z");

    const range = formatPakistanTimeRange(startIso, endIso, "en");
    expect(range).toContain("PKT");
    expect(range).toContain("9:00");
    expect(range).toContain("10:00");

    const bulk = buildBulkSlotPayloads({
      dayKey: "2026-12-10",
      startTimeHHMM: "09:00",
      endTimeHHMM: "10:15",
      intervalMinutes: 30,
      slotType: "online",
      meetingLink: "https://meet.example/room-1",
    });
    expect(bulk).toHaveLength(2);
    expect(bulk[0]).toEqual({
      startTime: "2026-12-10T04:00:00.000Z",
      endTime: "2026-12-10T04:30:00.000Z",
      slotType: "online",
      meetingLink: "https://meet.example/room-1",
    });
    expect(bulk[1]).toEqual({
      startTime: "2026-12-10T04:30:00.000Z",
      endTime: "2026-12-10T05:00:00.000Z",
      slotType: "online",
      meetingLink: "https://meet.example/room-1",
    });

    expect(
      buildBulkSlotPayloads({
        dayKey: "2026-12-10",
        startTimeHHMM: "10:00",
        endTimeHHMM: "09:00",
        intervalMinutes: 30,
        slotType: "in_person",
      })
    ).toEqual([]);
  });

  it("formats component vitals such as Blood Pressure 120/80 mmHg and PKT timestamps", () => {
    expect(
      formatVitalValue({
        code: "85354-9",
        unit: "mmHg",
        valueNumeric: null,
        valueString: null,
        components: [
          { code: "8480-6", valueNumeric: 120, unit: "mmHg" },
          { code: "8462-4", valueNumeric: 80, unit: "mmHg" },
        ],
      })
    ).toBe("120/80 mmHg");
    expect(formatVitalValue({ valueNumeric: 98.6, unit: "F" })).toBe("98.6 F");
    expect(formatVitalValue({ valueString: "Normal" })).toBe("Normal");
    expect(formatVitalValue({})).toBe("—");
    expect(formatPakistanDateTime("2026-12-15T06:00:00Z", "en")).toContain("PKT");
  });
});
