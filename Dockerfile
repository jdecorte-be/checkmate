# Official Ruby images only: no apt step anywhere, so the build doesn't depend
# on Ubuntu/Debian mirrors (archive.ubuntu.com is unreachable from the Dokploy
# host). The full image already has the compiler puma's native extension needs.
FROM ruby:3.4.10 AS build

WORKDIR /app
ENV BUNDLE_WITHOUT="development:test" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle"

COPY Gemfile Gemfile.lock ./
RUN gem install bundler:4.0.3 --no-document \
 && bundle install --jobs 4 \
 && rm -rf /usr/local/bundle/cache

FROM ruby:3.4.10-slim
WORKDIR /app
ENV BUNDLE_WITHOUT="development:test" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    RACK_ENV="production" \
    PORT="3000"

COPY --from=build /usr/local/bundle /usr/local/bundle
COPY . .

RUN useradd --system --home /app app && chown -R app /app
USER app

EXPOSE 3000
CMD ["sh", "-c", "bundle exec puma -e production -p ${PORT}"]
