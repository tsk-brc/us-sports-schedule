require 'rails_helper'

RSpec.describe 'Api::States' do
  let(:json) { response.parsed_body }

  describe 'GET /api/states' do
    it 'lists every state by name' do
      get api_states_path

      expect(response).to have_http_status(:ok)
      expect(json['states'].size).to eq(51)
      expect(json['states'].first).to eq('code' => 'AL', 'name' => 'Alabama')
      expect(json['states'].pluck('code')).to include('DC')
    end
  end

  describe 'GET /api/states/:id' do
    let(:today) { Time.find_zone('America/New_York').today }
    let(:giants) { create(:team, name: 'New York Giants', home_state: 'NJ', additional_states: %w[NY]) }
    let(:yankees) { create(:team, league: 'mlb', name: 'New York Yankees', home_state: 'NY') }
    let(:chiefs) { create(:team, name: 'Kansas City Chiefs', home_state: 'MO') }
    let(:metlife) { create(:venue, name: 'MetLife Stadium', city: 'East Rutherford', state: 'NJ') }

    it 'returns the games of the state by day with the resolved filters' do
      game = create(:game, home_team: giants, away_team: chiefs, venue: metlife, local_date: today)

      get api_state_path('ny')

      expect(response).to have_http_status(:ok)
      expect(json['state']).to eq('code' => 'NY', 'name' => 'New York')
      expect(json['filters']).to eq('scope' => 'all', 'leagues' => [], 'team_id' => nil,
                                    'from' => today.iso8601, 'to' => (today + 13).iso8601)
      expect(json['days']).to match([{ 'date' => today.iso8601, 'games' => [a_hash_including('id' => game.id)] }])
      expect(json['last_updated_at']).to be_present
    end

    it 'returns the teams of the state and the leagues to filter by' do
      giants

      get api_state_path('ny')

      expect(json['teams_by_league']).to eq([{ 'league' => 'nfl', 'league_name' => 'NFL',
                                               'teams' => [{ 'id' => giants.id, 'name' => 'New York Giants' }] }])
      expect(json['leagues'].pluck('key')).to eq(League.keys)
    end

    it 'filters by several leagues' do
      create(:game, home_team: giants, away_team: chiefs, venue: metlife, local_date: today)
      create(:game, league: 'mlb', home_team: yankees, away_team: create(:team, league: 'mlb'), local_date: today)
      create(:game, league: 'nba', home_team: create(:team, league: 'nba', home_state: 'NY'), local_date: today)

      get api_state_path('ny', leagues: %w[nfl mlb])

      expect(json['filters']['leagues']).to eq(%w[nfl mlb])
      expect(json['days'].first['games'].pluck('league')).to contain_exactly('nfl', 'mlb')
    end

    it 'filters by a team of the state' do
      create(:game, home_team: giants, away_team: chiefs, venue: metlife, local_date: today)
      create(:game, league: 'mlb', home_team: yankees, away_team: create(:team, league: 'mlb'), local_date: today)

      get api_state_path('ny', team: yankees.id)

      expect(json['team']).to eq('id' => yankees.id, 'name' => 'New York Yankees')
      expect(json['days'].first['games'].pluck('league')).to eq(%w[mlb])
    end

    it 'returns not found for an unknown state' do
      get api_state_path('zz')

      expect(response).to have_http_status(:not_found)
      expect(json).to eq('error' => 'Not Found')
    end
  end
end
