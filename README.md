# Redmine Custom Tables

[![CI](https://github.com/Arean82/custom_tables/actions/workflows/ci.yml/badge.svg)](https://github.com/Arean82/custom_tables/actions/workflows/ci.yml)
[![CodeQL](https://github.com/Arean82/custom_tables/actions/workflows/codeql.yml/badge.svg)](https://github.com/Arean82/custom_tables/actions/workflows/codeql.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Redmine](https://img.shields.io/badge/Redmine-5.x%20%7C%206.x%20%7C%207.x-blue.svg)](https://www.redmine.org)

**Version:** 1.0.0

**Author:** Arean Narrayan ([@Arean82](https://github.com/Arean82))

**Repository:** [https://github.com/Arean82/custom_tables](https://github.com/Arean82/custom_tables)

**Original Fork:** [frywer/custom_tables](https://github.com/frywer/custom_tables)

Custom Tables lets teams build relational tables inside Redmine using standard custom fields, embed them in issues and projects, and track customer follow-ups — all with role-based permissions, a REST API and export support.

---

![Custom Tables Preview](Images/custom_tables_v2.png)

## Features

### Custom tables and entities

* Create tables from the administration area and define columns with the standard Redmine field formats: String, Text, Integer, Float, Date, List, User and `Belongs to` relations between tables.
* Attach tables to projects and trackers; tables are shown inside issue details for matching trackers.
* Track authors and last editors on every record and keep a journal of changes.
* Bulk edit, context menu actions, CSV and PDF export.

### Customer follow-ups

* Dedicated follow-up register with call customer, next follow-up date, follow-up count, quote/renewal/tagging states and a description.
* Full CRUD UI, CSV export, REST API and dedicated permissions.

### Permissions

| Permission | Grants |
| --- | --- |
| `manage_custom_tables` | Create, edit and delete tables, columns and entities |
| `view_custom_tables` | View tables, entities and context exports |
| `manage_followups` | Create, edit and delete follow-ups |
| `view_followups` | View follow-ups and export CSV |

Permissions are global and are assigned to roles under **Administration → Roles and permissions**. Optionally, selected groups can be granted full access to custom tables from the plugin settings.

## Compatibility

| Component | Supported |
| --- | --- |
| Redmine | 5.1.x, 6.0.x, 7.0.x |
| Ruby | 3.2 or later, matching your Redmine release (4.x supported) |
| Rails | 6.1, 7.x, 8.1 (as required by your Redmine release) |
| Database | PostgreSQL, MySQL/MariaDB, SQLite |

## Installation

> Run `bundle` and `rake` commands from the **Redmine root directory**, never from inside the plugin directory.

1. Clone the plugin into `plugins`:

   ```bash
   cd /path/to/redmine   # your Redmine home directory (or cd $REDMINE_HOME)
   git clone https://github.com/Arean82/custom_tables.git
   ```

2. Install dependencies from the Redmine root:

   ```bash
   cd /path/to/redmine   # your Redmine home directory (or cd $REDMINE_HOME)
   bundle config set --local without 'development test'
   bundle install
   ```

3. Run the plugin migrations:

   ```bash
   bundle exec rake redmine:plugins:migrate RAILS_ENV=production
   ```

4. Restart Redmine.

## Usage

1. **Create a table:** Administration → Custom tables → New table.
2. **Define columns:** open the table and add columns. Use the `Belongs to` format with a parent table to relate records.
3. **Scope the table:** select the projects and trackers where it should appear.
4. **Grant permissions:** assign the plugin permissions to the relevant roles.
5. **Follow-ups:** Administration → Follow-ups (requires `view_followups` / `manage_followups`).

## REST API

All endpoints support JSON (`.json` or `Accept: application/json`) and XML (`.xml` or `Accept: application/xml`). Redmine API authentication and `rest_api_enabled` must be enabled.

| Method | Path | Description |
| --- | --- | --- |
| GET | `/custom_tables` | List tables |
| GET | `/custom_tables/:id` | Show a table and its entities |
| POST | `/custom_tables` | Create a table |
| PUT | `/custom_tables/:id` | Update a table |
| DELETE | `/custom_tables/:id` | Delete a table |
| GET | `/custom_tables/:custom_table_id/custom_entities` | List entities of a table |
| GET | `/custom_entities/:id` | Show an entity |
| POST | `/custom_entities` | Create an entity |
| PUT | `/custom_entities/:id` | Update an entity |
| DELETE | `/custom_entities/:id` | Delete an entity |
| GET | `/followups` | List follow-ups |
| GET | `/followups/:id` | Show a follow-up |
| POST | `/followups` | Create a follow-up |
| PUT | `/followups/:id` | Update a follow-up |
| DELETE | `/followups/:id` | Delete a follow-up |

Entity custom field values are exposed using their configured `External name`. Follow-ups additionally support CSV export via `/followups.csv`.

Example:

```bash
curl -H "X-Redmine-API-Key: $REDMINE_API_KEY" \
     -H "Content-Type: application/json" \
     https://redmine.example.com/followups.json
```

## Testing

The plugin ships with Minitest functional/unit tests and RSpec specs.

```bash
# from the Redmine root — the test group must be installed
bundle config set --local without 'development'
bundle install

bundle exec rake db:migrate RAILS_ENV=test
bundle exec rake redmine:plugins:migrate NAME=custom_tables RAILS_ENV=test
bundle exec rails test plugins/custom_tables/test
bundle exec rspec -I plugins/custom_tables/spec plugins/custom_tables/spec
```

Static checks (Ruby, ERB and YAML syntax):

```bash
ruby bin/ci_checks.rb
```

## CI/CD

| Workflow | Purpose |
| --- | --- |
| `ci.yml` | Static checks plus Minitest and RSpec against Redmine 5.1, 6.0 and 7.0 |
| `codeql.yml` | CodeQL security analysis for Ruby |
| `release.yml` | Publishes a GitHub release when a `v*` tag is pushed |
| `dependabot.yml` | Weekly Bundler and GitHub Actions dependency updates |

## Versioning

The project follows semantic versioning. Release history is documented in [CHANGELOG.md](CHANGELOG.md); the current release notes are in [RELEASE_NOTES.md](RELEASE_NOTES.md).

## Security

Please report vulnerabilities according to [SECURITY.md](SECURITY.md). Do not open public issues for security problems.

## License

This plugin is licensed under the MIT License. See [LICENSE](LICENSE).
