# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - 2026-03-18

### Added

- Bearer token authentication via `Authorization: Bearer <token>` header
- SHA256 token hashing — raw tokens are never stored
- `TokenGate::Controller::Authenticatable` concern for protecting controllers
- Rake tasks: `token_gate:create`, `token_gate:list`, `token_gate:revoke`, `token_gate:rotate`
- Install generator for creating the migration (`rails generate token_gate:install`)
- Token expiry support with `EXPIRES_IN` (hours, days, weeks, months, years)
- Soft revoke with audit trail
- `last_used_at` tracking on every authentication
- Test suite (39 tests) covering core API, authentication, model, controller concern, and generator
- GitHub Actions CI (Ruby 3.2, 3.3, 3.4) and release workflow with RubyGems trusted publishing

### Fixed

- `authenticate!` now raises `AuthenticationError` for blank/missing tokens instead of returning `nil`, which previously bypassed controller authentication
