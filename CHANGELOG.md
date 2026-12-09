# Changelog

All notable changes to this project are documented in this file.
This project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-09

### Added

- Customer follow-ups feature: model validations, CRUD controller, HTML views, CSV export, JSON/XML API and `view_followups` / `manage_followups` permissions.
- REST API views for custom tables (`index`, `show`), custom entities (`index`, `show`) and follow-ups (`index`, `show`), supporting JSON and XML.
- Dedicated custom entity index view.
- Unit tests for `belongs_to` field format registration/validation and follow-ups, plus functional tests for follow-up CRUD, CSV and API.
- GitHub Actions CI for Redmine 5.1, 6.0 and 7.0; CodeQL analysis; tag-driven release workflow; Dependabot configuration.
- `bin/ci_checks.rb` static validator for Ruby, ERB and YAML.
- `SECURITY.md` and MIT `LICENSE`.

### Fixed

- Plugin patches and the permission module are now applied reliably; the previous nested `to_prepare` prevented initialisers from running.
- `belongs_to` custom field format is registered and validated; its form partial no longer queries a dropped column.
- Incomplete permission mappings: all table, field and entity actions are now covered.
- `TableFieldsController` no longer inherits the core admin-only guard.
- Entity detail pages honour view permissions instead of requiring edit rights.
- Note creation posts with the correct HTTP method; context export no longer raises `UnknownFormat`.
- Query view permission corrected to `view_custom_tables`; nil-safe query columns.
- PDF exports stream binary data with `send_data`.
- Removed hardcoded role checks in favour of permissions.
- Removed dead code (`CustomTables::Config` references, record restriction patch, controller patch, unused templates).
- RSpec and Minitest suites repaired: environment paths, transactional setup, Rails 8 test parameters, API key authentication, fixture cleanup.

### Security

- All plugin controllers enforce permissions through Redmine's access control.
- API endpoints require Redmine API authentication.

## [0.0.0]

- Initial fork of `frywer/custom_tables`.
