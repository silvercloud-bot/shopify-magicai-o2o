class SegmentsController < AuthenticatedController
  def index
    query = <<~GRAPHQL
      query($cursor: String) {
        segments(first: 100, after: $cursor) {
          edges { cursor node { id name query } }
          pageInfo { hasNextPage }
        }
      }
    GRAPHQL
    cursor = nil
    shop = current_shopify_session.shop
    segments = []
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query:, variables: { cursor: cursor })
      edges = resp.body.dig("data", "segments", "edges") || []
      edges.each do |e|
        n = e["node"]
        sc = SegmentCount.find_by(shopify_domain: shop, segment_id: n["id"])
        segments << { id: n["id"], name: n["name"], query: n["query"], count: sc&.count, computed_at: sc&.computed_at }
      end
      break unless resp.body.dig("data", "segments", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    render(json: segments)
  end

  def customers
    seg_query = params[:query].to_s
    if seg_query.empty?
      render(json: { error: "query required" }, status: :bad_request) and return
    end
    ids = []
    cursor = nil
    q = <<~GQL
      query($query: String!, $cursor: String) {
        customers(first: 100, query: $query, after: $cursor) {
          edges { cursor node { id } }
          pageInfo { hasNextPage }
        }
      }
    GQL
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query: q, variables: { query: seg_query, cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |edge|
        gid = edge.dig("node", "id")
        ids << gid.split("/").last if gid
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    render(json: { ids: ids, count: ids.size })
  end

  def refresh
    shop = current_shopify_session.shop
    list = params[:segments] || []
    list.each do |seg|
      SegmentCountJob.perform_later(
        shop_domain: shop,
        segment_id: seg[:id] || seg["id"],
        segment_name: seg[:name] || seg["name"],
        query: seg[:query] || seg["query"]
      )
    end
    if list.empty?
      query = <<~GRAPHQL
        query($cursor: String) {
          segments(first: 100, after: $cursor) {
            edges { cursor node { id name query } }
            pageInfo { hasNextPage }
          }
        }
      GRAPHQL
      cursor = nil
      loop do
        client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
        resp = client.query(query:, variables: { cursor: cursor })
        edges = resp.body.dig("data", "segments", "edges") || []
        edges.each do |e|
          n = e["node"]
          SegmentCountJob.perform_later(
            shop_domain: shop,
            segment_id: n["id"],
            segment_name: n["name"],
            query: n["query"]
          )
        end
        break unless resp.body.dig("data", "segments", "pageInfo", "hasNextPage")
        cursor = edges.last["cursor"]
      end
    end
    head :accepted
  end
end
