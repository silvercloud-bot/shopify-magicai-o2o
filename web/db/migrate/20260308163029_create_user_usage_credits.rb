class CreateUserUsageCredits < ActiveRecord::Migration[7.1]
  def change
    create_table :user_usage_credits do |t|
      t.string :project_id
      t.string :image_id
      t.string :model
      t.string :engine
      t.decimal :credits_used
      t.text :prompt
      t.string :status

      t.timestamps
    end
  end
end
