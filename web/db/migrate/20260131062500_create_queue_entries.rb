# frozen_string_literal: true

class CreateQueueEntries < ActiveRecord::Migration[7.0]
  def change
    create_table :queue_entries do |t|
      t.references :shop, null: false, foreign_key: true
      t.string :customer_name
      t.string :customer_phone
      t.integer :queue_number, null: false
      t.string :status, default: 'waiting'
      t.text :metadata

      t.timestamps
    end
    
    add_index :queue_entries, [:shop_id, :queue_number, :created_at]
  end
end
