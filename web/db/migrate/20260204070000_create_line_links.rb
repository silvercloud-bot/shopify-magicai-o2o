class CreateLineLinks < ActiveRecord::Migration[7.1]
  def change
    create_table :line_links do |t|
      t.string :shopify_domain, null: false
      t.string :customer_id, null: false
      t.string :line_user_id, null: false
      t.string :line_display_name
      t.string :email
      t.string :phone
      t.text :preferences_json
      t.timestamps
    end
    add_index :line_links, [:shopify_domain, :customer_id, :line_user_id], unique: true, name: "idx_line_links_unique"
    add_index :line_links, :line_user_id
    add_index :line_links, :customer_id
  end
end
