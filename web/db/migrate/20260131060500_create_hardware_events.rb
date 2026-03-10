# frozen_string_literal: true

class CreateHardwareEvents < ActiveRecord::Migration[7.0]
  def change
    create_table :hardware_events do |t|
      t.references :shop, null: false, foreign_key: true
      t.references :hardware_device, foreign_key: true
      t.string :event_type, null: false # e.g., drawer_open, no_sale, battery_low
      t.string :staff_name
      t.text :metadata
      t.string :severity, default: 'info' # info, warning, critical

      t.timestamps
    end
  end
end
