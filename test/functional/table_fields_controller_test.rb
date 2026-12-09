require File.expand_path('../../test_helper', __FILE__)

class TableFieldsControllerTest < ActionController::TestCase
  fixtures :projects, :users

  def setup
    @admin = User.find(1)
    @request.session[:user_id] = @admin.id

    @custom_table = CustomTable.create!(name: 'Contacts', author_id: @admin.id)
    @custom_field = CustomEntityCustomField.create!(
      name: 'Name', field_format: 'string', custom_table_id: @custom_table.id,
      is_required: false, is_filter: true
    )
  end

  test 'should get new' do
    get :new, params: {custom_table_id: @custom_table.id}
    assert_response :success
    assert_template 'new'
    assert_select 'select#custom_field_field_format'
  end

  test 'should get edit' do
    get :edit, params: {id: @custom_field.id}
    assert_response :success
    assert_template 'edit'
    assert_select 'select#custom_field_field_format'
  end
end
