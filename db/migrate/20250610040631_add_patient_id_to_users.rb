class AddPatientIdToUsers < ActiveRecord::Migration[7.2]
  def change
    add_reference :users, :patient, null: true, foreign_key: true
  end
end
