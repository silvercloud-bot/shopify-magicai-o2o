ActiveAdmin.register Plan do

  permit_params :name, :price, :credits, :plan_type, :features, :is_active

  index do
    selectable_column
    id_column
    column :name
    column :price
    column :credits
    column :plan_type
    column :is_active
    actions
  end
  
end
