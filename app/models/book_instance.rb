class BookInstance < ApplicationRecord
  belongs_to :book
  belongs_to :lended_by, class_name: 'User', optional: true
  belongs_to :reserved_by, class_name: 'User', optional: true
  belongs_to :user, optional: true

  validates :shelfmark, presence: true

  def available?
    status == 'available'
  end

  def borrowed?
    status == 'borrowed'
  end
end
