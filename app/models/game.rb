class Game < ApplicationRecord
  STATUSES = %w[scheduled in_progress final postponed canceled suspended].freeze
  SEASON_TYPE_LABELS = { 1 => 'Preseason', 3 => 'Postseason' }.freeze

  belongs_to :home_team, class_name: 'Team', optional: true
  belongs_to :away_team, class_name: 'Team', optional: true
  belongs_to :venue, optional: true

  validates :league, inclusion: { in: League.keys }
  validates :external_id, presence: true, uniqueness: { scope: :league }
  validates :status, inclusion: { in: STATUSES }
  validates :starts_at, :local_date, :source_date, presence: true

  scope :played_in, ->(state_code) { where(venues: { state: state_code }) }
  scope :involving, ->(team_ids) { where(home_team_id: team_ids).or(where(away_team_id: team_ids)) }
  scope :chronological, -> { order(:local_date, :time_tbd, :starts_at, :id) }

  def league_info = League.find(league)

  def time_zone = venue&.time_zone || VenueLocation::DEFAULT_TIME_ZONE

  def local_starts_at = starts_at.in_time_zone(time_zone)

  def season_type_label = SEASON_TYPE_LABELS[season_type]

  def scored? = %w[in_progress final].include?(status) && home_score && away_score
end
