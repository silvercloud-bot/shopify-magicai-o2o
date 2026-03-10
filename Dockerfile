FROM ruby:3.2-slim

RUN apt-get update -qq && apt-get install -y build-essential nodejs npm git libsqlite3-dev libyaml-dev pkg-config curl

WORKDIR /app

COPY web .

RUN cd frontend && npm install
RUN bundle install

ARG SHOPIFY_API_KEY
ARG SHOPIFY_API_SECRET
ARG HOST
ENV SHOPIFY_API_KEY=$SHOPIFY_API_KEY
ENV SHOPIFY_API_SECRET=$SHOPIFY_API_SECRET
ENV HOST=$HOST

RUN cd frontend && npm run build
RUN mkdir -p public/dist
RUN ln -sf /app/frontend/dist/index.html /app/public/dist/index.html
RUN ln -sf /app/frontend/dist/assets /app/public/assets

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["entrypoint.sh"]

CMD ["rails", "server", "-b", "0.0.0.0", "-p", "3000", "-e", "production"]

