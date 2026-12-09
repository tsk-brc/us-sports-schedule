class StateSchedule
  SCOPES = %w[all venue teams].freeze
  DEFAULT_DAYS = 14
  # ページを分けずに全件を出すので、上限を上げるときは試合の多い州・時期の表示を確かめる
  MAX_DAYS = 31

  attr_reader :state, :scope, :league_keys, :team, :from, :to

  def initialize(state:, params: {}, today: Time.find_zone(VenueLocation::DEFAULT_TIME_ZONE).today)
    @state = state
    @scope = SCOPES.include?(params[:scope]) ? params[:scope] : 'all'
    @league_keys = Array(params[:leagues]).map(&:to_s) & League.keys
    @team = teams.find_by(id: params[:team]) if params[:team].present?
    @from, @to = date_range(params, today)
  end

  def teams
    Team.associated_with(state.code)
  end

  def teams_by_league
    teams.order(:name).group_by(&:league).sort_by { |key, _| League.keys.index(key) }
  end

  def games
    relation = Game.left_joins(:venue).where(local_date: from..to)
    relation = relation.where(league: league_keys) if league_keys.any?
    relation = team ? relation.involving(team.id) : scoped(relation)
    relation.includes(:home_team, :away_team, :venue).chronological
  end

  def games_by_date
    games.group_by(&:local_date)
  end

  def filter_params
    { scope:, leagues: league_keys.presence, team: team&.id, from:, to: }.compact
  end

  private

  def scoped(relation)
    case scope
    when 'venue' then relation.played_in(state.code)
    when 'teams' then relation.involving(teams.select(:id))
    else relation.played_in(state.code).or(relation.involving(teams.select(:id)))
    end
  end

  def date_range(params, today)
    from = parse_date(params[:from]) || today
    to = parse_date(params[:to])
    to = from + (DEFAULT_DAYS - 1) if to.nil? || to < from
    [from, [to, from + (MAX_DAYS - 1)].min]
  end

  def parse_date(value)
    Date.iso8601(value.to_s)
  rescue Date::Error
    nil
  end
end
