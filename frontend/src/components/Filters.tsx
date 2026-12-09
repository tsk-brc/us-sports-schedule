import Link from "next/link";
import { Fragment } from "react";
import type { Filters as FilterValues, League } from "@/lib/types";

type Props = { code: string; stateName: string; filters: FilterValues; leagues: League[] };

const LEVEL_LABELS = { pro: "Pro", ncaa: "NCAA" } as const;

// JavaScriptなしでも絞り込めるよう、GETのフォームでURLに条件を載せる
export function Filters({ code, stateName, filters, leagues }: Props) {
  const scopes = [
    { value: "all", label: "All games" },
    { value: "venue", label: `Played in ${stateName}` },
    { value: "teams", label: `${stateName} teams` },
  ];
  const levels = (["pro", "ncaa"] as const).map((level) => ({
    level,
    leagues: leagues.filter((league) => league.level === level),
  }));

  return (
    <form method="get" action={`/states/${code.toLowerCase()}`} className="card card-body mb-4">
      {filters.team_id != null && <input type="hidden" name="team" value={filters.team_id} />}

      <div className="mb-3">
        <div className="btn-group flex-wrap" role="group" aria-label="Which games">
          {scopes.map(({ value, label }) => (
            <Fragment key={value}>
              <input
                type="radio"
                className="btn-check"
                name="scope"
                id={`scope_${value}`}
                value={value}
                defaultChecked={filters.scope === value}
                autoComplete="off"
              />
              <label className="btn btn-outline-primary btn-sm" htmlFor={`scope_${value}`}>
                {label}
              </label>
            </Fragment>
          ))}
        </div>
      </div>

      <div className="mb-3">
        {levels.map(({ level, leagues: levelLeagues }) => (
          <div key={level} className="mb-1">
            <span className="small text-body-secondary me-2">{LEVEL_LABELS[level]}</span>
            {levelLeagues.map((league) => (
              <div key={league.key} className="form-check form-check-inline">
                <input
                  type="checkbox"
                  className="form-check-input"
                  name="leagues"
                  id={`league_${league.key}`}
                  value={league.key}
                  defaultChecked={filters.leagues.includes(league.key)}
                />
                <label className="form-check-label" htmlFor={`league_${league.key}`}>
                  {league.name}
                </label>
              </div>
            ))}
          </div>
        ))}
      </div>

      <div className="row g-2 align-items-end">
        <div className="col-sm-4">
          <label className="form-label small" htmlFor="from">
            From
          </label>
          <input type="date" className="form-control form-control-sm" id="from" name="from" defaultValue={filters.from} />
        </div>
        <div className="col-sm-4">
          <label className="form-label small" htmlFor="to">
            To
          </label>
          <input type="date" className="form-control form-control-sm" id="to" name="to" defaultValue={filters.to} />
        </div>
        <div className="col-sm-4 d-flex gap-2">
          <button type="submit" className="btn btn-primary btn-sm">
            Apply
          </button>
          <Link href={`/states/${code.toLowerCase()}`} className="btn btn-link btn-sm">
            Reset
          </Link>
        </div>
      </div>
    </form>
  );
}
