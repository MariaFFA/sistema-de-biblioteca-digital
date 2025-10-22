class CreateMaterials < ActiveRecord::Migration[7.2]
  def change
    create_table :materials do |t|
      t.string :title
      t.text :description
      t.string :status
      t.string :type
      t.string :isbn
      t.integer :numero_de_paginas
      t.string :doi
      t.integer :duracao_minutos
      t.references :author, polymorphic: true, null: false
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
