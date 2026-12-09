import { describe, expect, it } from "vitest";
import { buildScheduleUrl } from "./api";

describe("buildScheduleUrl", () => {
  it("passes every selected league as leagues[] so Rails keeps all of them", () => {
    const url = buildScheduleUrl("NY", { leagues: ["nfl", "nba"], scope: "teams" }, "http://web:6003");

    expect(url.origin).toBe("http://web:6003");
    expect(url.pathname).toBe("/api/states/ny");
    expect(url.searchParams.getAll("leagues[]")).toEqual(["nfl", "nba"]);
    expect(url.searchParams.get("scope")).toBe("teams");
  });

  it("accepts a single league", () => {
    const url = buildScheduleUrl("ny", { leagues: "mlb" }, "http://web:6003");

    expect(url.searchParams.getAll("leagues[]")).toEqual(["mlb"]);
  });

  it("leaves out empty and unknown params", () => {
    const url = buildScheduleUrl("ny", { from: "", to: "2026-12-31", other: "x", team: ["1", "2"] }, "http://web:6003");

    expect(url.search).toBe("?to=2026-12-31");
  });
});
