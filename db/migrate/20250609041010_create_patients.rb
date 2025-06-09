class CreatePatients < ActiveRecord::Migration[7.2]
  def change
    create_table :patients do |t|
      t.string :name, null: false
      t.date :date_of_birth, null: false
      t.string :gender
      t.string :contact_number
      t.string :email
      t.text :address
      t.string :guardian_name

      t.timestamps
    end
    
    add_index :patients, :name
    add_index :patients, :contact_number
    add_index :patients, :date_of_birth
  end
end
