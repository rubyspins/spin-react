# frozen_string_literal: true

require_relative "version"
require_relative "generator"

module SpinReact
  # Optional plugin adapter loaded by `road new NAME --frontend react`.
  module RoadFrontend
    module_function

    def entries = Generator.road_entries
    def next_steps(dest) = SpinFrontend.road_next_steps(dest)
  end
end
