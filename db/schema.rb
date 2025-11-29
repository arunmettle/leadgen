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

ActiveRecord::Schema[8.1].define(version: 2025_11_23_163000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "form_fields", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "field_type", null: false
    t.bigint "funnel_step_id", null: false
    t.string "help_text"
    t.string "label", null: false
    t.text "options"
    t.string "placeholder"
    t.integer "position"
    t.boolean "required", default: true, null: false
    t.datetime "updated_at", null: false
    t.index ["funnel_step_id", "position"], name: "index_form_fields_on_funnel_step_id_and_position"
    t.index ["funnel_step_id"], name: "index_form_fields_on_funnel_step_id"
  end

  create_table "funnel_steps", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "funnel_id", null: false
    t.integer "position"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["funnel_id", "position"], name: "index_funnel_steps_on_funnel_id_and_position"
    t.index ["funnel_id"], name: "index_funnel_steps_on_funnel_id"
  end

  create_table "funnels", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "public_slug", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["public_slug"], name: "index_funnels_on_public_slug", unique: true
    t.index ["user_id"], name: "index_funnels_on_user_id"
  end

  create_table "lead_answers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "form_field_id"
    t.bigint "lead_id", null: false
    t.datetime "updated_at", null: false
    t.text "value"
    t.index ["form_field_id"], name: "index_lead_answers_on_form_field_id"
    t.index ["lead_id"], name: "index_lead_answers_on_lead_id"
  end

  create_table "leads", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.bigint "funnel_id", null: false
    t.string "name"
    t.string "phone"
    t.integer "score"
    t.text "summary"
    t.datetime "updated_at", null: false
    t.index ["funnel_id"], name: "index_leads_on_funnel_id"
  end

  create_table "profiles", force: :cascade do |t|
    t.text "bio"
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.string "email"
    t.string "facebook_url"
    t.string "instagram_url"
    t.boolean "is_public", default: true, null: false
    t.string "license_number"
    t.string "linkedin_url"
    t.string "office_address"
    t.string "phone_number"
    t.string "primary_cta_text"
    t.integer "primary_funnel_id"
    t.string "service_areas"
    t.string "slug"
    t.string "tagline"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "website_url"
    t.index ["primary_funnel_id"], name: "index_profiles_on_primary_funnel_id"
    t.index ["slug"], name: "index_profiles_on_slug"
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "testimonial_requests", force: :cascade do |t|
    t.string "client_email"
    t.string "client_name"
    t.datetime "created_at", null: false
    t.bigint "profile_id", null: false
    t.datetime "responded_at"
    t.string "status", default: "open"
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.index ["profile_id"], name: "index_testimonial_requests_on_profile_id"
    t.index ["status"], name: "index_testimonial_requests_on_status"
    t.index ["token"], name: "index_testimonial_requests_on_token", unique: true
  end

  create_table "testimonials", force: :cascade do |t|
    t.text "body"
    t.string "client_name", null: false
    t.datetime "created_at", null: false
    t.integer "position"
    t.bigint "profile_id", null: false
    t.integer "rating"
    t.string "status", default: "pending"
    t.integer "testimonial_request_id"
    t.datetime "updated_at", null: false
    t.index ["profile_id", "position"], name: "index_testimonials_on_profile_id_and_position"
    t.index ["profile_id"], name: "index_testimonials_on_profile_id"
    t.index ["status"], name: "index_testimonials_on_status"
    t.index ["testimonial_request_id"], name: "index_testimonials_on_testimonial_request_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "agent", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_users_on_active"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "form_fields", "funnel_steps"
  add_foreign_key "funnel_steps", "funnels"
  add_foreign_key "funnels", "users"
  add_foreign_key "lead_answers", "form_fields"
  add_foreign_key "lead_answers", "leads"
  add_foreign_key "leads", "funnels"
  add_foreign_key "profiles", "funnels", column: "primary_funnel_id"
  add_foreign_key "profiles", "users"
  add_foreign_key "testimonial_requests", "profiles"
  add_foreign_key "testimonials", "profiles"
end
