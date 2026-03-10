class CreatePlans < ActiveRecord::Migration[7.1]
  def change
    create_table :plans do |t|
      t.string :name
      t.decimal :price
      t.integer :credits
      t.string :plan_type
      t.text :features
      t.boolean :is_active

      t.timestamps
    end
  end
end
