# Custom Tables 1.0.0

Release date: 2026-12-09

This is the first production release of the custom_tables plugin under semantic versioning. It delivers the custom table/entity feature set together with the new follow-up register, a complete REST API and CI/CD automation.

## Highlights

- **Custom tables and entities** with `Belongs to` relations, journal history, bulk edit, context menus, CSV/PDF export and issue/project embedding.
- **Customer follow-ups**: full CRUD UI, CSV export and JSON/XML API.
- **Permissions**: `manage_custom_tables`, `view_custom_tables`, `manage_followups`, `view_followups`.
- **REST API**: tables, entities and follow-ups in JSON and XML.
- **Quality**: Minitest and RSpec suites, static validation script, CI matrix for Redmine 5.1/6.0/7.0, CodeQL and Dependabot.

## Upgrade notes

1. Run the plugin migrations:

   ```bash
   bundle exec rake redmine:plugins:migrate RAILS_ENV=production
   ```

2. Restart Redmine.
3. Review role permissions and grant the new `view_followups` / `manage_followups` permissions where required.

## Tagging

Create the release tag from the repository root:

```bash
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0
```

Pushing the tag triggers the release workflow, which publishes this file as the GitHub release body.
