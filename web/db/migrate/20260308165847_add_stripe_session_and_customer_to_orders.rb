class AddStripeSessionAndCustomerToOrders < ActiveRecord::Migration[7.1]
  def change
    add_column :orders, :stripe_session_id, :string
    add_column :orders, :stripe_customer_id, :string
  end
end
