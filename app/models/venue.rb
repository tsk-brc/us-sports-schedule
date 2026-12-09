class Venue < ApplicationRecord
  has_many :games, dependent: :nullify

  validates :sport, :external_id, :name, :time_zone, presence: true
  validates :external_id, uniqueness: { scope: :sport }

  def location = VenueLocation.new(city:, state:, country:, time_zone:)
end
