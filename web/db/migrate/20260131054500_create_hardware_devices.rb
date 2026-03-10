# frozen_string_literal: true

class CreateHardwareDevices < ActiveRecord::Migration[7.0]
  def change
    create_table :hardware_devices do |t|
      t.string :name, null: false
      t.string :genesis_sku, null: false
      t.string :device_type, null: false
      t.string :shopify_location_id
      t.string :status
      t.references :shop, null: false, foreign_key: true

      t.timestamps
    end
    add_index :hardware_devices, :genesis_sku, unique: true
  end
end
