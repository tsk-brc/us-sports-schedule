require 'rails_helper'

RSpec.describe 'States' do
  describe 'GET /' do
    it 'lists every state' do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Alabama', 'District of Columbia', 'Wyoming')
    end

    it 'goes to the chosen state' do
      get root_path(state: 'NY')

      expect(response).to redirect_to(state_path('ny'))
    end
  end

  describe 'GET /states/:id' do
    let(:today) { Time.find_zone('America/New_York').today }
    let(:giants) { create(:team, name: 'New York Giants', home_state: 'NJ', additional_states: %w[NY]) }
    let(:chiefs) { create(:team, name: 'Kansas City Chiefs', home_state: 'MO') }
    let(:metlife) do
      create(:venue, name: 'MetLife Stadium', city: 'East Rutherford', state: 'NJ', time_zone: 'America/New_York')
    end

    it 'shows the games of the state teams' do
      create(:game, home_team: giants, away_team: chiefs, venue: metlife, local_date: today,
                    starts_at: Time.find_zone('America/New_York').parse("#{today} 13:00"))

      get state_path('ny')

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('New York', 'Kansas City Chiefs', 'MetLife Stadium', 'East Rutherford, NJ',
                                       '1:00 PM ET')
    end

    it 'shows the score and status of finished games' do
      create(:game, home_team: giants, away_team: chiefs, venue: metlife, local_date: today, status: 'final',
                    home_score: 24, away_score: 17)

      get state_path('nj')

      expect(response.body).to include('Final', '24', '17')
    end

    it 'says so when there are no games' do
      get state_path('wy')

      expect(response.body).to include('No games from')
    end

    it 'returns not found for an unknown state' do
      get state_path('zz')

      expect(response).to have_http_status(:not_found)
    end
  end
end
