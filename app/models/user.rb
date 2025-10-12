class User < ApplicationRecord
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :password, presence: true, confirmation: true
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :book_instances, foreign_key: :lended_by_id
  has_many :reservations, class_name: 'BookInstance', foreign_key: :reserved_by_id
  def full_name
    "#{given_name} #{family_name}"
  end
end
