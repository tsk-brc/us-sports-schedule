import { describe, expect, it } from "vitest";
import { formatDay, formatShortDate, formatUpdatedAt } from "./format";

describe("formatDay", () => {
  it("keeps the date even when the server runs behind UTC", () => {
    expect(formatDay("2026-12-13")).toBe("Sunday, December 13, 2026");
  });
});

describe("formatShortDate", () => {
  it("shows the month and day, with the year when asked", () => {
    expect(formatShortDate("2026-12-09")).toBe("Dec 9");
    expect(formatShortDate("2026-12-22", { withYear: true })).toBe("Dec 22, 2026");
  });
});

describe("formatUpdatedAt", () => {
  it("shows the time in Eastern time", () => {
    expect(formatUpdatedAt("2026-12-09T11:21:51Z")).toBe("Dec 9, 2026 6:21 AM ET");
    expect(formatUpdatedAt("2026-07-04T23:05:00Z")).toBe("Jul 4, 2026 7:05 PM ET");
  });
});
