class Video < Material 

  validates :duracao_minutos, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validates :isbn, absence: true
  validates :numero_de_paginas, absence: true
  validates :doi, absence: true
end