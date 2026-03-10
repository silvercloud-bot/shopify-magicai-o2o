class CreateLineCampaigns < ActiveRecord::Migration[7.1]
  def change
    create_table :line_campaigns do |t|
      t.string :shopify_domain, null: false
      t.string :name, null: false
      t.text :tags_json
      t.string :template_kind
      t.text :message_text
      t.text :flex_json
      t.datetime :run_at
      t.string :status, default: "draft"
      t.timestamps
    end
    add_index :line_campaigns, :shopify_domain
  end
end
