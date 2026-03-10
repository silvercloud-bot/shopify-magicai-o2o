class GenerationAsset < ApplicationRecord
  belongs_to :commercial_project, foreign_key: :project_id, optional: true

  validates :engine, presence: true
  validates :model, presence: true

  scope :completed, -> { where(status: 'completed') }
  scope :recent, -> { order(created_at: :desc) }

  CREDIT_COSTS = {
    'hyperflux' => 0.5,
    'flux-2-turbo' => 0.5,
    'mystic' => 1.0,
    'flux-dev' => 1.0,
    'flux-kontext-pro' => 1.5,
    'seedance' => 2.0
  }.freeze

  def self.cost_for(model)
    CREDIT_COSTS[model] || 1.0
  end

  def metadata_hash
    JSON.parse(metadata || '{}')
  rescue
    {}
  end
end
