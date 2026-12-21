# spin-react

A Ruby gem for generating a **React 19 + Civet** frontend, supporting `.civet`, `.js`, `.jsx`, `.ts` and `.tsx` together. Uses the shared [spin-frontend](https://github.com/rubyspins/spin-frontend) generator.

## Standalone

```sh
gem install spin-react
spin-react new my-ui
cd my-ui
pnpm install --frozen-lockfile
pnpm dev
```

The starter calls a Road-compatible JSON API. Its Vite proxy defaults to `http://127.0.0.1:4593`; override with `BACKEND_URL`.

## With Road

```sh
gem install spin-road spin-react
road new bookstore --frontend react
cd bookstore
road spin-up
```

Road installs the locked frontend dependencies and starts both servers. Open the URL it prints.

```sh
bundle exec road test
bundle exec road build server.rb -o build/bookstore
```

Ship the executable and its sibling `build/bookstore.assets/` together. Node.js and pnpm are needed only during development and build.

For a Road project without `road.frontend.json`, start Road separately and run `pnpm dev` from `frontend/`.

## Adopt an existing React app

From a Vite React project with npm or pnpm, run:

```sh
spin-react init --backend-url http://127.0.0.1:4593 --api-prefix /api --dry-run
spin-react init --backend-url http://127.0.0.1:4593 --api-prefix /api
```

This adds `vite.spin-react.config.mjs` and a `dev:road` script. The script uses the existing Vite config, plugins and dev command. Start your Road API with its normal command and run `npm run dev:road` or `pnpm run dev:road` in the frontend.

Request `/api/...` from the frontend to use the proxy (or choose another prefix); `BACKEND_URL` overrides the configured backend. The original dev/build scripts and package manager remain available. If the selected API prefix is already proxied, use the existing config or select a different prefix.

The adoption command leaves application code and the backend layout alone. It requires a conventional Vite dev script and a single local Vite configuration. Review the two generated changes in Git; removing the wrapper and `dev:road` script reverses the setup.

## Frontend stack

React 19, Civet, Vite, TypeScript, React Testing Library, Vitest and happy-dom. Requires Node.js >=22.12 and pnpm >=10. Exact versions are in `templates/frontend/package.json` and its committed lockfile.

The Civet `react` option emits React-compatible JSX class attributes. Plain TSX and JSX components can import Civet components and vice versa.

## Checks

```sh
bin/check
bin/check-frontend
# With spin-road installed:
bin/check-road
# Include native tests and build with Road's Spinel toolchain:
ROAD_NATIVE=1 bin/check-road
```
