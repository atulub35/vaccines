class VaccinationRecord < ApplicationRecord
  belongs_to :patient
  belongs_to :vaccine
  
  validates :administered_at, presence: true
  
  before_validation :set_default_administered_at
  
  scope :recent, -> { order(administered_at: :desc) }
  
  def self.create_from_barcode(barcode, patient_id, params = {})
    vaccine = Vaccine.find_by_barcode(barcode)
    return nil unless vaccine
    
    create(
      vaccine: vaccine,
      patient_id: patient_id,
      administered_at: params[:administered_at] || Time.current,
      administrator: params[:administrator],
      location: params[:location],
      batch_number: params[:batch_number] || vaccine.batch_number,
      dosage: params[:dosage],
      notes: params[:notes]
    )
  end
  
  private
  
  def set_default_administered_at
    self.administered_at ||= Time.current
  end
end
