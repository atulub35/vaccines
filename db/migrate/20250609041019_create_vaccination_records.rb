class CreateVaccinationRecords < ActiveRecord::Migration[7.2]
  def change
    create_table :vaccination_records do |t|
      t.references :patient, null: false, foreign_key: true
      t.references :vaccine, null: false, foreign_key: true
      t.datetime :administered_at, null: false
      t.string :administrator
      t.string :location
      t.string :dosage
      t.text :notes
      t.string :batch_number

      t.timestamps
    end
    
    add_index :vaccination_records, :administered_at
    add_index :vaccination_records, :batch_number
  end
end
