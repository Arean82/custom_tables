require File.expand_path('../../test_helper', __FILE__)

class CustomTablesControllerTest < ActionController::TestCase
  fixtures :projects, :users

  def setup
    Setting.rest_api_enabled = '1'
    @admin = User.find(1)
    @api_key = @admin.api_key
    @request.session[:user_id] = @admin.id

    @custom_table = CustomTable.create!(name: 'Contacts', author_id: @admin.id)
    @custom_field = CustomEntityCustomField.create!(
      name: 'Name', field_format: 'string', custom_table_id: @custom_table.id,
      is_required: false, is_filter: true
    )
  end

  test 'should get index' do
    get :index
    assert_response :success
  end

  test 'should get new' do
    get :new
    assert_response :success
    assert_template 'new'
    assert_select 'input#custom_table_name'
  end

  test 'should create' do
    assert_difference 'CustomTable.count' do
      post :create, params: {custom_table: {name: 'CRM'}}
    end
    assert_redirected_to custom_table_path(CustomTable.last)
    table = CustomTable.find_by(name: 'CRM')
    assert_not_nil table
    assert_equal 'CRM', table.name
  end

  test 'should get edit' do
    get :edit, params: {id: @custom_table.id}
    assert_response :success
    assert_template 'edit'
    assert_select 'input#custom_table_name'
    assert_select 'div.tabs a#tab-general'
    assert_select 'div.tabs a#tab-custom_fields'
    assert_select 'div#tab-content-general'
    assert_select 'div#tab-content-custom_fields'
  end

  test 'should update' do
    put :update, params: {id: @custom_table.id, custom_table: {name: 'New name'}}
    assert_redirected_to edit_custom_table_path(@custom_table.id)
    assert_equal 'New name', @custom_table.reload.name
  end

  test 'should destroy' do
    assert_difference 'CustomTable.count', -1 do
      delete :destroy, params: {id: @custom_table.id}
    end
    assert_redirected_to custom_tables_path
    assert_equal 0, CustomTable.where(id: @custom_table.id).count
  end

  test 'should render index as json' do
    get :index, params: {format: :json, key: @api_key}
    assert_response :success
  end

  test 'should render show as json' do
    get :show, params: {id: @custom_table.id, format: :json, key: @api_key}
    assert_response :success
  end
end
