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

ActiveRecord::Schema[7.2].define(version: 2025_06_10_040631) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "patients", force: :cascade do |t|
    t.string "name", null: false
    t.date "date_of_birth", null: false
    t.string "gender"
    t.string "contact_number"
    t.string "email"
    t.text "address"
    t.string "guardian_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contact_number"], name: "index_patients_on_contact_number"
    t.index ["date_of_birth"], name: "index_patients_on_date_of_birth"
    t.index ["name"], name: "index_patients_on_name"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "patient_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["patient_id"], name: "index_users_on_patient_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "vaccination_records", force: :cascade do |t|
    t.bigint "patient_id", null: false
    t.bigint "vaccine_id", null: false
    t.datetime "administered_at", null: false
    t.string "administrator"
    t.string "location"
    t.string "dosage"
    t.text "notes"
    t.string "batch_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["administered_at"], name: "index_vaccination_records_on_administered_at"
    t.index ["batch_number"], name: "index_vaccination_records_on_batch_number"
    t.index ["patient_id"], name: "index_vaccination_records_on_patient_id"
    t.index ["vaccine_id"], name: "index_vaccination_records_on_vaccine_id"
  end

  create_table "vaccines", force: :cascade do |t|
    t.string "name", null: false
    t.string "manufacturer"
    t.string "batch_number"
    t.string "barcode", null: false
    t.text "description"
    t.date "expiration_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["barcode"], name: "index_vaccines_on_barcode", unique: true
    t.index ["name"], name: "index_vaccines_on_name"
  end

  add_foreign_key "users", "patients"
  add_foreign_key "vaccination_records", "patients"
  add_foreign_key "vaccination_records", "vaccines"
end
