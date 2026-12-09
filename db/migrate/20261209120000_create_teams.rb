class CreateTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :teams do |t|
      t.string :league, null: false
      t.string :external_id, null: false
      t.string :name, null: false
      t.string :short_name
      t.string :abbreviation
      t.string :logo_url
      t.string :home_state
      t.string :country
      t.string :additional_states, array: true, null: false, default: []
      t.timestamps
    end
    add_index :teams, %i[league external_id], unique: true
    add_index :teams, :home_state
  end
end
