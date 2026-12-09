class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.string :league, null: false
      t.string :external_id, null: false
      t.datetime :starts_at, null: false
      t.boolean :time_tbd, null: false, default: false
      t.date :local_date, null: false
      t.date :source_date, null: false
      t.string :status, null: false
      t.string :status_detail
      t.integer :season_year
      t.integer :season_type
      t.boolean :neutral_site, null: false, default: false
      t.references :home_team, foreign_key: { to_table: :teams }
      t.references :away_team, foreign_key: { to_table: :teams }
      t.references :venue, foreign_key: true
      t.integer :home_score
      t.integer :away_score
      t.timestamps
    end
    add_index :games, %i[league external_id], unique: true
    add_index :games, %i[league source_date]
    add_index :games, :local_date
  end
end
