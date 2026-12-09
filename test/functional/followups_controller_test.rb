require File.expand_path('../../test_helper', __FILE__)

class FollowupsControllerTest < ActionController::TestCase
  fixtures :users

  def setup
    Setting.rest_api_enabled = '1'
    @admin = User.find(1)
    @api_key = @admin.api_key
    @request.session[:user_id] = @admin.id

    @followup = Followup.create!(call_customer: 'Acme', followup_count: 2, send_quote: true)
  end

  test 'should get index' do
    get :index
    assert_response :success
    assert_template 'index'
  end

  test 'should filter index' do
    get :index, params: {call_customer: 'Acme'}
    assert_response :success
    assert_select 'td', text: 'Acme'
  end

  test 'should export csv' do
    get :index, params: {format: :csv}
    assert_response :success
    assert_match 'Acme', response.body
  end

  test 'should get new' do
    get :new
    assert_response :success
    assert_template 'new'
    assert_select 'input#followup_call_customer'
  end

  test 'should show' do
    get :show, params: {id: @followup.id}
    assert_response :success
    assert_template 'show'
  end

  test 'should create' do
    assert_difference 'Followup.count' do
      post :create, params: {followup: {call_customer: 'Globex', followup_count: 1}}
    end
    assert_redirected_to followups_path
    followup = Followup.find_by(call_customer: 'Globex')
    assert_not_nil followup
    assert_equal @admin.id, followup.created_by_id
  end

  test 'should reject invalid create' do
    assert_no_difference 'Followup.count' do
      post :create, params: {followup: {call_customer: ''}}
    end
    assert_response :success
    assert_template 'new'
  end

  test 'should get edit' do
    get :edit, params: {id: @followup.id}
    assert_response :success
    assert_template 'edit'
  end

  test 'should update' do
    put :update, params: {id: @followup.id, followup: {call_customer: 'Acme Updated'}}
    assert_redirected_to followups_path
    assert_equal 'Acme Updated', @followup.reload.call_customer
  end

  test 'should destroy' do
    assert_difference 'Followup.count', -1 do
      delete :destroy, params: {id: @followup.id}
    end
    assert_redirected_to followups_path
  end

  test 'should render index as json' do
    get :index, params: {format: :json, key: @api_key}
    assert_response :success
    assert_match 'Acme', response.body
  end

  test 'should render show as json' do
    get :show, params: {id: @followup.id, format: :json, key: @api_key}
    assert_response :success
    assert_match 'Acme', response.body
  end

  test 'should deny access without permission' do
    @request.session[:user_id] = 2
    get :index
    assert_response :forbidden
  end
end
