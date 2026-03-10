class CreateLineTemplates < ActiveRecord::Migration[7.1]
  def change
    create_table :line_templates do |t|
      t.string :shopify_domain, null: false
      t.string :name, null: false
      t.string :kind, null: false
      t.text :content_json
      t.text :content_text
      t.timestamps
    end
    add_index :line_templates, [:shopify_domain, :name], unique: true
  end
end
