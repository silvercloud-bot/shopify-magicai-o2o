class CreateGenerationAssets < ActiveRecord::Migration[7.1]
  def change
    create_table :generation_assets do |t|
      t.string :project_id
      t.string :engine
      t.string :model
      t.text :prompt
      t.string :image_url
      t.string :r2_key
      t.string :aspect_ratio
      t.decimal :credits_cost
      t.string :status
      t.text :metadata

      t.timestamps
    end
  end
end
