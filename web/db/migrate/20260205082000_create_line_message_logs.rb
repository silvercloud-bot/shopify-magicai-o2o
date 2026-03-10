class CreateLineMessageLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :line_message_logs do |t|
      t.string :shopify_domain
      t.string :line_user_id
      t.string :message_type
      t.text :payload_json
      t.integer :status_code
      t.timestamps
    end
    add_index :line_message_logs, :shopify_domain
    add_index :line_message_logs, :line_user_id
    add_index :line_message_logs, :created_at
  end
end
