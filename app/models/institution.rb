class Institution < ApplicationRecord
  has_many :materials, as: :author, dependent: :restrict_with_error

  validates :nome, presence: true, length: { minimum: 3, maximum: 120 }
  validates :cidade, presence: true, length: { minimum: 2, maximum: 80 }
end
