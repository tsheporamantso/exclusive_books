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

ActiveRecord::Schema[8.1].define(version: 2026_12_03_112219) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "authors", force: :cascade do |t|
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "email"
    t.string "contact_number"
    t.date "date_of_birth", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_authors_on_email", unique: true
    t.check_constraint "date_of_birth <= CURRENT_DATE", name: "dob_not_in_future"
    t.check_constraint "email::text ~* '^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$'::text", name: "email_format_check"
  end

  create_table "books", force: :cascade do |t|
    t.string "title", null: false
    t.string "author", null: false
    t.decimal "price", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "synopsis", null: false
    t.decimal "ratings", precision: 3, scale: 2, null: false
    t.string "category", null: false
    t.bigint "author_id"
    t.date "published_year"
    t.index ["author_id"], name: "index_books_on_author_id"
    t.check_constraint "published_year <= CURRENT_DATE", name: "published_year_not_in_future"
  end

  add_foreign_key "books", "authors"
end
