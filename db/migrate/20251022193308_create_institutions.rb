class CreateInstitutions < ActiveRecord::Migration[7.2]
  def change
    create_table :institutions do |t|
      t.string :nome
      t.string :cidade

      t.timestamps
    end
  end
end
