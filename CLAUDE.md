# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
docker compose up -d                                        # db + web (localhost:6003) + jobs (Solid Queue)
docker compose exec web bin/rails schedules:sync            # Import schedules now (DAYS_BACK=1 DAYS_AHEAD=60)
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec   # Run all tests (PostgreSQL runs only in Docker)
bundle exec rubocop                                         # Lint
bin/ci                                                      # Lint, security audits, and tests (same checks as CI)
```

## Architecture

Rails 8.1 + PostgreSQL. Two processes: `web` (the screen) and `jobs` (Solid Queue, runs `config/recurring.yml`). Development also uses Solid Queue with a separate queue database.

### Data flow

- `SyncSchedulesJob` loops over leagues × days (days counted in Eastern time) and calls `ScheduleImporter#import(league, date)`. A failure on one day is collected and raised at the end, so the other days still import. It ends with `Team.refresh_home_locations!`.
- `ScheduleImporter` fetches one ESPN day per league (`Espn::Client#scoreboard`; date ranges return 400), merges the ESPN groups (FBS 80 + FCS 81 for football, 50 for D1 basketball), upserts venues/teams/games, then deletes games of that league whose `source_date` is that day but are no longer listed.
- `VenueLocation.from_espn` normalizes ESPN addresses ("OH", "Maryland", or "Houston, Texas" in the city for soccer) into a US state code, country and IANA time zone. Canada, US territories and overseas venues get no state.

### Domain

- `League` and `UsState` are static `Data` registries, not tables. `UsState` includes D.C.
- `Team.home_state` is derived from the most common state of non-neutral home games (Canadian teams get country Canada and no state). `Team::ADDITIONAL_STATES` adds the state in a team's name (e.g. NY for the Giants, who play in NJ).
- `Game.local_date` is the date in the venue time zone; games with a TBD time (`time_tbd`) use Eastern time because ESPN stores midnight ET for them.
- `StateSchedule` builds a state page: games played in the state, games of the state's teams, or both.

### Key patterns

- RuboCop's `Rails/FindEach` autocorrect breaks `League`/`UsState` (plain arrays): don't name their methods `where`/`all` + `each` chains that the cop matches.
- Factories prefix external ids (`team-1`) so they never collide with ESPN ids used in importer specs.
