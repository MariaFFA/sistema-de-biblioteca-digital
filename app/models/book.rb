class Book < Material

  validates :isbn, presence: true, uniqueness: true, length: { is: 13 },
                   format: { with: /\A\d+\z/, message: "deve conter apenas números" }
  
  validates :numero_de_paginas, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validates :doi, absence: true
  validates :duracao_minutos, absence: true
end