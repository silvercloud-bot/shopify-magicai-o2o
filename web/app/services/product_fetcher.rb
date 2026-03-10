# frozen_string_literal: true

class ProductFetcher < ApplicationService
  include ShopifyApp::AdminAPI::WithTokenRefetch

  GET_PRODUCTS_QUERY = <<~QUERY
    query getProducts($first: Int!) {
      products(first: $first) {
        edges {
          node {
            id
            title
            handle
            descriptionHtml
            images(first: 1) {
              edges {
                node {
                  url
                }
              }
            }
            variants(first: 10) {
              edges {
                node {
                  id
                  title
                  price
                  inventoryQuantity
                }
              }
            }
          }
        }
      }
    }
  QUERY

  def initialize(session:, id_token:, first: 50)
    super
    @session = session
    @id_token = id_token
    @first = first
  end

  def call
    response = with_token_refetch(@session, @id_token) do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: @session)
      client.query(query: GET_PRODUCTS_QUERY, variables: { first: @first })
    end

    raise StandardError, response.body["errors"].to_s if response.body["errors"]

    products = response.body.dig("data", "products", "edges").map do |edge|
      node = edge["node"]
      {
        id: node["id"],
        title: node["title"],
        handle: node["handle"],
        image_url: node.dig("images", "edges", 0, "node", "url"),
        variants: node.dig("variants", "edges").map { |v| v["node"] }
      }
    end

    products
  end
end
