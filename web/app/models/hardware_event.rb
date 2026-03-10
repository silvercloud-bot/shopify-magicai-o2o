# frozen_string_literal: true

class HardwareEvent < ApplicationRecord
  belongs_to :shop
  belongs_to :hardware_device, optional: true

  serialize :metadata, JSON

  scope :recent, -> { order(created_at: :desc) }
  scope :drawer_opens, -> { where(event_type: 'drawer_open') }
end
