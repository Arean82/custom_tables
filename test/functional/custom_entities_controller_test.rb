require File.expand_path('../../test_helper', __FILE__)

class CustomEntitiesControllerTest < ActionController::TestCase
  fixtures :projects, :users

  def setup
    Setting.rest_api_enabled = '1'
    @admin = User.find(1)
    @api_key = @admin.api_key
    @request.session[:user_id] = @admin.id

    @custom_table = CustomTable.create!(name: 'Contacts', author_id: @admin.id, is_for_all: true)
    @custom_field = CustomEntityCustomField.create!(
      name: 'Name', field_format: 'string', custom_table_id: @custom_table.id,
      is_required: false, is_filter: true
    )
  end

  test 'should get new' do
    get :new, params: {custom_table_id: @custom_table.id}
    assert_response :success
    assert_template 'new'
  end

  test 'should get index' do
    get :index, params: {custom_table_id: @custom_table.id}
    assert_response :success
    assert_template 'index'
  end

  test 'should render index as json' do
    get :index, params: {custom_table_id: @custom_table.id, format: :json, key: @api_key}
    assert_response :success
  end

  test 'should redirect index without a table' do
    get :index
    assert_redirected_to custom_tables_path
  end
end
