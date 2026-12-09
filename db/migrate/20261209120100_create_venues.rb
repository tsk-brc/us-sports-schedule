class CreateVenues < ActiveRecord::Migration[8.1]
  def change
    create_table :venues do |t|
      t.string :sport, null: false
      t.string :external_id, null: false
      t.string :name, null: false
      t.string :city
      t.string :state
      t.string :country
      t.string :time_zone, null: false
      t.timestamps
    end
    add_index :venues, %i[sport external_id], unique: true
    add_index :venues, :state
  end
end
