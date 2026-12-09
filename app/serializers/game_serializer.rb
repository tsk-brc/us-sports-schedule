class GameSerializer
  def initialize(game, state:)
    @game = game
    @state = state
  end

  def as_json(*)
    {
      id: @game.id,
      league: @game.league,
      league_short_name: @game.league_info.short_name,
      starts_at: @game.starts_at.iso8601,
      time_label:,
      time_tbd: @game.time_tbd,
      status: @game.status,
      status_detail: @game.status_detail,
      season_type_label: @game.season_type_label,
      neutral_site: @game.neutral_site,
      away: side(@game.away_team, @game.away_score),
      home: side(@game.home_team, @game.home_score),
      venue: venue
    }
  end

  def time_label
    return 'TBD' if @game.time_tbd?

    time = @game.local_starts_at
    "#{time.strftime('%-l:%M %p')} #{zone_abbreviation(time)}"
  end

  private

  def side(team, score)
    {
      team_id: team&.id,
      name: team&.name || 'TBD',
      score: (score if @game.scored?),
      in_state: team&.associated_with?(@state.code) || false
    }
  end

  def venue
    return if @game.venue.nil?

    { name: @game.venue.name, location: @game.venue.location.display }
  end

  # 北米で夏時間のあるタイムゾーンは、中継と同じくEST・EDTではなくETのように書く。
  # 夏時間のないアリゾナ（MST）などは、そのまま書かないと夏の時差を読み違える
  def zone_abbreviation(time)
    abbreviation = time.strftime('%Z')
    match = abbreviation.match(/\A(E|C|M|P|AK|A)[SD]T\z/)
    match && observes_dst?(time.time_zone) ? "#{match[1]}T" : abbreviation
  end

  def observes_dst?(zone)
    year = Time.current.year
    Time.utc(year, 1, 15).in_time_zone(zone).utc_offset != Time.utc(year, 7, 15).in_time_zone(zone).utc_offset
  end
end
