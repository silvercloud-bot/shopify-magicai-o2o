class CreditsController < AuthenticatedController
  def index
    project = find_or_create_project
    render json: {
      credits_total: project.credits_remaining,
      credits_used: project.credits_used,
      status: project.status
    }
  end

  private

  def find_or_create_project
    CommercialProject.find_or_create_by!(shopify_domain: current_shop.shopify_domain) do |p|
      p.client_name = current_shop.shopify_domain
      p.credits_total = 10
      p.status = 'active'
    end
  end
end
