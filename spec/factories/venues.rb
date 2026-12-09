FactoryBot.define do
  factory :venue do
    sport { 'football' }
    sequence(:external_id) { "venue-#{it}" }
    sequence(:name) { "Stadium #{it}" }
    city { 'Columbus' }
    state { 'OH' }
    country { 'USA' }
    time_zone { 'America/New_York' }
  end
end
