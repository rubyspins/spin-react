# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "tmpdir"
require "fileutils"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))
require "spin-react"
require "spin_react"

class SpinReactTest < Minitest::Test
  BIN = File.expand_path("../exe/spin-react", __dir__)

  def test_require_spellings_and_metadata
    assert_equal SpinReact::VERSION, ::SpinReact::VERSION
    assert_equal "19.3.1", SpinReact::STACK["react"]
    assert_equal "0.11.17", SpinReact::STACK["@danielx/civet"]
  end

  def test_cli_help_and_version
    out, err, status = Open3.capture3("ruby", BIN, "help")
    assert_equal 0, status.exitstatus, err
    assert_includes out, "spin-react new NAME"
    assert_includes out, "road new NAME --frontend react"

    vout, verr, vstatus = Open3.capture3("ruby", BIN, "--version")
    assert_equal 0, vstatus.exitstatus, verr
    assert_equal "spin-react #{SpinReact::VERSION}\n", vout
  end

  def test_standalone_dry_run_and_generate_in_path_with_spaces
    Dir.mktmpdir do |tmp|
      spaced = File.join(tmp, "my projects")
      FileUtils.mkdir_p(spaced)

      out, err, status = Open3.capture3("ruby", BIN, "new", "bookstore", "--path", spaced, "--dry-run")
      assert_equal 0, status.exitstatus, err
      assert_includes out, "would create"
      assert_includes out, "pnpm-lock.yaml"
      refute File.exist?(File.join(spaced, "bookstore"))

      out, err, status = Open3.capture3("ruby", BIN, "new", "bookstore", "--path", spaced)
      assert_equal 0, status.exitstatus, err
      dest = File.join(spaced, "bookstore")
      assert File.directory?(dest)
      assert_includes out, %(next: cd "#{dest}" && pnpm install --frozen-lockfile && pnpm dev)

      pkg = File.read(File.join(dest, "package.json"))
      assert_includes pkg, '"name": "bookstore-frontend"'

      lock_src = File.read(File.expand_path("../templates/frontend/pnpm-lock.yaml", __dir__))
      lock_dst = File.read(File.join(dest, "pnpm-lock.yaml"))
      assert_equal lock_src, lock_dst

      # Refuses collision without modifying existing directory
      _, cerr, cstatus = Open3.capture3("ruby", BIN, "new", "bookstore", "--path", spaced)
      assert_equal 1, cstatus.exitstatus
      assert_includes cerr, "exists already"
    end
  end

  def test_invalid_name_and_missing_parent_leave_no_files
    Dir.mktmpdir do |tmp|
      _, err, status = Open3.capture3("ruby", BIN, "new", "BadName", "--path", tmp)
      assert_equal 2, status.exitstatus
      assert_includes err, "project name"
      assert_empty Dir.children(tmp)

      missing = File.join(tmp, "no-such-dir")
      _, err2, status2 = Open3.capture3("ruby", BIN, "new", "okapp", "--path", missing)
      assert_equal 1, status2.exitstatus
      assert_includes err2, "no such directory"
    end
  end

  def test_road_frontend_adapter_contract
    entries = SpinReact::RoadFrontend.entries
    paths = entries.map { |e| e[:path] }
    assert_includes paths, ".gitignore"
    assert_includes paths, "README.md"
    assert_includes paths, "frontend/package.json"
    assert_includes paths, "frontend/pnpm-lock.yaml"
    assert_includes paths, "frontend/src/App.civet"

    entries.each do |entry|
      assert File.file?(entry[:source]), "missing template file: #{entry[:source]}"
    end

    lock_entry = entries.find { |e| e[:path] == "frontend/pnpm-lock.yaml" }
    assert_equal true, lock_entry[:verbatim]

    pkg_entry = entries.find { |e| e[:path] == "frontend/package.json" }
    assert_equal false, pkg_entry[:verbatim]

    Dir.mktmpdir("react") do |tmp|
      dest = File.join(tmp, "my app")
      Dir.mkdir(dest)
      File.write(File.join(dest, "road.frontend.json"), "{}")
      assert_equal [%(next: cd "#{dest}" && road spin-up)], SpinReact::RoadFrontend.next_steps(dest)
    end

    steps = SpinReact::RoadFrontend.next_steps("/tmp/my apps/bookstore")
    assert_equal 2, steps.length
    assert_includes steps[0], '"/tmp/my apps/bookstore"'
    assert_includes steps[1], '"/tmp/my apps/bookstore/frontend"'
  end
end
