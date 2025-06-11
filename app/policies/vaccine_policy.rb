class VaccinePolicy < ApplicationPolicy
  # NOTE: Up to Pundit v2.3.1, the inheritance was declared as
  # `Scope < Scope` rather than `Scope < ApplicationPolicy::Scope`.
  # In most cases the behavior will be identical, but if updating existing
  # code, beware of possible changes to the ancestors:
  # https://gist.github.com/Burgestrand/4b4bc22f31c8a95c425fc0e30d7ef1f5

  class Scope < ApplicationPolicy::Scope
    # NOTE: Be explicit about which records you allow access to!
    def resolve
      scope.all # All users can see vaccines
    end
  end

  def index?
    true # Everyone can view vaccines
  end

  def show?
    true # Everyone can view vaccine details
  end

  def create?
    user.doctor_or_admin?
  end

  def update?
    user.doctor_or_admin?
  end

  def destroy?
    user.admin?
  end

  def search?
    true # Everyone can search vaccines
  end
end
