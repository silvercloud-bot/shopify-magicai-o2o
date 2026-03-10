ActiveAdmin.register CommercialProject do
  permit_params :client_name, :client_email, :package_type,
                :credits_total, :credits_used, :status, :shopify_domain

  index do
    selectable_column
    id_column
    column :client_name
    column :client_email
    column :shopify_domain
    column :package_type
    column :credits_total
    column :credits_used
    column "Credits" do |p|
      "#{p.credits_remaining} / #{p.credits_total}"
    end
    column :status do |p|
      status_tag p.status, class: p.status == 'active' ? 'green' : 'red'
    end
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :client_name
      row :client_email
      row :package_type
      row "Credits Remaining" do |p|
        "#{p.credits_remaining} / #{p.credits_total}"
      end
      row :status
      row :created_at
    end

    panel "Generation History" do
      table_for resource.generation_assets.recent.limit(10) do
        column :model
        column :prompt
        column :credits_cost
        column :status
        column :created_at
      end
    end

    panel "Credit Usage Log" do
      table_for resource.user_usage_credits.order(created_at: :desc).limit(10) do
        column :model
        column :credits_used
        column :prompt
        column :created_at
      end
    end
  end

  filter :client_name
  filter :client_email
  filter :status
  filter :package_type
end
