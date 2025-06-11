class PatientPolicy < ApplicationPolicy
  # NOTE: Up to Pundit v2.3.1, the inheritance was declared as
  # `Scope < Scope` rather than `Scope < ApplicationPolicy::Scope`.
  # In most cases the behavior will be identical, but if updating existing
  # code, beware of possible changes to the ancestors:
  # https://gist.github.com/Burgestrand/4b4bc22f31c8a95c425fc0e30d7ef1f5

  class Scope < ApplicationPolicy::Scope
    # NOTE: Be explicit about which records you allow access to!
    def resolve
      if user.admin?
        scope.all
      elsif user.medical_staff?
        scope.all
      elsif user.patient?
        # Patients can only see their own records
        # This assumes you have a patient_id column in your users table
        # If you don't, you'll need to establish this relationship
        scope.where(id: user.patient_id)
      else
        scope.none
      end
    end
  end

  def index?
    user.medical_staff?
  end

  def show?
    user.medical_staff? || record.id == user.patient_id
  end

  def create?
    user.medical_staff?
  end

  def update?
    user.doctor_or_admin?
  end

  def destroy?
    user.admin?
  end

  def search?
    user.medical_staff?
  end
end
