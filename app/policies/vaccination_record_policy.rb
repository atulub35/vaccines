class VaccinationRecordPolicy < ApplicationPolicy
  # NOTE: Up to Pundit v2.3.1, the inheritance was declared as
  # `Scope < Scope` rather than `Scope < ApplicationPolicy::Scope`.
  # In most cases the behavior will be identical, but if updating existing
  # code, beware of possible changes to the ancestors:
  # https://gist.github.com/Burgestrand/4b4bc22f31c8a95c425fc0e30d7ef1f5

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.medical_staff?
        scope.all
      elsif user.patient?
        # Patients can only see their own vaccination records
        # This assumes you have a patient_id column in your users table
        scope.joins(:patient).where(patients: { id: user.patient_id })
      else
        scope.none
      end
    end
  end

  def index?
    true # Everyone can view the index
  end

  def show?
    user.medical_staff? || record.patient_id == user.patient_id
  end

  def create?
    user.medical_staff?
  end

  def update?
    user.doctor_or_admin?
  end

  def destroy?
    user.doctor_or_admin?
  end

  def scan?
    user.medical_staff?
  end
end
