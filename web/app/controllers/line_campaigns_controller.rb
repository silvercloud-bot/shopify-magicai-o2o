class LineCampaignsController < AuthenticatedController
  def index
    shop = current_shopify_session.shop
    render(json: LineCampaign.where(shopify_domain: shop).order(created_at: :desc))
  end

  def create
    shop = current_shopify_session.shop
    ids = []
    Array(params[:tags]).each do |t|
      ids |= fetch_customer_ids_by_tag(t)
    end
    Array(params[:segment_queries]).each do |q|
      ids |= fetch_customer_ids_by_query(q)
    end
    lc = LineCampaign.create!(
      shopify_domain: shop,
      name: params[:name],
      tags_json: Array(params[:tags]).to_json,
      template_kind: params[:template_kind],
      template_kind: params[:template_kind],
      message_text: params[:message_text],
      flex_json: params[:flex_json]&.to_json,
      run_at: params[:run_at],
      status: params[:run_at].present? ? "scheduled" : "draft",
      recipients_json: ids.to_json
    )
    if lc.run_at.present?
      LineCampaignJob.set(wait_until: lc.run_at).perform_later(lc.id)
    end
    render(json: { ok: true, campaign: lc })
  end

  def broadcast_by_tag
    tag = params[:tag].to_s
    message = params[:message].to_s
    if tag.empty? || message.empty?
      render(json: { error: "tag and message required" }, status: :bad_request) and return
    end
    ids = fetch_customer_ids_by_tag(tag)
    shop_domain = current_shopify_session.shop
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    service = LineMessagingService.new(token)
    LineLink.where(shopify_domain: shop_domain, customer_id: ids).find_each do |link|
      service.push(link.line_user_id, message)
    end
    render(json: { ok: true, count: ids.size })
  rescue => e
    render(json: { ok: false, error: e.message }, status: :internal_server_error)
  end

  def broadcast_by_segment
    seg_query = params[:query].to_s
    message = params[:message].to_s
    if seg_query.empty? || message.empty?
      render(json: { error: "query and message required" }, status: :bad_request) and return
    end
    ids = fetch_customer_ids_by_query(seg_query)
    shop_domain = current_shopify_session.shop
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    service = LineMessagingService.new(token)
    LineLink.where(shopify_domain: shop_domain, customer_id: ids).find_each do |link|
      service.push(link.line_user_id, message)
    end
    render(json: { ok: true, count: ids.size })
  rescue => e
    render(json: { ok: false, error: e.message }, status: :internal_server_error)
  end

  private

  def fetch_customer_ids_by_tag(tag)
    query = <<~GRAPHQL
      query($query: String!, $cursor: String) {
        customers(first: 100, query: $query, after: $cursor) {
          edges { cursor node { id } }
          pageInfo { hasNextPage }
        }
      }
    GRAPHQL
    ids = []
    cursor = nil
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query:, variables: { query: "tag:'#{tag}'", cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |edge|
        gid = edge.dig("node", "id")
        ids << gid.split("/").last if gid
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    ids
  end

  def fetch_customer_ids_by_query(seg_query)
    query = <<~GRAPHQL
      query($query: String!, $cursor: String) {
        customers(first: 100, query: $query, after: $cursor) {
          edges { cursor node { id } }
          pageInfo { hasNextPage }
        }
      }
    GRAPHQL
    ids = []
    cursor = nil
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query:, variables: { query: seg_query, cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |edge|
        gid = edge.dig("node", "id")
        ids << gid.split("/").last if gid
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    ids
  end
end
