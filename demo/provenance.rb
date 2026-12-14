require "digest"

RSpec.configure do |config|
  config.before(:suite) do
    spec = Gem.loaded_specs.fetch("grape")
    root = File.realpath(spec.full_gem_path)
    route, line = Grape::Router::Route.instance_method(:initialize).source_location
    raise "Unexpected route source" unless File.realpath(route) == "#{root}/lib/grape/router/route.rb"
    loaded = $LOADED_FEATURES.grep(%r{/lib/grape(?:/|\.rb$)})
    raise "Mixed Grape sources" unless loaded.all? { |file| File.realpath(file).start_with?("#{root}/") }
    archive = File.expand_path("../../cache/#{spec.full_name}.gem", root)
    digest = Digest::SHA256.file(archive).hexdigest
    raise "Wrong installed artifact" unless digest == Digest::SHA256.file("/inputs/change.gem").hexdigest
    puts RUBY_DESCRIPTION, "Bundler #{Bundler::VERSION}", "Grape #{Grape::VERSION} at #{root}"
    puts "installed gem SHA256 #{digest}"
    puts "Route#initialize #{route}:#{line} SHA256 #{Digest::SHA256.file(route).hexdigest}"
    puts "Gemfile.lock SHA256 #{Digest::SHA256.file("Gemfile.lock").hexdigest}"
  end
end
