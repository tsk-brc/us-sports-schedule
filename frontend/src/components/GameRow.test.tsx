import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import type { Game } from "@/lib/types";
import { GameRow } from "./GameRow";

const game: Game = {
  id: 1,
  league: "nfl",
  league_short_name: "NFL",
  starts_at: "2026-12-13T18:00:00Z",
  time_label: "1:00 PM ET",
  time_tbd: false,
  status: "scheduled",
  status_detail: null,
  season_type_label: null,
  neutral_site: false,
  away: { team_id: 2, name: "Kansas City Chiefs", score: null, in_state: false },
  home: { team_id: 1, name: "New York Giants", score: null, in_state: true },
  venue: { name: "MetLife Stadium", location: "East Rutherford, NJ" },
};

describe("GameRow", () => {
  it("shows the time, league, matchup and venue", () => {
    render(<GameRow game={game} />);

    expect(screen.getByText("1:00 PM ET")).toBeTruthy();
    expect(screen.getByText("NFL")).toBeTruthy();
    expect(screen.getByText("@")).toBeTruthy();
    expect(screen.getByText("MetLife Stadium · East Rutherford, NJ")).toBeTruthy();
    expect(screen.queryByText("Final")).toBeNull();
  });

  it("makes the teams of the state bold", () => {
    render(<GameRow game={game} />);

    expect(screen.getByText("New York Giants").className).toContain("fw-bold");
    expect(screen.getByText("Kansas City Chiefs").className).not.toContain("fw-bold");
  });

  it("shows scores and the status of a finished game", () => {
    render(
      <GameRow
        game={{ ...game, status: "final", home: { ...game.home, score: 24 }, away: { ...game.away, score: 17 } }}
      />,
    );

    expect(screen.getByText("Final")).toBeTruthy();
    expect(screen.getByText("24")).toBeTruthy();
    expect(screen.getByText("17")).toBeTruthy();
  });

  it("uses vs and badges for a neutral-site postseason game with a TBD opponent", () => {
    render(
      <GameRow
        game={{
          ...game,
          neutral_site: true,
          season_type_label: "Postseason",
          time_label: "TBD",
          away: { team_id: null, name: "TBD", score: null, in_state: false },
          venue: null,
        }}
      />,
    );

    expect(screen.getByText("vs")).toBeTruthy();
    expect(screen.getByText("Neutral site")).toBeTruthy();
    expect(screen.getByText("Postseason")).toBeTruthy();
    expect(screen.getAllByText("TBD")).toHaveLength(2);
  });

  it("shows the detail of a live game on hover", () => {
    render(<GameRow game={{ ...game, status: "in_progress", status_detail: "Q3 5:21" }} />);

    expect(screen.getByText("Live").getAttribute("title")).toBe("Q3 5:21");
  });
});
