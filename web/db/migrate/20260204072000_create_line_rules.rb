class CreateLineRules < ActiveRecord::Migration[7.1]
  def change
    create_table :line_rules do |t|
      t.string :shopify_domain, null: false
      t.string :event_type, null: false
      t.string :tag
      t.string :template_kind
      t.text :message_text
      t.text :flex_json
      t.timestamps
    end
    add_index :line_rules, :shopify_domain
    add_index :line_rules, :event_type
  end
end
