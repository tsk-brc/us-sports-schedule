require 'rails_helper'

RSpec.describe StateSchedule do
  let(:today) { Date.new(2026, 12, 13) }
  let(:metlife) { create(:venue, state: 'NJ') }
  let(:fenway) { create(:venue, state: 'MA') }
  let(:giants) { create(:team, home_state: 'NJ', additional_states: %w[NY]) }
  let(:yankees) { create(:team, league: 'mlb', home_state: 'NY') }
  let(:patriots) { create(:team, home_state: 'MA') }
  let(:bills) { create(:team, home_state: 'NY') }

  def schedule(state_code, **params)
    described_class.new(state: UsState.find(state_code), params:, today:)
  end

  describe '#games' do
    let!(:giants_home) { create(:game, home_team: giants, away_team: patriots, venue: metlife) }
    let!(:giants_away) { create(:game, home_team: patriots, away_team: giants, venue: fenway) }
    let!(:yankees_bowl) do
      create(:game, league: 'mlb', home_team: yankees, away_team: patriots, venue: fenway, neutral_site: true)
    end
    let!(:canadian_game) do
      create(:game, league: 'nhl', home_team: create(:team, league: 'nhl', country: 'Canada'),
                    away_team: create(:team, league: 'nhl', country: 'Canada'),
                    venue: create(:venue, state: nil, country: 'Canada'))
    end

    it 'shows games played in the state and every game of its teams' do
      expect(schedule('NJ').games).to contain_exactly(giants_home, giants_away)
      expect(schedule('NY').games).to contain_exactly(giants_home, giants_away, yankees_bowl)
    end

    it 'shows only the games played in the state for the venue scope' do
      expect(schedule('NJ', scope: 'venue').games).to contain_exactly(giants_home)
      expect(schedule('MA', scope: 'venue').games).to contain_exactly(giants_away, yankees_bowl)
    end

    it 'shows only the games of the state teams for the teams scope' do
      create(:game, home_team: create(:team), away_team: create(:team), venue: metlife)

      expect(schedule('NJ', scope: 'teams').games).to contain_exactly(giants_home, giants_away)
    end

    it 'leaves out games between Canadian teams' do
      UsState::ALL.each do |state|
        expect(schedule(state.code).games).not_to include(canadian_game)
      end
    end

    it 'filters by league' do
      expect(schedule('NY', leagues: %w[mlb unknown]).games).to contain_exactly(yankees_bowl)
    end

    it 'filters by a team of the state' do
      create(:game, home_team: bills, away_team: patriots, venue: fenway)

      expect(schedule('NY', team: giants.id.to_s).games).to contain_exactly(giants_home, giants_away)
    end

    it 'ignores a team of another state' do
      expect(schedule('NY', team: patriots.id.to_s).team).to be_nil
    end

    it 'shows games in the date range' do
      later = create(:game, home_team: giants, venue: metlife, local_date: today + 20)

      expect(schedule('NJ').games).not_to include(later)
      expect(schedule('NJ', from: (today + 20).iso8601, to: (today + 20).iso8601).games).to contain_exactly(later)
    end
  end

  describe 'dates' do
    it 'shows two weeks from today by default' do
      expect(schedule('NY')).to have_attributes(from: today, to: today + 13)
    end

    it 'limits the range to 31 days' do
      expect(schedule('NY', from: '2026-12-01', to: '2027-03-01').to).to eq(Date.new(2026, 12, 31))
    end

    it 'ignores invalid dates and an end before the start' do
      expect(schedule('NY', from: 'nope', to: '2026-12-01')).to have_attributes(from: today, to: today + 13)
    end
  end

  describe '#teams_by_league' do
    it 'lists the state teams in league order' do
      giants
      yankees
      bills

      expect(schedule('NY').teams_by_league.map { |league, teams| [league, teams.size] })
        .to eq([['nfl', 2], ['mlb', 1]])
    end
  end
end
