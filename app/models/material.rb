class Material < ApplicationRecord

  belongs_to :author, polymorphic: true
  belongs_to :user


  STATUS_VALIDOS = ['rascunho', 'publicado', 'arquivado']

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
  validates :status, presence: true, inclusion: { in: STATUS_VALIDOS }
  validates :author, presence: true
  validates :user, presence: true
  
end