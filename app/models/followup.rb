class Followup < ActiveRecord::Base
  include Redmine::SafeAttributes

  SYSTEM_COLUMNS = %w[id created_by_id created_at updated_at].freeze

  belongs_to :creator, class_name: 'User', foreign_key: 'created_by_id'

  safe_attributes(*(column_names - SYSTEM_COLUMNS))

  validates :call_customer, presence: true, length: {maximum: 255}
  validates :followup_count, numericality: {only_integer: true, greater_than_or_equal_to: 0}

  scope :sorted, lambda { order(created_at: :desc) }
  scope :like, lambda {|term|
    if term.present?
      where('LOWER(call_customer) LIKE LOWER(?)', "%#{term.to_s.strip}%")
    else
      all
    end
  }

  before_create :set_creator

  def creator_name
    creator&.name
  end

  private

  def set_creator
    self.created_by_id ||= User.current.id if User.current&.logged?
  end
end
