class CreateCoupons < ActiveRecord::Migration[7.1]
  def change
    create_table :coupons do |t|
      t.string :code
      t.string :discount_type
      t.decimal :discount_value
      t.boolean :is_active
      t.datetime :expires_at
      t.integer :max_uses
      t.integer :uses_count

      t.timestamps
    end
  end
end
