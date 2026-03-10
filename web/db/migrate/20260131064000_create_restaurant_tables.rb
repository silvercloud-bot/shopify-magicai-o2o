# frozen_string_literal: true

class CreateRestaurantTables < ActiveRecord::Migration[7.0]
  def change
    create_table :restaurant_tables do |t|
      t.references :shop, null: false, foreign_key: true
      t.string :name, null: false # e.g., Table 1, Zone A-5
      t.integer :capacity
      t.string :status, default: 'available' # available, occupied, reserved, cleaning
      t.integer :current_order_id # to link with an active session

      t.timestamps
    end
  end
end
