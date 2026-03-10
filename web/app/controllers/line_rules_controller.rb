class LineRulesController < AuthenticatedController
  def index
    shop = current_shopify_session.shop
    render(json: LineRule.where(shopify_domain: shop).order(:event_type))
  end

  def create
    shop = current_shopify_session.shop
    lr = LineRule.create!(
      shopify_domain: shop,
      event_type: params[:event_type],
      tag: params[:tag],
      template_kind: params[:template_kind],
      message_text: params[:message_text],
      flex_json: params[:flex_json]&.to_json
    )
    render(json: lr)
  end

  def update
    lr = LineRule.find(params[:id])
    lr.update!(
      event_type: params[:event_type],
      tag: params[:tag],
      template_kind: params[:template_kind],
      message_text: params[:message_text],
      flex_json: params[:flex_json]&.to_json
    )
    render(json: lr)
  end

  def destroy
    LineRule.find(params[:id]).destroy!
    head :no_content
  end
end
