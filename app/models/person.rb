class Person < ApplicationRecord
  has_many :materials, as: :author, dependent: :restrict_with_error

  [cite_start]validates :nome, presence: true, length: { minimum: 3, maximum: 80 }
  [cite_start]validates :data_nascimento, presence: true
  
  validate :data_nascimento_nao_pode_ser_futura

  private

  def data_nascimento_nao_pode_ser_futura
    if data_nascimento.present? && data_nascimento > Date.today
      errors.add(:data_nascimento, "não pode ser uma data futura")
    end
  end
end