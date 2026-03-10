class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :orders do |t|
      t.string :project_id
      t.integer :plan_id
      t.decimal :amount
      t.string :status
      t.string :gateway
      t.text :payload
      t.string :stripe_payment_intent

      t.timestamps
    end
  end
end
