class CreateSegmentCounts < ActiveRecord::Migration[7.1]
  def change
    create_table :segment_counts do |t|
      t.string :shopify_domain, null: false
      t.string :segment_id, null: false
      t.string :segment_name
      t.text :query
      t.integer :count, default: 0
      t.datetime :computed_at
      t.timestamps
    end
    add_index :segment_counts, [:shopify_domain, :segment_id], unique: true
  end
end
