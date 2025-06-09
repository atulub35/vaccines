class Vaccine < ApplicationRecord
  has_many :vaccination_records, dependent: :restrict_with_error
  
  validates :name, presence: true
  validates :barcode, presence: true, uniqueness: true
  
  def self.find_by_barcode(barcode)
    find_by(barcode: barcode)
  end
end
