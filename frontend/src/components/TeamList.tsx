import Link from "next/link";
import { stateHref } from "@/lib/links";
import type { Schedule } from "@/lib/types";

export function TeamList({ schedule }: { schedule: Schedule }) {
  const { state, filters, teams_by_league: teamsByLeague } = schedule;
  return (
    <div className="card">
      <div className="card-header fw-semibold">{state.name} teams</div>
      {teamsByLeague.length === 0 && <div className="card-body small text-body-secondary">No teams found yet.</div>}
      {teamsByLeague.map(({ league, league_name: leagueName, teams }) => (
        <div key={league} className="card-body border-top py-2">
          <div className="small text-body-secondary mb-1">{leagueName}</div>
          <ul className="list-unstyled mb-0">
            {teams.map((team) => (
              <li key={team.id}>
                <Link
                  href={stateHref(state.code, filters, { team: team.id })}
                  className={filters.team_id === team.id ? "fw-semibold" : undefined}
                >
                  {team.name}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      ))}
    </div>
  );
}
