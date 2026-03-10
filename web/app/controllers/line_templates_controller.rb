class LineTemplatesController < AuthenticatedController
  def index
    shop = current_shopify_session.shop
    render(json: LineTemplate.where(shopify_domain: shop).order(:name))
  end

  def create
    shop = current_shopify_session.shop
    lt = LineTemplate.create!(
      shopify_domain: shop,
      name: params[:name],
      kind: params[:kind],
      content_json: params[:content_json]&.to_json,
      content_text: params[:content_text]
    )
    render(json: lt)
  end

  def update
    shop = current_shopify_session.shop
    lt = LineTemplate.find(params[:id])
    lt.update!(
      name: params[:name],
      kind: params[:kind],
      content_json: params[:content_json]&.to_json,
      content_text: params[:content_text]
    )
    render(json: lt)
  end

  def destroy
    LineTemplate.find(params[:id]).destroy!
    head :no_content
  end
end
