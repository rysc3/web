FROM ruby:3.2.0

# libsqlite3-dev already ships in the full ruby image, so there is no apt step:
# bullseye-security was removed from deb.debian.org and apt-get install 404s.
#
# No Node and no Yarn: webpacker is commented out of the Gemfile, there is no
# execjs/uglifier/terser, nothing calls javascript_pack_tag, and no asset
# reads from node_modules. The JavaScript on this site is one plain Sprockets
# file. Installing a Node toolchain only added build time and a deprecated
# apt-key step that will eventually stop working.

WORKDIR /app

# Gems first, so a source-only change does not reinstall them.
COPY Gemfile Gemfile.lock ./
RUN gem install bundler:2.4.22 && \
    bundle install --jobs 4 --retry 3

COPY . .

# Baked into the image for production. In development the bind mount shadows
# this and Sprockets compiles on demand, which is why dev never needed it.
RUN SECRET_KEY_BASE=dummy bundle exec rake assets:precompile

EXPOSE 3000

ENTRYPOINT ["/app/bin/docker-entrypoint"]

# Shell form on purpose: the exec form does not expand ${PORT}, so the old
# exec-form CMD passed the literal string "${PORT:-3000}" as the port.
CMD bundle exec rails server -b 0.0.0.0 -p ${PORT:-3000}
