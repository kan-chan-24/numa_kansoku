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

ActiveRecord::Schema[8.0].define(version: 2026_12_05_235448) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "dives", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "app_key", null: false
    t.datetime "started_at", null: false
    t.datetime "ended_at"
    t.integer "duration_seconds"
    t.integer "status", default: 0, null: false
    t.string "conversion_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "app_name", null: false
    t.string "excuse"
    t.index ["status", "started_at"], name: "index_dives_on_status_and_started_at"
    t.index ["user_id", "status"], name: "index_dives_on_user_id_and_status"
    t.index ["user_id"], name: "index_dives_on_user_id"
  end

  create_table "feed_items", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "dive_id"
    t.integer "kind", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["dive_id"], name: "index_feed_items_on_dive_id"
    t.index ["user_id"], name: "index_feed_items_on_user_id"
  end

  create_table "follows", force: :cascade do |t|
    t.bigint "follower_id", null: false
    t.bigint "followed_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["followed_id"], name: "index_follows_on_followed_id"
    t.index ["follower_id", "followed_id"], name: "index_follows_on_follower_id_and_followed_id", unique: true
    t.index ["follower_id"], name: "index_follows_on_follower_id"
  end

  create_table "push_subscriptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "endpoint", null: false
    t.string "p256dh"
    t.string "auth"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["endpoint"], name: "index_push_subscriptions_on_endpoint", unique: true
    t.index ["user_id"], name: "index_push_subscriptions_on_user_id"
  end

  create_table "reactions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "feed_item_id", null: false
    t.string "kind", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["feed_item_id", "user_id", "kind"], name: "index_reactions_on_feed_item_id_and_user_id_and_kind", unique: true
    t.index ["feed_item_id"], name: "index_reactions_on_feed_item_id"
    t.index ["user_id"], name: "index_reactions_on_user_id"
  end

  create_table "user_apps", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "app_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", null: false
    t.index ["app_key"], name: "index_user_apps_on_app_key", unique: true
    t.index ["user_id", "name"], name: "index_user_apps_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_user_apps_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "nickname", null: false
    t.string "icon", default: "🐸", null: false
    t.string "token", null: false
    t.boolean "paused", default: false, null: false
    t.datetime "last_ping_at"
    t.datetime "tutorial_completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "dives", "users"
  add_foreign_key "feed_items", "dives"
  add_foreign_key "feed_items", "users"
  add_foreign_key "follows", "users", column: "followed_id"
  add_foreign_key "follows", "users", column: "follower_id"
  add_foreign_key "push_subscriptions", "users"
  add_foreign_key "reactions", "feed_items"
  add_foreign_key "reactions", "users"
  add_foreign_key "user_apps", "users"
end
