// @vitest-environment node
import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { STATES, findState, statesByName } from "./states";

describe("STATES", () => {
  it("matches the states the Rails API knows", () => {
    const ruby = readFileSync(new URL("../../../app/models/us_state.rb", import.meta.url), "utf8");
    const railsStates = [...ruby.matchAll(/new\('([A-Z]{2})', '([^']+)'/g)].map(([, code, name]) => ({ code, name }));

    expect(railsStates).toHaveLength(51);
    expect(STATES).toEqual(railsStates);
  });
});

describe("findState", () => {
  it("finds a state by code in any case", () => {
    expect(findState("ny")?.name).toBe("New York");
    expect(findState("DC")?.name).toBe("District of Columbia");
    expect(findState("zz")).toBeUndefined();
    expect(findState(null)).toBeUndefined();
  });
});

describe("statesByName", () => {
  it("sorts by name", () => {
    expect(statesByName().map((state) => state.code).slice(0, 3)).toEqual(["AL", "AK", "AZ"]);
  });
});
