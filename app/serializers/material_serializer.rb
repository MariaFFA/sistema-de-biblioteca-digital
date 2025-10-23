class MaterialSerializer
  include JSONAPI::Serializer

  attributes :id, :title, :description, :status, :type, 
             :created_at, :updated_at

  attribute :user_id
  attribute :author_id
  attribute :author_type

  attribute :isbn, if: Proc.new { |record| record.is_a?(Book) }
  attribute :numero_de_paginas, if: Proc.new { |record| record.is_a?(Book) }
  attribute :doi, if: Proc.new { |record| record.is_a?(Article) }
  attribute :duracao_minutos, if: Proc.new { |record| record.is_a?(Video) }

end