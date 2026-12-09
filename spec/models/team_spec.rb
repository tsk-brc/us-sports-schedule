require 'rails_helper'

RSpec.describe Team do
  describe '.associated_with' do
    it 'finds teams by home state and by additional states' do
      giants = create(:team, home_state: 'NJ', additional_states: %w[NY])
      yankees = create(:team, home_state: 'NY')
      create(:team, home_state: 'MA')

      expect(described_class.associated_with('NY')).to contain_exactly(giants, yankees)
      expect(described_class.associated_with('NJ')).to contain_exactly(giants)
    end
  end

  describe '.refresh_home_locations!' do
    let(:team) { create(:team) }
    let(:ohio) { create(:venue, state: 'OH') }

    it 'uses the state where most non-neutral home games are played' do
      create_list(:game, 2, home_team: team, venue: ohio)
      create(:game, home_team: team, venue: create(:venue, state: 'KY'))
      create_list(:game, 3, home_team: team, venue: create(:venue, state: 'TX'), neutral_site: true)
      create_list(:game, 3, away_team: team, venue: create(:venue, state: 'IN'))

      described_class.refresh_home_locations!

      expect(team.reload).to have_attributes(home_state: 'OH', country: 'USA')
    end

    it 'gives Canadian teams a country and no state' do
      create_list(:game, 2, home_team: team, venue: create(:venue, state: nil, country: 'Canada'))
      create(:game, home_team: team, venue: ohio)

      described_class.refresh_home_locations!

      expect(team.reload).to have_attributes(home_state: nil, country: 'Canada')
    end

    it 'leaves teams without home games unchanged' do
      team.update!(home_state: 'NY', country: 'USA')
      create(:game, away_team: team, venue: ohio)

      described_class.refresh_home_locations!

      expect(team.reload.home_state).to eq('NY')
    end
  end
end
