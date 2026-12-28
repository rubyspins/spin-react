# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "stringio"
require "tmpdir"
require "open3"
require_relative "../lib/spin_react"

class AdopterTest < Minitest::Test
  BIN = File.expand_path("../exe/spin-react", __dir__)

  def with_app(manager = "npm", package_overrides = {})
    Dir.mktmpdir("react app") do |root|
      package = {
        "name" => "existing",
        "dependencies" => { "react" => "^19", "react-dom" => "^19" },
        "devDependencies" => { "vite" => "^6" },
        "scripts" => { "dev" => "vite --host", "build" => "tsc -b && vite build", "predev" => "node prepare.mjs" }
      }.merge(package_overrides)
      File.write(File.join(root, "package.json"), JSON.pretty_generate(package) + "\n")
      File.write(File.join(root, manager == "npm" ? "package-lock.json" : "pnpm-lock.yaml"), "locked")
      File.write(File.join(root, "vite.config.ts"), "export default { server: { port: 5179 } }\n")
      yield root, package
    end
  end

  def test_dry_run_and_npm_adoption_are_reversible
    with_app do |root, original|
      config = File.read(File.join(root, "vite.config.ts"))
      package_path = File.join(root, "package.json")
      before = File.read(package_path)
      args = { backend_url: "http://127.0.0.1:7110", api_prefix: "/api/v1", out: StringIO.new }
      SpinReact.init(root, **args, dry_run: true)
      assert_equal before, File.read(package_path)
      refute File.exist?(File.join(root, SpinReact::Adopter::CONFIG_FILE))
      assert_equal File.realpath(root), SpinReact.init(root, **args)
      after = JSON.parse(File.read(package_path))
      assert_equal original["scripts"].merge("dev:road" => "npm run dev -- --config vite.spin-react.config.mjs"), after["scripts"]
      assert_equal original["dependencies"], after["dependencies"]
      assert_equal config, File.read(File.join(root, "vite.config.ts"))
      assert_equal "locked", File.read(File.join(root, "package-lock.json"))
      wrapper = File.join(root, SpinReact::Adopter::CONFIG_FILE)
      assert_includes File.read(wrapper), '"/api/v1"'
      assert_includes File.read(wrapper), '"http://127.0.0.1:7110"'
      SpinReact.init(root, **args)
      assert_equal after, JSON.parse(File.read(package_path))
      assert_raises(ArgumentError) { SpinReact.init(root, **args, api_prefix: "/other") }
    end
  end

  def test_pnpm_cli
    with_app("pnpm") do |root, _|
      out, err, status = Open3.capture3("ruby", BIN, "init", root)
      assert status.success?, err
      assert_includes out, "pnpm run dev:road"
      package = JSON.parse(File.read(File.join(root, "package.json")))
      assert_equal "pnpm run dev --config vite.spin-react.config.mjs", package["scripts"]["dev:road"]
    end
  end

  def test_invalid_project_or_conflict_does_not_modify_files
    with_app do |root, _|
      package = File.join(root, "package.json")
      before = File.read(package)
      assert_raises(ArgumentError) { SpinReact.init(root, backend_url: "file:///etc") }
      assert_raises(ArgumentError) { SpinReact.init(root, api_prefix: "api") }
      wrapper = File.join(root, SpinReact::Adopter::CONFIG_FILE)
      File.write(wrapper, "custom config")
      assert_raises(ArgumentError) { SpinReact.init(root) }
      assert_equal "custom config", File.read(wrapper)
      assert_equal before, File.read(package)
    end
    with_app("npm", "scripts" => { "dev" => "vite", "dev:road" => "custom" }) do |root, _|
      assert_raises(ArgumentError) { SpinReact.init(root) }
      refute File.exist?(File.join(root, SpinReact::Adopter::CONFIG_FILE))
    end
  end

  def test_declared_package_manager_resolves_two_lockfiles
    with_app("npm", "packageManager" => "pnpm@12.18.0") do |root, _|
      File.write(File.join(root, "pnpm-lock.yaml"), "locked")
      SpinReact.init(root, out: StringIO.new)
      assert_includes File.read(File.join(root, "package.json")), "pnpm run dev --config"
    end
  end
end
