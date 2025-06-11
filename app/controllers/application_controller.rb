class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  include Pundit::Authorization

  before_action :authenticate_user!

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # Helper methods available in views for role-based UI elements
  helper_method :user_role, :can_edit_patient?, :can_edit_vaccination_record?, :can_add_vaccine?

  def user_role
    current_user&.role
  end

  def can_edit_patient?(patient)
    return false unless current_user
    patient_policy = PatientPolicy.new(current_user, patient)
    patient_policy.update?
  end

  def can_edit_vaccination_record?(record)
    return false unless current_user
    record_policy = VaccinationRecordPolicy.new(current_user, record)
    record_policy.update?
  end

  def can_add_vaccine?
    return false unless current_user
    vaccine_policy = VaccinePolicy.new(current_user, Vaccine.new)
    vaccine_policy.create?
  end

  private

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end
end
