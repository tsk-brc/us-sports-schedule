class StateScheduleSerializer
  def initialize(schedule)
    @schedule = schedule
  end

  def as_json(*)
    {
      state: { code: state.code, name: state.name },
      filters: filters,
      team: @schedule.team && { id: @schedule.team.id, name: @schedule.team.name },
      leagues: League.all.map { |league| league.to_h.slice(:key, :name, :short_name, :level) },
      teams_by_league: teams_by_league,
      days: days,
      last_updated_at: Game.maximum(:updated_at)&.iso8601
    }
  end

  private

  def state = @schedule.state

  def filters
    {
      scope: @schedule.scope,
      leagues: @schedule.league_keys,
      team_id: @schedule.team&.id,
      from: @schedule.from.iso8601,
      to: @schedule.to.iso8601
    }
  end

  def teams_by_league
    @schedule.teams_by_league.map do |league_key, teams|
      { league: league_key, league_name: League.find(league_key).name,
        teams: teams.map { |team| { id: team.id, name: team.name } } }
    end
  end

  def days
    @schedule.games_by_date.map do |date, games|
      { date: date.iso8601, games: games.map { GameSerializer.new(it, state:).as_json } }
    end
  end
end
