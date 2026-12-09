import Link from "next/link";
import { Filters } from "@/components/Filters";
import { GameRow } from "@/components/GameRow";
import { TeamList } from "@/components/TeamList";
import { fetchSchedule } from "@/lib/api";
import { formatDay, formatShortDate, formatUpdatedAt } from "@/lib/format";
import { stateHref } from "@/lib/links";
import type { UsState } from "@/lib/states";
import type { SearchParams } from "@/lib/types";

type Props = { state: UsState; searchParams: Promise<SearchParams> };

export async function StateSchedule({ state, searchParams }: Props) {
  const schedule = await fetchSchedule(state.code, await searchParams);
  const { filters, days, team } = schedule;

  return (
    <div className="row g-4">
      <div className="col-lg-8">
        <Filters code={state.code} stateName={state.name} filters={filters} leagues={schedule.leagues} />

        {team && (
          <div className="alert alert-info d-flex justify-content-between align-items-center">
            <span>
              Showing games of <strong>{team.name}</strong>
            </span>
            <Link href={stateHref(state.code, filters, { team: null })} className="alert-link">
              Show all games
            </Link>
          </div>
        )}

        {days.length === 0 && (
          <p className="text-body-secondary">
            No games from {formatShortDate(filters.from)} to {formatShortDate(filters.to, { withYear: true })}.
          </p>
        )}

        {days.map((day) => (
          <section key={day.date} className="mb-4">
            <h2 className="h6 text-uppercase text-body-secondary mb-2">{formatDay(day.date)}</h2>
            <ul className="list-group">
              {day.games.map((game) => (
                <GameRow key={game.id} game={game} />
              ))}
            </ul>
          </section>
        ))}

        {schedule.last_updated_at && (
          <p className="small text-body-secondary">Last updated {formatUpdatedAt(schedule.last_updated_at)}.</p>
        )}
      </div>

      <div className="col-lg-4">
        <TeamList schedule={schedule} />
      </div>
    </div>
  );
}
