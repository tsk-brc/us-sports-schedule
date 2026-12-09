# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_09_120200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "games", force: :cascade do |t|
    t.string "league", null: false
    t.string "external_id", null: false
    t.datetime "starts_at", null: false
    t.boolean "time_tbd", default: false, null: false
    t.date "local_date", null: false
    t.date "source_date", null: false
    t.string "status", null: false
    t.string "status_detail"
    t.integer "season_year"
    t.integer "season_type"
    t.boolean "neutral_site", default: false, null: false
    t.bigint "home_team_id"
    t.bigint "away_team_id"
    t.bigint "venue_id"
    t.integer "home_score"
    t.integer "away_score"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["away_team_id"], name: "index_games_on_away_team_id"
    t.index ["home_team_id"], name: "index_games_on_home_team_id"
    t.index ["league", "external_id"], name: "index_games_on_league_and_external_id", unique: true
    t.index ["league", "source_date"], name: "index_games_on_league_and_source_date"
    t.index ["local_date"], name: "index_games_on_local_date"
    t.index ["venue_id"], name: "index_games_on_venue_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "league", null: false
    t.string "external_id", null: false
    t.string "name", null: false
    t.string "short_name"
    t.string "abbreviation"
    t.string "logo_url"
    t.string "home_state"
    t.string "country"
    t.string "additional_states", default: [], null: false, array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["home_state"], name: "index_teams_on_home_state"
    t.index ["league", "external_id"], name: "index_teams_on_league_and_external_id", unique: true
  end

  create_table "venues", force: :cascade do |t|
    t.string "sport", null: false
    t.string "external_id", null: false
    t.string "name", null: false
    t.string "city"
    t.string "state"
    t.string "country"
    t.string "time_zone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sport", "external_id"], name: "index_venues_on_sport_and_external_id", unique: true
    t.index ["state"], name: "index_venues_on_state"
  end

  add_foreign_key "games", "teams", column: "away_team_id"
  add_foreign_key "games", "teams", column: "home_team_id"
  add_foreign_key "games", "venues"
end
