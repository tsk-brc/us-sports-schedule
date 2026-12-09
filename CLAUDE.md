# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
docker compose up -d                                        # db + web (API, localhost:6003) + jobs (Solid Queue) + frontend (Next.js, localhost:6004)
docker compose exec web bin/rails schedules:sync            # Import schedules now (DAYS_BACK=1 DAYS_AHEAD=60)
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec   # Run all tests (PostgreSQL runs only in Docker)
bundle exec rubocop                                         # Lint
bin/ci                                                      # Lint, security audits, and tests (same checks as CI)
cd frontend && npm run lint && npm run typecheck && npm test   # Frontend checks (Vitest)
```

`frontend/AGENTS.md`: this Next.js version differs from older training data; read `frontend/node_modules/next/dist/docs/` before writing frontend code.

## Architecture

Rails 8.1 (API only) + PostgreSQL, and a Next.js 16 frontend. Three processes: `web` (JSON API under `/api`), `jobs` (Solid Queue, runs `config/recurring.yml`) and `frontend` (renders the screens). Development also uses Solid Queue with a separate queue database.

### Frontend

- Server Components call Rails from the server (`API_BASE_URL`, `http://web:6003` in Docker); the browser never calls Rails, so there is no CORS. Rails allows the `web` host in development for this.
- Cache Components is on: `params`, `searchParams` and the API fetch must stay inside `<Suspense>`. The shell is sent before the page runs, so `notFound()` in a page keeps HTTP 200; `src/proxy.ts` returns the 404 for unknown states instead.
- `frontend/src/lib/states.ts` duplicates `UsState::ALL` so all state pages are prerendered without Rails; `states.test.ts` fails if the two lists drift.
- Page URLs use `leagues=nfl&leagues=nba`; `buildScheduleUrl` turns them into `leagues[]` for Rails, which otherwise keeps only the last one.
- Serializers in `app/serializers` define the JSON; `frontend/src/lib/types.ts` mirrors them.

### Data flow

- `SyncSchedulesJob` loops over leagues × days (days counted in Eastern time) and calls `ScheduleImporter#import(league, date)`. A failure on one day is collected and raised at the end, so the other days still import. It ends with `Team.refresh_home_locations!`.
- `ScheduleImporter` fetches one ESPN day per league (`Espn::Client#scoreboard`; date ranges return 400), merges the ESPN groups (FBS 80 + FCS 81 for football, 50 for D1 basketball), upserts venues/teams/games, then deletes games of that league whose `source_date` is that day but are no longer listed.
- `VenueLocation.from_espn` normalizes ESPN addresses ("OH", "Maryland", or "Houston, Texas" in the city for soccer) into a US state code, country and IANA time zone. Canada, US territories and overseas venues get no state.

### Domain

- `League` and `UsState` are static `Data` registries, not tables. `UsState` includes D.C.
- `Team.home_state` is derived from the most common state of non-neutral home games (Canadian teams get country Canada and no state). `Team::ADDITIONAL_STATES` adds the state in a team's name (e.g. NY for the Giants, who play in NJ).
- `Game.local_date` is the date in the venue time zone; games with a TBD time (`time_tbd`) use Eastern time because ESPN stores midnight ET for them.
- `StateSchedule` builds a state's schedule: games played in the state, games of the state's teams, or both. `Api::StatesController` renders it through `StateScheduleSerializer`.

### Key patterns

- RuboCop's `Rails/FindEach` autocorrect breaks `League`/`UsState` (plain arrays): don't name their methods `where`/`all` + `each` chains that the cop matches.
- Factories prefix external ids (`team-1`) so they never collide with ESPN ids used in importer specs.
