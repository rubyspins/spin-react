# frozen_string_literal: true

require "spin_react"

raise "bad version" unless SpinReact::VERSION.is_a?(String) && !SpinReact::VERSION.empty?
raise "bad stack" unless SpinReact::STACK["react"] == "19.3.1"
raise "bad civet" unless SpinReact::STACK["@danielx/civet"] == "0.11.17"

puts "spin_react #{SpinReact::VERSION} (#{RUBY_ENGINE}): ok"
