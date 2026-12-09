FactoryBot.define do
  factory :team do
    league { 'nfl' }
    sequence(:external_id) { "team-#{it}" }
    sequence(:name) { "Team #{it}" }
  end
end
