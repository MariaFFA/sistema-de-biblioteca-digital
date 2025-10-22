class Article < Material 

  validates :doi, presence: true, uniqueness: true,
                  format: { with: /\A10\.\d{4,9}\/[-._;()\/:A-Z0-9]+\z/i, 
                            message: "não está em um formato DOI válido (ex: 10.1000/xyz123)" }

  validates :isbn, absence: true
  validates :numero_de_paginas, absence: true
  validates :duracao_minutos, absence: true
end