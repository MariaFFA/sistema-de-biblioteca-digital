class Institution < ApplicationRecord
  has_many :materials, as: :author, dependent: :restrict_with_error

  [cite_start]validates :nome, presence: true, length: { minimum: 3, maximum: 120 } 
  [cite_start]validates :cidade, presence: true, length: { minimum: 2, maximum: 80 }
end