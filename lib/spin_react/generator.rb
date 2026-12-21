# frozen_string_literal: true

require "spin_frontend"

module SpinReact
  module Generator
    TEMPLATES_ROOT = File.expand_path("../../templates", __dir__)
    FRONTEND_DIR = File.join(TEMPLATES_ROOT, "frontend")
    ROAD_DIR = File.join(TEMPLATES_ROOT, "road")
    VERBATIM_FILES = %w[pnpm-lock.yaml].freeze
    NAME = SpinFrontend::Generator::NAME

    ENGINE = SpinFrontend::Generator.new(
      frontend_dir: FRONTEND_DIR, road_dir: ROAD_DIR, verbatim_files: VERBATIM_FILES
    )

    module_function

    def list_files(dir) = ENGINE.list_files(dir)
    def frontend_entries = ENGINE.frontend_entries
    def road_entries = ENGINE.road_entries
    def camel(name) = ENGINE.camel(name)
    def render(text, name) = ENGINE.render(text, name)

    def generate(name, path: Dir.pwd, dry_run: false, out: $stdout)
      ENGINE.generate(name, path: path, dry_run: dry_run, out: out)
    end
  end

  def self.generate(name, path: Dir.pwd, dry_run: false, out: $stdout)
    Generator.generate(name, path: path, dry_run: dry_run, out: out)
  end
end
