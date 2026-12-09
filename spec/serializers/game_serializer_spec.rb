require 'rails_helper'

RSpec.describe GameSerializer do
  let(:new_york) { UsState.find('NY') }

  def serialize(game, state: new_york) = described_class.new(game, state:).as_json

  describe 'time_label' do
    def label(zone, starts_at: Time.utc(2026, 12, 14, 1), time_tbd: false)
      serialize(build(:game, starts_at:, time_tbd:, venue: build(:venue, time_zone: zone)))[:time_label]
    end

    it 'shows the venue local time with a generic zone name' do
      expect(label('America/New_York')).to eq('8:00 PM ET')
      expect(label('America/Chicago')).to eq('7:00 PM CT')
      expect(label('America/Los_Angeles')).to eq('5:00 PM PT')
      expect(label('America/Chicago', starts_at: Time.utc(2026, 7, 4, 0))).to eq('7:00 PM CT')
    end

    it 'keeps MST for Arizona, which has no daylight saving time' do
      expect(label('America/Phoenix', starts_at: Time.utc(2026, 7, 4, 2))).to eq('7:00 PM MST')
    end

    it 'shows TBD when the time is not set' do
      expect(label('America/New_York', time_tbd: true)).to eq('TBD')
    end
  end

  it 'marks the teams of the state and shows scores of finished games' do
    giants = create(:team, name: 'New York Giants', home_state: 'NJ', additional_states: %w[NY])
    chiefs = create(:team, name: 'Kansas City Chiefs', home_state: 'MO')
    venue = create(:venue, name: 'MetLife Stadium', city: 'East Rutherford', state: 'NJ')
    game = create(:game, home_team: giants, away_team: chiefs, venue:, status: 'final', home_score: 24, away_score: 17)

    expect(serialize(game)).to include(
      league: 'nfl', league_short_name: 'NFL', status: 'final',
      home: { team_id: giants.id, name: 'New York Giants', score: 24, in_state: true },
      away: { team_id: chiefs.id, name: 'Kansas City Chiefs', score: 17, in_state: false },
      venue: { name: 'MetLife Stadium', location: 'East Rutherford, NJ' }
    )
  end

  it 'shows TBD for an unknown opponent and hides scores before the game' do
    game = create(:game, away_team: nil, home_score: 0, away_score: 0)

    expect(serialize(game)[:away]).to eq(team_id: nil, name: 'TBD', score: nil, in_state: false)
    expect(serialize(game)[:home][:score]).to be_nil
  end
end
