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

ActiveRecord::Schema[8.1].define(version: 2026_03_08_121205) do
  create_table "categories", force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.boolean "default", default: false, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "name"], name: "index_categories_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_categories_on_user_id"
  end

  create_table "push_subscriptions", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "auth_key", null: false
    t.datetime "created_at", null: false
    t.text "endpoint", null: false
    t.string "p256dh_key", null: false
    t.integer "pushable_id", null: false
    t.string "pushable_type", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["endpoint"], name: "index_push_subscriptions_on_endpoint", unique: true
    t.index ["pushable_type", "pushable_id", "active"], name: "idx_on_pushable_type_pushable_id_active_411fc53b66"
    t.index ["pushable_type", "pushable_id"], name: "index_push_subscriptions_on_pushable"
  end

  create_table "share_links", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["token"], name: "index_share_links_on_token", unique: true
    t.index ["user_id", "active"], name: "index_share_links_on_user_id_and_active"
    t.index ["user_id"], name: "index_share_links_on_user_id"
  end

  create_table "shifts", force: :cascade do |t|
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.text "notes"
    t.integer "period", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "workplace_id", null: false
    t.index ["category_id"], name: "index_shifts_on_category_id"
    t.index ["user_id", "date", "period"], name: "index_shifts_on_user_id_and_date_and_period", unique: true
    t.index ["user_id", "date"], name: "index_shifts_on_user_id_and_date"
    t.index ["user_id"], name: "index_shifts_on_user_id"
    t.index ["workplace_id"], name: "index_shifts_on_workplace_id"
  end

  create_table "subscribers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.boolean "notify_email", default: false, null: false
    t.boolean "notify_push", default: true, null: false
    t.integer "share_link_id", null: false
    t.datetime "updated_at", null: false
    t.index ["share_link_id", "email"], name: "index_subscribers_on_share_link_id_and_email", unique: true
    t.index ["share_link_id"], name: "index_subscribers_on_share_link_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.boolean "notify_email", default: false, null: false
    t.boolean "notify_push", default: true, null: false
    t.boolean "notify_self", default: true, null: false
    t.time "notify_time", default: "2000-01-01 19:00:00", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
  end

  create_table "workplaces", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "color", default: "#6B7280"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "active"], name: "index_workplaces_on_user_id_and_active"
    t.index ["user_id", "name"], name: "index_workplaces_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_workplaces_on_user_id"
  end

  add_foreign_key "categories", "users"
  add_foreign_key "share_links", "users"
  add_foreign_key "shifts", "categories"
  add_foreign_key "shifts", "users"
  add_foreign_key "shifts", "workplaces"
  add_foreign_key "subscribers", "share_links"
  add_foreign_key "workplaces", "users"
end
