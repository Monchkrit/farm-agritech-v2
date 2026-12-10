# Farm AgriTech v2

Web application for planning gardens (rows, prisms, and soilcubes), tracking agricultural work and soil/plant reference data, and listing local produce in a marketplace.

## Development Setup (Docker)

Prerequisites: Docker and Docker Compose.

Optional environment variables (for payment processing and maps outside local fallback mode):

- `GOOGLE_MAPS_API_KEY` (optional for listing map display)
- `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_DOMAIN`, `SMTP_USER`, `SMTP_PASSWORD` (optional for `OrderMailer` production delivery)
- `AWS_ACCESS_KEY`, `AWS_SECRET_KEY`, `AWS_BUCKET` (defaults to local `:file` storage when `AWS_ACCESS_KEY` is unset)

Start PostgreSQL and the Rails server:

```bash
docker compose up -d
docker compose exec web bin/rails db:prepare db:seed
```

The application listens on `http://localhost:3000`. In development, `db:seed` creates an admin account (`admin@plantform.local` / `password123`).

### Running Tests and Security Checks

Stop the running `web` container before running RSpec on Windows/bind-mounted workspaces to avoid Sprockets cache lock contention:

```bash
docker compose stop web
docker compose run --rm -e RAILS_ENV=test web bash -lc "rm -rf tmp/cache/assets && bundle exec rspec"
docker compose run --rm web bundle exec bundle-audit check --update
docker compose run --rm web bundle exec brakeman --no-pager -f text
docker compose up -d web
```

## Modernization Notes

### Stack Comparison

| Component | Baseline (pre-upgrade) | Modernized |
| --- | --- | --- |
| Ruby | `3.0.2` (README previously noted `2.6.3`) | `3.3.14` |
| Rails | `7.0.8` | `8.0.5.2` (`load_defaults 8.0`) |
| Database | PostgreSQL | PostgreSQL 15 (`pg ~> 1.5`, Docker Compose) |
| App Server | Puma 5.x | Puma `7.2.4` |
| Asset Pipeline | Sprockets + `sass-rails` / `uglifier` / `coffee-rails` | Sprockets `4.4.1` + `dartsass-sprockets` (`3.2.1`) + Bootstrap `5.3.8` |
| Authentication | Devise 4.x | Devise `5.0.4` (plus `users.admin` role) |
| Uploads | CarrierWave `2.x` (`fog-aws`) | CarrierWave `3.1.4` (`image_processing 2.3.1`, local `:file` fallback) |
| Test Suite | RSpec 3.9.1 (`rspec-rails`) | RSpec `8.1.0` (`rspec-rails`) |

### Key Architectural and Dependency Changes

- **Containerized local runtime:** Added `Dockerfile.dev` (`ruby:3.3-bookworm`) and `docker-compose.yml` (`postgres:15` + `web`), and parameterized `config/database.yml` via `ENV`.
- **Dependency cleanup:** Removed unmaintained or incompatible gems (`rails_12factor`, `chromedriver-helper`, `coffee-rails` and 19 empty `.coffee` stubs, `sass-rails`, `uglifier`, `spring`/`spring-watcher-listen`, `figaro`, unused `simple_form`). Switched to `dartsass-sprockets`, `bootstrap ~> 4.6.2`, and `dotenv-rails`, and constrained `json ~> 2.7` for `rack-session` compatibility.
- **Ruby 3.3 `::Prism` collision fix:** Renamed the `Prism` ActiveRecord model to `GardenPrism` (`app/models/garden_prism.rb`, `self.table_name = "prisms"`) and updated associations/controllers to avoid colliding with Ruby 3.3's built-in `::Prism` parser module.
- **Rails 7.1 -> 8.0 compatibility:** Applied `bin/rails app:update` defaults across `7.1`, `7.2`, and `8.0`; cleaned up `before_action` lists for `raise_on_missing_callback_actions`; replaced removed `update_attributes` calls with `update`; updated HTTP status symbols (`:unprocessable_content`); configured CarrierWave `:file` fallback in test/unconfigured dev and Geocoder test stubs.
- **Local admin role:** Added `users.admin` (`db/migrate/20261210103500_add_admin_to_users.rb`), controller/view admin bypasses, and a development-only seed user.
- **Farm AgriTech feature & UI transfer:** Transferred functional features, images, and Bootstrap 5.3 UI from `farmagritech` (`1a14760`), including Agritech (`FAT PC`) listing attributes/specs (`db/migrate/20230920091134_add_agritech_to_listings.rb`), `Tool` and `Supply` scopes, Coinbase BTC/sats exchange-rate pricing (`BtcExchangeRateService` via `faraday`), the Reserve order workflow with shipping `county` (`db/migrate/20250127203532_add_county_to_orders.rb`), `OrderMailer` notifications, `pages/fatlsp` / `pages/btcpay`, and updated Farm AgriTech pages and layouts while keeping Rails 8.0, `GardenPrism`, and security controls intact.
- **Security hardening:** Upgraded `carrierwave` (`3.1.4` / `image_processing 2.3.1`) and `puma` (`7.2.4`) to resolve advisories; moved Google Maps and SMTP configuration to environment variables and replaced hardcoded Stripe keys with the Reserve workflow; added `ListingsController` authentication on `:destroy` and owner/admin authorization on listing `:edit`, `:update`, `:destroy` and order `:show`, `:update`; removed `:user_id` from strong-parameter permit lists; fixed an unclosed string literal in `app/views/gardens/_gardencrumb.html.erb`.

### Verification

- **Automated tests:** `bundle exec rspec` passes (`65 examples, 0 failures`) covering model validations/associations/BTC helpers, public pages, forms, authentication, and authorization rules, with zero deprecation warnings.
- **Dependency audit:** `bundle exec bundle-audit check --update` reports `0` known gem vulnerabilities.
- **Static security analysis:** `bundle exec brakeman --no-pager -f text` reports `0` parse errors and `0` application-code warnings. Brakeman emits one upstream `EOLRails` notice because official Rails `8.0.5.2` support ended on `2026-11-07` (an incremental `8.1` upgrade can be scheduled separately if desired).
- **Assets and runtime:** `bundle exec rails assets:precompile` succeeds with exit code `0` and zero warnings; live HTTP requests against `http://localhost:3000` return HTTP `200` for public pages, compiled CSS/JS/image assets, and authenticated admin routes (`/listings/new`, `/gardens/new`, `/farmer`, `/sales`, `/purchases`, `/users/edit`) with zero deprecation warnings or server errors in logs.
