class Patient < ApplicationRecord
  has_many :vaccination_records, dependent: :restrict_with_error
  has_one :user

  validates :name, presence: true
  validates :date_of_birth, presence: true

  def age
    return nil unless date_of_birth

    now = Time.now.utc.to_date
    now.year - date_of_birth.year - (date_of_birth.to_date.change(year: now.year) > now ? 1 : 0)
  end

  def self.search(query)
    where("name ILIKE ? OR contact_number ILIKE ?", "%#{query}%", "%#{query}%")
  end
end
