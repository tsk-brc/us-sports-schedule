# ESPNのscoreboardのevents 1件分。specで使う項目だけを持つ
module EspnEvents
  SCHEDULED = { 'name' => 'STATUS_SCHEDULED', 'state' => 'pre', 'shortDetail' => '12/13 - 1:00 PM EST' }.freeze

  def espn_team(id, name, abbreviation = name[0, 3].upcase)
    { 'id' => id.to_s, 'displayName' => name, 'shortDisplayName' => name.split.last, 'abbreviation' => abbreviation,
      'logo' => "https://example.com/#{abbreviation.downcase}.png" }
  end

  def espn_venue(id, name, address)
    { 'id' => id.to_s, 'fullName' => name, 'address' => address }
  end

  def espn_event(id:, home:, away:, venue:, **options)
    {
      'id' => id.to_s,
      'date' => options.fetch(:date, '2026-12-13T18:00Z'),
      'season' => { 'year' => 2026, 'type' => options.fetch(:season_type, 2), 'slug' => options[:season_slug] }.compact,
      'status' => { 'type' => SCHEDULED.merge(options.fetch(:status, {})) },
      'competitions' => [{
        'timeValid' => options.fetch(:time_valid, true),
        'neutralSite' => options.fetch(:neutral, false),
        'venue' => venue,
        'competitors' => [
          { 'homeAway' => 'home', 'score' => options.fetch(:home_score, '0'), 'team' => home },
          { 'homeAway' => 'away', 'score' => options.fetch(:away_score, '0'), 'team' => away }
        ]
      }]
    }
  end
end
