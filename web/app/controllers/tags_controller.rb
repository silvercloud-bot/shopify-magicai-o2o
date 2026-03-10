class TagsController < AuthenticatedController
  def customers
    q = <<~GQL
      query($cursor: String) {
        customers(first: 100, after: $cursor) {
          edges { cursor node { tags } }
          pageInfo { hasNextPage }
        }
      }
    GQL
    tags = {}
    cursor = nil
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: current_shopify_session)
      resp = client.query(query: q, variables: { cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |e|
        (e.dig("node", "tags") || []).each { |t| tags[t] = true }
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    render(json: { tags: tags.keys.sort })
  end
end
