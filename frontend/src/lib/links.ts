import type { Filters } from "./types";

type Overrides = { team?: number | null };

export function stateHref(code: string, filters: Filters, overrides: Overrides = {}): string {
  const params = new URLSearchParams();
  if (filters.scope !== "all") params.set("scope", filters.scope);
  for (const league of filters.leagues) params.append("leagues", league);
  const team = "team" in overrides ? overrides.team : filters.team_id;
  if (team != null) params.set("team", String(team));
  params.set("from", filters.from);
  params.set("to", filters.to);
  return `/states/${code.toLowerCase()}?${params.toString()}`;
}
