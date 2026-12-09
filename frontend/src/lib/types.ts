export type Scope = "all" | "venue" | "teams";

export type League = {
  key: string;
  name: string;
  short_name: string;
  level: "pro" | "ncaa";
};

export type GameSide = {
  team_id: number | null;
  name: string;
  score: number | null;
  in_state: boolean;
};

export type GameStatus = "scheduled" | "in_progress" | "final" | "postponed" | "canceled" | "suspended";

export type Game = {
  id: number;
  league: string;
  league_short_name: string;
  starts_at: string;
  time_label: string;
  time_tbd: boolean;
  status: GameStatus;
  status_detail: string | null;
  season_type_label: string | null;
  neutral_site: boolean;
  away: GameSide;
  home: GameSide;
  venue: { name: string; location: string } | null;
};

export type Filters = {
  scope: Scope;
  leagues: string[];
  team_id: number | null;
  from: string;
  to: string;
};

export type Schedule = {
  state: { code: string; name: string };
  filters: Filters;
  team: { id: number; name: string } | null;
  leagues: League[];
  teams_by_league: { league: string; league_name: string; teams: { id: number; name: string }[] }[];
  days: { date: string; games: Game[] }[];
  last_updated_at: string | null;
};

export type SearchParams = { [key: string]: string | string[] | undefined };
