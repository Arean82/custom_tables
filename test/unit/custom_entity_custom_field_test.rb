require File.expand_path('../../test_helper', __FILE__)

class CustomEntityCustomFieldTest < ActiveSupport::TestCase
  fixtures :users

  def setup
    @custom_table = CustomTable.create!(name: 'Contacts', author_id: User.find(1).id)
  end

  def test_belongs_to_field_format_is_registered
    assert_includes Redmine::FieldFormat.available_formats, 'belongs_to'
  end

  def test_belongs_to_field_requires_a_parent_table
    field = CustomEntityCustomField.new(name: 'Related contact', field_format: 'belongs_to', custom_table_id: @custom_table.id)
    assert_not field.valid?

    field.parent_table_id = @custom_table.id
    assert field.valid?
  end

  def test_regular_field_does_not_require_a_parent_table
    field = CustomEntityCustomField.new(name: 'Phone', field_format: 'string', custom_table_id: @custom_table.id, is_required: false, is_filter: true)
    assert field.valid?
  end
end
