# frozen_string_literal: true

require "json"
require "uri"

module SpinReact
  # Opts an existing Vite/React application into a Road development proxy.
  module Adopter
    CONFIG_FILE = "vite.spin-react.config.mjs"
    CONFIG_NAMES = %w[vite.config.ts vite.config.js vite.config.mts vite.config.mjs vite.config.cts vite.config.cjs].freeze
    DEFAULT_BACKEND = "http://127.0.0.1:4593"
    DEFAULT_PREFIX = "/api"

    module_function

    def init(dir = Dir.pwd, backend_url: DEFAULT_BACKEND, api_prefix: DEFAULT_PREFIX, dry_run: false, out: $stdout)
      validate_options(backend_url, api_prefix)
      raise ArgumentError, "no such project directory: #{dir}" unless File.directory?(dir)

      root = File.realpath(dir)
      package_file = File.join(root, "package.json")
      unless File.file?(package_file) && !File.symlink?(package_file)
        raise ArgumentError, "expected a regular package.json in #{root}"
      end

      original = File.binread(package_file)
      package = JSON.parse(original)
      validate_package(package)
      manager = package_manager(root, package)
      config = existing_config(root)
      script = manager == "npm" ? "npm run dev -- --config #{CONFIG_FILE}" : "pnpm run dev --config #{CONFIG_FILE}"
      scripts = package.fetch("scripts")
      existing = scripts["dev:road"]
      if scripts.key?("dev:road") && existing != script
        raise ArgumentError, "refusing to replace existing dev:road script"
      end
      updated = original
      unless existing == script
        scripts["dev:road"] = script
        updated = JSON.pretty_generate(package) + "\n"
      end

      SpinFrontend::Adoption.apply(
        root,
        additions: {CONFIG_FILE => wrapper(config, backend_url, api_prefix)},
        replacement: ["package.json", original, updated],
        dry_run: dry_run, out: out
      )
      out.puts "next: start your Road backend, then #{manager} run dev:road"
      root
    rescue JSON::ParserError => error
      raise ArgumentError, "invalid package.json: #{error.message}"
    end

    def validate_options(backend_url, api_prefix)
      uri = URI.parse(backend_url)
      unless %w[http https].include?(uri.scheme) && uri.host && uri.userinfo.nil? &&
             ["", "/"].include?(uri.path) && !uri.query && !uri.fragment
        raise ArgumentError, "backend URL must be an HTTP(S) origin without credentials, path or query"
      end
      unless api_prefix.match?(%r{\A/[a-zA-Z0-9_-]+(?:/[a-zA-Z0-9_-]+)*\z})
        raise ArgumentError, "API prefix must be a path such as /api or /api/v1"
      end
    rescue URI::InvalidURIError
      raise ArgumentError, "invalid backend URL"
    end

    def validate_package(package)
      unless package.is_a?(Hash)
        raise ArgumentError, "package.json must contain an object"
      end
      dependencies = %w[dependencies devDependencies].flat_map do |key|
        section = package[key]
        section.is_a?(Hash) ? section.keys : []
      end
      unless %w[react react-dom vite].all? { |dependency| dependencies.include?(dependency) }
        raise ArgumentError, "expected React, React DOM and Vite dependencies"
      end
      scripts = package["scripts"]
      dev = scripts.is_a?(Hash) && scripts["dev"]
      unless dev.is_a?(String) && dev.match?(/\Avite(?:\s+[\w.=:\/\-]+)*\z/) &&
             !dev.match?(/(?:\A|\s)(?:--config(?:=|\s|\z)|-c(?:=|\s|\z))/)
        raise ArgumentError, "expected a Vite dev script without a custom --config"
      end
    end

    def package_manager(root, package)
      declared = package["packageManager"]
      if declared
        manager = declared.is_a?(String) && declared.split("@").first
        return manager if %w[npm pnpm].include?(manager)
        raise ArgumentError, "supported package managers are npm and pnpm"
      end
      npm = %w[package-lock.json npm-shrinkwrap.json].any? { |name| File.file?(File.join(root, name)) }
      pnpm = File.file?(File.join(root, "pnpm-lock.yaml"))
      if npm && pnpm
        raise ArgumentError, "multiple lockfiles found; declare packageManager in package.json"
      end
      return "pnpm" if pnpm
      return "npm" if npm
      if %w[yarn.lock bun.lock bun.lockb].any? { |name| File.file?(File.join(root, name)) }
        raise ArgumentError, "supported package managers are npm and pnpm"
      end
      raise ArgumentError, "expected an npm or pnpm lockfile or packageManager declaration"
    end

    def existing_config(root)
      configs = CONFIG_NAMES.select { |name| File.file?(File.join(root, name)) }
      unless configs.length == 1 && !File.symlink?(File.join(root, configs.first))
        raise ArgumentError, "expected exactly one local vite.config file"
      end
      configs.first
    end

    def wrapper(config, backend_url, api_prefix)
      <<~JS
        import { defineConfig } from "vite";
        import originalConfig from #{JSON.generate("./" + config)};

        const prefix = #{JSON.generate(api_prefix)};
        const target = process.env.BACKEND_URL || #{JSON.generate(backend_url)};

        function withRoadProxy(options = {}) {
          const proxy = options.proxy ?? {};
          if (Object.hasOwn(proxy, prefix)) {
            throw new Error(`spin-react: existing Vite proxy for ${prefix}; use a different API prefix or your original dev script`);
          }
          return { ...options, proxy: { [prefix]: { target, changeOrigin: false }, ...proxy } };
        }

        export default defineConfig(async (env) => {
          const config = await (typeof originalConfig === "function" ? originalConfig(env) : originalConfig);
          return {
            ...config,
            server: withRoadProxy(config.server),
            preview: withRoadProxy(config.preview),
          };
        });
      JS
    end
  end

  def self.init(dir = Dir.pwd, **options)
    Adopter.init(dir, **options)
  end
end
