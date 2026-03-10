ActiveAdmin.register Order do

  # See permitted parameters documentation:
  # https://github.com/activeadmin/activeadmin/blob/master/docs/2-resource-customization.md#setting-up-strong-parameters
  #
  # Uncomment all parameters which should be permitted for assignment
  #
  # permit_params :project_id, :plan_id, :amount, :status, :gateway, :payload, :stripe_payment_intent
  #
  # or
  #
  # permit_params do
  #   permitted = [:project_id, :plan_id, :amount, :status, :gateway, :payload, :stripe_payment_intent]
  #   permitted << :other if params[:action] == 'create' && current_user.admin?
  #   permitted
  # end
  
end
