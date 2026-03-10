# frozen_string_literal: true

class HardwareDevice < ApplicationRecord
  belongs_to :shop

  enum device_type: {
    printer: "printer",
    cash_drawer: "cash_drawer",
    barcode_scanner: "barcode_scanner"
  }

  validates :name, :genesis_sku, :device_type, presence: true
end
