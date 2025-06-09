class CreateVaccines < ActiveRecord::Migration[7.2]
  def change
    create_table :vaccines do |t|
      t.string :name, null: false
      t.string :manufacturer
      t.string :batch_number
      t.string :barcode, null: false
      t.text :description
      t.date :expiration_date

      t.timestamps
    end
    
    add_index :vaccines, :barcode, unique: true
    add_index :vaccines, :name
  end
end
