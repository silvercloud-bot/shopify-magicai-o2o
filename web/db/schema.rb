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

ActiveRecord::Schema[7.1].define(version: 2026_03_08_231012) do
  create_table "active_admin_comments", force: :cascade do |t|
    t.string "namespace"
    t.text "body"
    t.string "resource_type"
    t.integer "resource_id"
    t.string "author_type"
    t.integer "author_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "commercial_projects", force: :cascade do |t|
    t.string "client_name"
    t.string "client_email"
    t.string "package_type"
    t.integer "credits_total"
    t.integer "credits_used"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_customer_id"
    t.integer "current_plan_id"
    t.datetime "plan_expires_at"
    t.string "shopify_domain"
    t.index ["shopify_domain"], name: "index_commercial_projects_on_shopify_domain"
  end

  create_table "coupons", force: :cascade do |t|
    t.string "code"
    t.string "discount_type"
    t.decimal "discount_value"
    t.boolean "is_active"
    t.datetime "expires_at"
    t.integer "max_uses"
    t.integer "uses_count"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "generation_assets", force: :cascade do |t|
    t.string "project_id"
    t.string "engine"
    t.string "model"
    t.text "prompt"
    t.string "image_url"
    t.string "r2_key"
    t.string "aspect_ratio"
    t.decimal "credits_cost"
    t.string "status"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "hardware_devices", force: :cascade do |t|
    t.string "name", null: false
    t.string "genesis_sku", null: false
    t.string "device_type", null: false
    t.string "shopify_location_id"
    t.string "status"
    t.integer "shop_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["genesis_sku"], name: "index_hardware_devices_on_genesis_sku", unique: true
    t.index ["shop_id"], name: "index_hardware_devices_on_shop_id"
  end

  create_table "hardware_events", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.integer "hardware_device_id"
    t.string "event_type", null: false
    t.string "staff_name"
    t.text "metadata"
    t.string "severity", default: "info"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image_url"
    t.index ["hardware_device_id"], name: "index_hardware_events_on_hardware_device_id"
    t.index ["shop_id"], name: "index_hardware_events_on_shop_id"
  end

  create_table "line_campaigns", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "name", null: false
    t.text "tags_json"
    t.string "template_kind"
    t.text "message_text"
    t.text "flex_json"
    t.datetime "run_at"
    t.string "status", default: "draft"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "recipients_json"
    t.index ["shopify_domain"], name: "index_line_campaigns_on_shopify_domain"
  end

  create_table "line_links", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "customer_id", null: false
    t.string "line_user_id", null: false
    t.string "line_display_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_line_links_on_customer_id"
    t.index ["line_user_id"], name: "index_line_links_on_line_user_id"
    t.index ["shopify_domain", "customer_id", "line_user_id"], name: "idx_line_links_unique", unique: true
  end

  create_table "line_message_logs", force: :cascade do |t|
    t.string "shopify_domain"
    t.string "line_user_id"
    t.string "message_type"
    t.text "payload_json"
    t.integer "status_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_line_message_logs_on_created_at"
    t.index ["line_user_id"], name: "index_line_message_logs_on_line_user_id"
    t.index ["shopify_domain"], name: "index_line_message_logs_on_shopify_domain"
  end

  create_table "line_rules", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "event_type", null: false
    t.string "tag"
    t.string "template_kind"
    t.text "message_text"
    t.text "flex_json"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_type"], name: "index_line_rules_on_event_type"
    t.index ["shopify_domain"], name: "index_line_rules_on_shopify_domain"
  end

  create_table "line_templates", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "name", null: false
    t.string "kind", null: false
    t.text "content_json"
    t.text "content_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shopify_domain", "name"], name: "index_line_templates_on_shopify_domain_and_name", unique: true
  end

  create_table "orders", force: :cascade do |t|
    t.string "project_id"
    t.integer "plan_id"
    t.decimal "amount"
    t.string "status"
    t.string "gateway"
    t.text "payload"
    t.string "stripe_payment_intent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_session_id"
    t.string "stripe_customer_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.decimal "price"
    t.integer "credits"
    t.string "plan_type"
    t.text "features"
    t.boolean "is_active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "queue_entries", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "customer_name"
    t.string "customer_phone"
    t.integer "queue_number", null: false
    t.string "status", default: "waiting"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id", "queue_number", "created_at"], name: "index_queue_entries_on_shop_id_and_queue_number_and_created_at"
    t.index ["shop_id"], name: "index_queue_entries_on_shop_id"
  end

  create_table "restaurant_tables", force: :cascade do |t|
    t.integer "shop_id", null: false
    t.string "name", null: false
    t.integer "capacity"
    t.string "status", default: "available"
    t.integer "current_order_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id"], name: "index_restaurant_tables_on_shop_id"
  end

  create_table "segment_counts", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "segment_id", null: false
    t.string "segment_name"
    t.text "query"
    t.integer "count", default: 0
    t.datetime "computed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shopify_domain", "segment_id"], name: "index_segment_counts_on_shopify_domain_and_segment_id", unique: true
  end

  create_table "shops", force: :cascade do |t|
    t.string "shopify_domain", null: false
    t.string "shopify_token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "access_scopes"
    t.datetime "expires_at"
    t.string "refresh_token"
    t.datetime "refresh_token_expires_at"
    t.index ["shopify_domain"], name: "index_shops_on_shopify_domain", unique: true
  end

  create_table "user_usage_credits", force: :cascade do |t|
    t.string "project_id"
    t.string "image_id"
    t.string "model"
    t.string "engine"
    t.decimal "credits_used"
    t.text "prompt"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.bigint "shopify_user_id", null: false
    t.string "shopify_domain", null: false
    t.string "shopify_token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "access_scopes", default: "", null: false
    t.datetime "expires_at"
    t.index ["shopify_user_id"], name: "index_users_on_shopify_user_id", unique: true
  end

  add_foreign_key "hardware_devices", "shops"
  add_foreign_key "hardware_events", "hardware_devices"
  add_foreign_key "hardware_events", "shops"
  add_foreign_key "queue_entries", "shops"
  add_foreign_key "restaurant_tables", "shops"
end
