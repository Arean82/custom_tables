module CustomTables
  module PermissionModule
    # A user has full access when they hold the manage_custom_tables permission,
    # or when custom group permissions are enabled and they belong to one of the
    # allowed groups.
    def custom_tables_user_has_full_access?(user = User.current)
      return true if user.admin?
      return true if user.allowed_to?(:manage_custom_tables, nil, global: true)

      settings = Setting.plugin_custom_tables || {}
      return false unless settings['enable_custom_permissions']

      allowed_group_ids = Array(settings['allowed_groups']).map(&:to_s)
      return false if allowed_group_ids.empty?

      user.groups.any? { |group| allowed_group_ids.include?(group.id.to_s) }
    end

    def check_manage_permission
      render_403 unless custom_tables_user_has_full_access?
    end
  end
end
