# frozen_string_literal: true

require_relative "lib/spin_react/version"

Gem::Specification.new do |spec|
  spec.name = "spin-react"
  spec.version = SpinReact::VERSION
  spec.authors = ["Ruby Spins"]
  spec.summary = "React 19 + Civet frontend starter gem, standalone or with spin-road"
  spec.description = "Generates a React 19 + Civet frontend starter that also supports plain JS, JSX, TS and TSX side by side. Use standalone with `spin-react new` plug into Road with `road new NAME --frontend react`, or adopt an existing Vite React project with `spin-react init`."
  spec.license = "MIT"
  spec.homepage = "https://github.com/rubyspins/spin-react"
  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.2"
  spec.add_dependency "spin-frontend", "~> 0.1.0"

  frontend_files = File.readlines(File.join(__dir__, "templates/frontend/FILES"), chomp: true)
                       .reject { |l| l.empty? || l.start_with?("#") }
                       .map { |f| File.join("templates/frontend", f) }
  road_files = File.readlines(File.join(__dir__, "templates/road/FILES"), chomp: true)
                   .reject { |l| l.empty? || l.start_with?("#") }
                   .map { |f| File.join("templates/road", f) }

  spec.files = [
    "README.md",
    "CHANGELOG.md",
    "LICENSE",
    "spin.toml",
    "spin-react.rb",
    "spin_react.rb",
    "exe/spin-react",
    "templates/frontend/FILES",
    "templates/road/FILES",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *frontend_files,
    *road_files
  ].uniq
  spec.bindir = "exe"
  spec.executables = ["spin-react"]
  spec.require_paths = ["lib"]
end
