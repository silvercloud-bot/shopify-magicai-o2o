# frozen_string_literal: true

class QueueEntry < ApplicationRecord
  belongs_to :shop

  serialize :metadata, JSON

  enum status: {
    waiting: 'waiting',
    calling: 'calling',
    completed: 'completed',
    cancelled: 'cancelled'
  }

  validates :queue_number, presence: true
  
  scope :today, -> { where(created_at: Time.zone.now.all_day) }
  scope :active, -> { where(status: [:waiting, :calling]) }
end
