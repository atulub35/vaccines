class HomeController < ApplicationController
  def index
    if user_signed_in?
      @user_data = {
        id: current_user.id,
        email: current_user.email,
        role: current_user.role,
        permissions: {
          can_edit_patients: current_user.doctor_or_admin?,
          can_edit_records: current_user.doctor_or_admin?,
          can_add_records: current_user.medical_staff?,
          can_add_vaccines: current_user.doctor_or_admin?,
          is_admin: current_user.admin?
        }
      }
    end
  end
end
