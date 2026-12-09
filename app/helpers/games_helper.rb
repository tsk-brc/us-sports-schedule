module GamesHelper
  STATUS_BADGES = {
    'in_progress' => %w[Live text-bg-danger],
    'final' => %w[Final text-bg-secondary],
    'postponed' => %w[Postponed text-bg-warning],
    'canceled' => %w[Canceled text-bg-warning],
    'suspended' => %w[Suspended text-bg-warning]
  }.freeze

  def game_time_label(game)
    return 'TBD' if game.time_tbd?

    time = game.local_starts_at
    "#{time.strftime('%-l:%M %p')} #{zone_abbreviation(time)}"
  end

  # 北米で夏時間のあるタイムゾーンは、中継と同じくEST・EDTではなくETのように書く。
  # 夏時間のないアリゾナ（MST）などは、そのまま書かないと夏の時差を読み違える
  def zone_abbreviation(time)
    abbreviation = time.strftime('%Z')
    match = abbreviation.match(/\A(E|C|M|P|AK|A)[SD]T\z/)
    match && observes_dst?(time.time_zone) ? "#{match[1]}T" : abbreviation
  end

  def team_with_score(team, score, game, state)
    name = team&.name || 'TBD'
    tag.span(class: ('fw-bold' if team&.associated_with?(state.code))) do
      safe_join([name, (tag.span(score, class: 'ms-1 fw-semibold') if game.scored?)].compact)
    end
  end

  def game_status_badge(game)
    label, css = STATUS_BADGES[game.status]
    return if label.nil?

    detail = game.status_detail if game.status == 'in_progress'
    tag.span(label, class: "badge #{css}", title: detail)
  end

  private

  def observes_dst?(zone)
    year = Time.current.year
    Time.utc(year, 1, 15).in_time_zone(zone).utc_offset != Time.utc(year, 7, 15).in_time_zone(zone).utc_offset
  end
end
