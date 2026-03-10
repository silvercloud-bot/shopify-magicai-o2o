# frozen_string_literal: true

class AddImageUrlToHardwareEvents < ActiveRecord::Migration[7.0]
  def change
    add_column :hardware_events, :image_url, :string
  end
end
