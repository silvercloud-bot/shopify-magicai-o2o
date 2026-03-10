class UserUsageCredit < ApplicationRecord
  belongs_to :commercial_project, foreign_key: :project_id, optional: true
end
