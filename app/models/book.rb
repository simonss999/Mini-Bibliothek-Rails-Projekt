class Book < ApplicationRecord
  # Beziehungen
  has_many :book_instances
  has_and_belongs_to_many :authors

  # Validierungen
  validates :isbn, presence: true,
    format: {
      with: /\A(?:\d{9}X|\d{10}|\d{13}|\d{1,5}-\d{1,7}-\d{1,7}-[\dX])\z/,
      message: "muss eine gültige ISBN-10 oder ISBN-13 sein"
    }
end
