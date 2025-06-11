Rails.application.config.middleware.insert_before 0, Rack::Static, urls: [ "/vite-production" ], root: "public"

if defined?(ViteRuby)
  ViteRuby.configure do |config|
    # config.mode = "development"
    config.host = "localhost"
    config.port = 3036
    config.public_dir = "public"
    config.public_output_dir = "vite-production"
    config.skip_manifest = true
  end
end
