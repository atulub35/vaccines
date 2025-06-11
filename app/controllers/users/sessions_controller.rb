class Users::SessionsController < Devise::SessionsController
  layout "auth"

  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  def new
    # Add any specific logic for the login page
    super
  end

  # POST /resource/sign_in
  def create
    # This allows the API to return JSON responses for AJAX requests
    respond_to do |format|
      format.html { super }
      format.json do
        self.resource = warden.authenticate!(auth_options)
        sign_in(resource_name, resource)
        render json: { success: true }
      end
    end
  end

  # DELETE /resource/sign_out
  def destroy
    super
  end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
