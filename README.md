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

## Frontend stack

React 19, Civet, Vite, TypeScript, React Testing Library, Vitest and happy-dom. Requires Node.js >=22.12 and pnpm >=10. Exact versions are in `templates/frontend/package.json` and its committed lockfile.

The Civet `react` option emits React-compatible JSX class attributes. Plain TSX and JSX components can import Civet components and vice versa.

## Checks

```sh
bin/check
```
