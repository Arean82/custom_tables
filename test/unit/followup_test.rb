require File.expand_path('../../test_helper', __FILE__)

class FollowupTest < ActiveSupport::TestCase
  fixtures :users

  def setup
    @admin = User.find(1)
    User.current = @admin
  end

  def teardown
    User.current = nil
  end

  test 'requires a call customer' do
    followup = Followup.new
    assert_not followup.valid?
    assert_includes followup.errors[:call_customer], 'cannot be blank'
  end

  test 'requires a non negative integer followup count' do
    followup = Followup.new(call_customer: 'Acme', followup_count: -1)
    assert_not followup.valid?

    followup.followup_count = 1
    assert followup.valid?
  end

  test 'sets the creator on create' do
    followup = Followup.create!(call_customer: 'Acme')
    assert_equal @admin.id, followup.created_by_id
  end

  test 'does not accept system attributes' do
    names = Followup.new.safe_attribute_names
    assert_not_includes names, 'created_by_id'
    assert_not_includes names, 'created_at'
    assert_includes names, 'call_customer'
  end

  test 'filters by call customer' do
    Followup.create!(call_customer: 'Acme', followup_count: 1)
    Followup.create!(call_customer: 'Globex', followup_count: 1)

    assert_equal ['Acme'], Followup.like('acme').pluck(:call_customer)
  end
end
