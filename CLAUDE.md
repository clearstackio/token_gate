# CLAUDE.md — token_gate

## What This Is

`token_gate` is a Ruby gem (Rails engine) that provides lightweight bearer token authentication for Rails API-only apps. It is designed for machine-to-machine auth — no users, no sessions, no JWT, no OAuth.

Tokens are generated with `SecureRandom.hex(32)`, hashed with SHA256, and stored in a `token_gate_api_tokens` SQLite/ActiveRecord table. The raw token is shown once at creation and never stored.

## File Layout

```
lib/
  token_gate.rb                          ← Core module: create!, authenticate!, revoke!, list, digest
  token_gate/version.rb                  ← VERSION constant
  token_gate/engine.rb                   ← Rails::Engine, isolate_namespace, autoload paths
  token_gate/controller/authenticatable.rb ← before_action concern for controllers
  tasks/token_gate.rake                  ← Rake tasks: create, list, revoke, rotate
  generators/token_gate/install/         ← Install generator + migration template
app/
  models/token_gate/api_token.rb         ← ActiveRecord model (token_gate_api_tokens table)
```

## How It Works

1. Host app adds `gem "token_gate"` to Gemfile
2. `rails generate token_gate:install` creates the migration
3. `rails db:migrate` creates the `token_gate_api_tokens` table
4. `rails token_gate:create NAME=my-service` generates a token (shown once)
5. Controller includes `TokenGate::Controller::Authenticatable`
6. Incoming requests must send `Authorization: Bearer <token>`
7. Concern hashes the token, looks up digest in DB, returns 401 if invalid

## Key Design Decisions

- **No raw token storage.** Only SHA256 digests are persisted. Raw tokens cannot be recovered.
- **Soft revoke.** `active: false` disables a token without deleting the record (audit trail).
- **Rotate = revoke + rename old + create new.** Old record kept with timestamped name for audit.
- **`last_used_at` updated on every auth.** Uses `update_column` to skip validations/callbacks for speed.
- **No rate limiting.** Out of scope — use Rack::Attack or similar at the middleware layer.
- **No scopes/permissions.** A token is either valid or not. Fine-grained authz is the host app's concern.

## Table Schema

```
token_gate_api_tokens
  id            integer PK
  name          string  NOT NULL, UNIQUE  — human label ("esp-scheduler")
  token_digest  string  NOT NULL, UNIQUE  — SHA256 hex digest
  active        boolean NOT NULL, DEFAULT true
  expires_at    datetime NULL             — NULL = never expires
  last_used_at  datetime NULL
  created_at    datetime
  updated_at    datetime
```

## Rake Tasks

```bash
rails token_gate:create NAME=esp-scheduler              # create, show raw token once
rails token_gate:create NAME=temp EXPIRES_IN=24h         # with expiry (h/d/w/m/y)
rails token_gate:list                                    # show all tokens (no secrets)
rails token_gate:revoke NAME=esp-scheduler               # soft-disable
rails token_gate:rotate NAME=esp-scheduler               # revoke old + create new
```

## Controller Integration

```ruby
# Protect all actions:
include TokenGate::Controller::Authenticatable

# Protect only specific actions:
include TokenGate::Controller::Authenticatable
skip_before_action :authenticate_api_token!, only: [:index, :show]
```

`current_api_token` is available in the controller after authentication.

## Code Conventions

- No external dependencies beyond Rails (>= 7.0)
- Engine uses `isolate_namespace TokenGate`
- Model lives in `app/models/` (engine autoload), concern lives in `lib/` (autoloaded via `autoload`)
- All public API is on the `TokenGate` module itself (class methods)
- Errors: `TokenGate::AuthenticationError`, `TokenGate::TokenExpiredError`, `TokenGate::TokenRevokedError`

## Testing (in host app)

Mock `TokenGate.authenticate!` in controller specs or create test tokens in setup:

```ruby
record, raw_token = TokenGate.create!(name: "test")
get endpoint, headers: { "Authorization" => "Bearer #{raw_token}" }
```

## What NOT To Do

- Do not store raw tokens anywhere — only digests
- Do not add user/session/login features — this is for machine tokens only
- Do not add OAuth or JWT — that's a different gem
- Do not add rate limiting — use Rack::Attack
- Do not add scopes/roles — keep it simple, one concern: is this token valid?
