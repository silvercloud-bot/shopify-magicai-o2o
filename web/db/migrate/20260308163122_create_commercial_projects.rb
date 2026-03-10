class CreateCommercialProjects < ActiveRecord::Migration[7.1]
  def change
    create_table :commercial_projects do |t|
      t.string :client_name
      t.string :client_email
      t.string :package_type
      t.integer :credits_total
      t.integer :credits_used
      t.string :status

      t.timestamps
    end
  end
end
