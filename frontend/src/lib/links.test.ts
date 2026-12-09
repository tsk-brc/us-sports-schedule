import { describe, expect, it } from "vitest";
import { stateHref } from "./links";
import type { Filters } from "./types";

const filters: Filters = { scope: "venue", leagues: ["nfl", "nba"], team_id: 3, from: "2026-12-09", to: "2026-12-22" };

describe("stateHref", () => {
  it("keeps the filters", () => {
    expect(stateHref("NY", filters)).toBe(
      "/states/ny?scope=venue&leagues=nfl&leagues=nba&team=3&from=2026-12-09&to=2026-12-22",
    );
  });

  it("changes or drops the team", () => {
    expect(stateHref("ny", filters, { team: 7 })).toContain("team=7");
    expect(stateHref("ny", filters, { team: null })).not.toContain("team=");
  });

  it("leaves out the default scope", () => {
    expect(stateHref("ny", { ...filters, scope: "all", leagues: [], team_id: null })).toBe(
      "/states/ny?from=2026-12-09&to=2026-12-22",
    );
  });
});
