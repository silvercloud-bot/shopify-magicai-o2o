class AddStripeToCommercialProjects < ActiveRecord::Migration[7.1]
  def change
    add_column :commercial_projects, :stripe_customer_id, :string
    add_column :commercial_projects, :current_plan_id, :integer
    add_column :commercial_projects, :plan_expires_at, :datetime
  end
end
