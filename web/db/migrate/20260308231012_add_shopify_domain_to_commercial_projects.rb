class AddShopifyDomainToCommercialProjects < ActiveRecord::Migration[7.1]
  def change
    add_column :commercial_projects, :shopify_domain, :string
    add_index :commercial_projects, :shopify_domain
  end
end
