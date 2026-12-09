FactoryBot.define do
  factory :game do
    league { 'nfl' }
    sequence(:external_id) { "game-#{it}" }
    starts_at { Time.utc(2026, 12, 13, 18) }
    local_date { Date.new(2026, 12, 13) }
    source_date { local_date }
    status { 'scheduled' }
    home_team factory: :team
    away_team factory: :team
    venue
  end
end
