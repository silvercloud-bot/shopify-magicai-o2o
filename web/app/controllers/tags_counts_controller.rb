class TagsCountsController < AuthenticatedController
  def index
    q = <<~GQL
      query($cursor: String) {
        customers(first: 100, after: $cursor) {
          edges { cursor node { tags } }
          pageInfo { hasNextPage }
        }
      }
    GQL
    counts = Hash.new(0)
    cursor = nil
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query: q, variables: { cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |e|
        (e.dig("node", "tags") || []).each { |t| counts[t] += 1 }
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    render(json: counts.sort_by { |k, _| k }.map { |k, v| { tag: k, count: v } })
  end
end
