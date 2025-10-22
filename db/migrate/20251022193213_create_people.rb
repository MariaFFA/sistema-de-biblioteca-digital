class CreatePeople < ActiveRecord::Migration[7.2]
  def change
    create_table :people do |t|
      t.string :nome
      t.date :data_nascimento

      t.timestamps
    end
  end
end
