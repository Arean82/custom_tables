# init.rb
Redmine::Plugin.register :custom_tables do
  name 'Custom Tables plugin'
  author 'Arean Narrayan'
  description 'Custom tables, custom entities and customer follow-ups for Redmine'
  version '1.0.0'
  requires_redmine :version_or_higher => '5.0.0'
  url 'https://github.com/Arean82/custom_tables'
  author_url 'https://github.com/Arean82/'

  # Add settings configuration
  settings default: { 'allowed_groups' => [], 'enable_custom_permissions' => false },
           partial: 'custom_tables/settings'

  permission :manage_custom_tables, {
    custom_tables: [:new, :create, :edit, :update, :destroy, :context_menu],
    table_fields: [:new, :create, :edit, :update, :destroy],
    custom_entities: [:new, :edit, :create, :update, :destroy, :context_menu, :bulk_edit, :bulk_update, :add_belongs_to, :new_note],
  }, global: true

  permission :view_custom_tables, {
    custom_tables: [:index, :show],
    custom_entities: [:index, :show, :context_export],
  }, global: true

  permission :manage_followups, {
    followups: [:new, :create, :edit, :update, :destroy],
  }, global: true

  permission :view_followups, {
    followups: [:index, :show],
  }, global: true

  Redmine::FieldFormat::UserFormat.customized_class_names << 'CustomEntity' unless Redmine::FieldFormat::UserFormat.customized_class_names.include?('CustomEntity')
end

Redmine::MenuManager.map :admin_menu do |menu|
  menu.push :custom_tables, :custom_tables_path, caption: :label_custom_tables,
            :html => {:class => 'icon icon-table-multiple'},
            :icon => 'table-multiple'
  menu.push :followups, :followups_path, caption: :label_followups,
            :html => {:class => 'icon icon-time'},
            :icon => 'time'
end

require_relative 'lib/custom_tables/permission_module'
require_relative 'lib/custom_tables/acts_as_journalize'
require_relative 'lib/custom_tables/table_fields/format/belongs_to'
require_relative 'lib/custom_tables/hooks'
require_relative 'lib/custom_tables/patches/issue_patch'
require_relative 'lib/custom_tables/patches/project_patch'
require_relative 'lib/custom_tables/patches/custom_value_patch'
require_relative 'lib/custom_tables/patches/custom_field_value_patch'
require_relative 'lib/custom_tables/patches/application_helper_patch'
require_relative 'lib/custom_tables/patches/user_format_patch'
require_relative 'lib/custom_tables/patches/lib/issue_pdf_helper_patch'

# Plugin initializers are already executed inside Rails' to_prepare cycle, so the
# patches are applied directly here. Guarded includes keep them idempotent when
# the application reloads in development.
Issue.send(:include, CustomTables::Patches::IssuePatch) unless Issue.included_modules.include?(CustomTables::Patches::IssuePatch)
Project.send(:include, CustomTables::Patches::ProjectPatch) unless Project.included_modules.include?(CustomTables::Patches::ProjectPatch)
CustomValue.send(:include, CustomTables::Patches::CustomValuePatch) unless CustomValue.included_modules.include?(CustomTables::Patches::CustomValuePatch)
CustomFieldValue.send(:include, CustomTables::Patches::CustomFieldValuePatch) unless CustomFieldValue.included_modules.include?(CustomTables::Patches::CustomFieldValuePatch)
ApplicationHelper.send(:include, CustomTables::Patches::ApplicationHelperPatch) unless ApplicationHelper.included_modules.include?(CustomTables::Patches::ApplicationHelperPatch)

if defined?(Redmine::Export::PDF::IssuesPdfHelper)
  Redmine::Export::PDF::IssuesPdfHelper.send(:include, CustomTables::Patches::Lib::IssuePdfHelperPatch) unless Redmine::Export::PDF::IssuesPdfHelper.included_modules.include?(CustomTables::Patches::Lib::IssuePdfHelperPatch)
end

Redmine::FieldFormat::UserFormat.send(:prepend, CustomTables::Patches::UserFormatPatch) unless Redmine::FieldFormat::UserFormat.ancestors.include?(CustomTables::Patches::UserFormatPatch)

# Include the permission module in custom tables controllers
[CustomEntitiesController, CustomTablesController, TableFieldsController].each do |controller|
  controller.include(CustomTables::PermissionModule) unless controller.include?(CustomTables::PermissionModule)
end
