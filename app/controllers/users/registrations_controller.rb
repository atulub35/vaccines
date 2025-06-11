class Users::RegistrationsController < Devise::RegistrationsController
  layout "auth"
  before_action :configure_sign_up_params, only: [ :create ]
  before_action :configure_account_update_params, only: [ :update ]
  before_action :authorize_admin, only: [ :new, :create ]

  # GET /resource/sign_up
  def new
    super
  end

  # POST /resource
  def create
    # This allows the API to return JSON responses for AJAX requests
    respond_to do |format|
      format.html { super }
      format.json do
        build_resource(sign_up_params)

        if resource.save
          sign_up(resource_name, resource)
          render json: { success: true }
        else
          clean_up_passwords resource
          render json: { errors: resource.errors }, status: :unprocessable_entity
        end
      end
    end
  end

  # GET /resource/edit
  def edit
    super
  end

  # PUT /resource
  def update
    super
  end

  # DELETE /resource
  def destroy
    super
  end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :role, :patient_id ])
  end

  # If you have extra params to permit, append them to the sanitizer.
  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [ :role, :patient_id ])
  end

  def authorize_admin
    # Skip admin check for API requests to allow registration
    return if request.format.json?

    redirect_to root_path, alert: "Only administrators can create new users." unless current_user&.admin?
  end
end
