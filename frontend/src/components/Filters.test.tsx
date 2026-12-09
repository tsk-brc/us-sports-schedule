import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import type { League } from "@/lib/types";
import { Filters } from "./Filters";

const leagues: League[] = [
  { key: "nfl", name: "NFL", short_name: "NFL", level: "pro" },
  { key: "ncaaf", name: "College Football", short_name: "NCAAF", level: "ncaa" },
];

function renderFilters(teamId: number | null = null) {
  return render(
    <Filters
      code="NY"
      stateName="New York"
      leagues={leagues}
      filters={{ scope: "venue", leagues: ["ncaaf"], team_id: teamId, from: "2026-12-09", to: "2026-12-22" }}
    />,
  );
}

describe("Filters", () => {
  it("submits to the state page with GET", () => {
    const { container } = renderFilters();
    const form = container.querySelector("form");

    expect(form?.getAttribute("action")).toBe("/states/ny");
    expect(form?.getAttribute("method")).toBe("get");
  });

  it("checks the current filters", () => {
    renderFilters();

    expect((screen.getByLabelText("Played in New York") as HTMLInputElement).checked).toBe(true);
    expect((screen.getByLabelText("College Football") as HTMLInputElement).checked).toBe(true);
    expect((screen.getByLabelText("NFL") as HTMLInputElement).checked).toBe(false);
    expect((screen.getByLabelText("From") as HTMLInputElement).value).toBe("2026-12-09");
  });

  it("names every league checkbox leagues", () => {
    renderFilters();

    expect(screen.getAllByRole("checkbox").map((box) => box.getAttribute("name"))).toEqual(["leagues", "leagues"]);
  });

  it("keeps the selected team", () => {
    const { container } = renderFilters(5);

    expect(container.querySelector('input[name="team"]')?.getAttribute("value")).toBe("5");
  });
});
