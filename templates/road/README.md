# Inventory starter (React 19 + Civet)

A Road API service on SQLite (`GET /items/:id`, `POST /items`) paired with a React 19 + Civet
frontend in `frontend/` that also supports plain `.js`, `.jsx`, `.ts` and `.tsx` files side by
side.

## Requirements

- Ruby 3.3+ and Bundler (for the Road API)
- Node.js >= 22.12 and pnpm >= 10 (for `frontend/`)

## Run in development

```sh
road spin-up
```

When the project includes `road.frontend.json`, Road prepares the bundle, installs locked
frontend dependencies, runs migrations and starts both servers. Open the URL it prints.
Vite proxies `/items` to Road. Stop both servers with Ctrl-C.

```sh
bundle exec road test
bundle exec road build server.rb -o build/inventory
```

The test command runs frontend checks before the backend suite. Deploy `build/inventory`
and its sibling `build/inventory.assets/` together. The deployed app needs no Node.js or pnpm.

For older Road projects without `road.frontend.json`, run `bundle install`,
`bundle exec ruby server.rb migrate` and `bundle exec road server --port 4593`.
In a second terminal, run `pnpm install --frozen-lockfile && pnpm dev` in `frontend/`.
Use `bin/check` for the backend and `pnpm check` in `frontend/` for the frontend.

## Mixed languages

`frontend/` uses Civet by default (`autoLet`, `coffeeBooleans`, `coffeeComment`, `react` in
`frontend/civetconfig.json`), while `.js`, `.jsx`, `.ts` and `.tsx` work in the same project
with no extra config. Replace any `.civet` component (such as `src/components/ItemCard.civet`)
with a `.tsx` file directly if you prefer TypeScript JSX.

## API

| Request | Response |
|---|---|
| `POST /items {"name":"Pen","quantity":3}` | `201 {"id":1,"name":"Pen","quantity":3}` |
| `POST /items` with a blank name or a negative or non-integer quantity | `422 {"error":"invalid","fields":{...}}` |
| `GET /items/1` | `200 {"id":1,"name":"Pen","quantity":3}` |
| `GET /items/99`, unknown API paths | `404 {"error":"not_found"}` |

`quantity` defaults to 0.
