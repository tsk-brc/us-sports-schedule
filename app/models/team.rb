class Team < ApplicationRecord
  # 本拠地の州はホームゲームの会場から決まるが、チーム名の地名は別の州を指すチームがある。
  # その州のファンも多いので、名前の州で検索しても出す。キーはESPNのチームID
  ADDITIONAL_STATES = {
    'nfl' => {
      '19' => %w[NY], # New York Giants（本拠地はNJ）
      '20' => %w[NY], # New York Jets（本拠地はNJ）
      '28' => %w[DC]  # Washington Commanders（本拠地はMD）
    },
    'mls' => { '190' => %w[NY] }, # Red Bull New York（本拠地はNJ）
    'nwsl' => { '15364' => %w[NY] } # Gotham FC（本拠地はNJ）
  }.freeze

  has_many :home_games, class_name: 'Game', foreign_key: :home_team_id, inverse_of: :home_team, dependent: :nullify
  has_many :away_games, class_name: 'Game', foreign_key: :away_team_id, inverse_of: :away_team, dependent: :nullify

  validates :league, inclusion: { in: League.keys }
  validates :external_id, presence: true, uniqueness: { scope: :league }
  validates :name, presence: true

  scope :associated_with, lambda { |state_code|
    where(home_state: state_code).or(where('? = ANY(additional_states)', state_code))
  }

  def self.additional_states_for(league_key, external_id)
    ADDITIONAL_STATES.dig(league_key, external_id) || []
  end

  # 中立地でないホームゲームの会場で一番多い州（カナダのチームは国）を本拠地にする。
  # 海外開催や代替会場のホームゲームが混ざっても、多数決なら本来の本拠地になる
  def self.refresh_home_locations!
    rows = Game.joins(:venue)
               .where(neutral_site: false)
               .where.not(home_team_id: nil)
               .where("venues.state IS NOT NULL OR venues.country = 'Canada'")
               .group(:home_team_id, 'venues.state', 'venues.country')
               .order(:home_team_id, Arel.sql('COUNT(*) DESC'), 'venues.state', 'venues.country')
               .pluck(:home_team_id, 'venues.state', 'venues.country')

    best = rows.uniq(&:first).to_h { |team_id, state, country| [team_id, { home_state: state, country: }] }
    where(id: best.keys).find_each do |team|
      team.update!(best[team.id])
    end
  end

  def league_info = League.find(league)

  def associated_with?(state_code)
    home_state == state_code || additional_states.include?(state_code)
  end
end
