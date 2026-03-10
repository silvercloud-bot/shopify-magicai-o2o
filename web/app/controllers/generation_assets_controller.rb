class GenerationAssetsController < AuthenticatedController
  skip_before_action :verify_authenticity_token
  require 'httparty'

  def index
    project = find_or_create_project
    assets = project.generation_assets.where(status: 'completed').order(created_at: :desc).limit(50)
    render json: assets
  end

  def create
    project = find_or_create_project
    cost = 1

    unless project.sufficient_credits?(cost)
      render json: { error: 'Insufficient credits' }, status: :payment_required
      return
    end

    prompt = params[:prompt]
    
    # 1. Initiate Freepik Mystic Generation
    response = HTTParty.post(
      "https://api.freepik.com/v1/ai/mystic",
      headers: {
        "Content-Type" => "application/json",
        "x-freepik-api-key" => ENV['FREEPIK_API_KEY']
      },
      body: {
        prompt: prompt,
        aspect_ratio: "square_1_1",
        resolution: "2k"
      }.to_json
    )

    if response.success?
      task_id = response.parsed_response.dig("data", "id")
      
      asset = project.generation_assets.create!(
        prompt: prompt,
        engine: 'freepik',
        model: 'mystic',
        r2_key: task_id, # Store task_id here
        status: 'pending',
        credits_cost: cost
      )

      # Deduct credits
      project.deduct_credits!(cost, model: 'freepik-mystic', prompt: prompt, image_id: asset.id)
      
      render json: asset
    else
      render json: { error: "Freepik API Error: #{response.body}" }, status: :bad_gateway
    end
  end

  def status
    asset = GenerationAsset.find(params[:id])
    
    if asset.status == 'completed'
      render json: asset
      return
    end

    # 2. Check Freepik Status
    response = HTTParty.get(
      "https://api.freepik.com/v1/ai/mystic/#{asset.r2_key}",
      headers: {
        "x-freepik-api-key" => ENV['FREEPIK_API_KEY']
      }
    )

    if response.success?
      data = response.parsed_response.dig("data")
      status_str = data["status"] # e.g. "DONE", "PROCESSING"

      if status_str == "DONE" || status_str == "SUCCESS" || (data["image"] && data["image"]["url"])
        image_url = data.dig("image", "url")
        asset.update!(
          image_url: image_url,
          status: 'completed'
        )
      elsif status_str == "FAILED" || status_str == "ERROR"
        asset.update!(status: 'failed')
      end

      render json: asset
    else
      render json: { error: "Polling Error" }, status: :bad_gateway
    end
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
