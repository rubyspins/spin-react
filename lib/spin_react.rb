# frozen_string_literal: true

require_relative "spin_react/version"

if RUBY_ENGINE != "spinel"
  require_relative "spin_react/generator"
  require_relative "spin_react/road_frontend"
end
