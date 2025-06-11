class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum role: { patient: 0, nurse: 1, doctor: 2, admin: 3 }

  belongs_to :patient, optional: true

  after_initialize :set_default_role, if: :new_record?

  def set_default_role
    self.role ||= :patient
  end

  def doctor_or_admin?
    doctor? || admin?
  end

  def medical_staff?
    nurse? || doctor? || admin?
  end
end
