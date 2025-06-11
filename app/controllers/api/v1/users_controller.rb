module Api
  module V1
    class UsersController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :authorize_admin
      before_action :set_user, only: [ :show, :update, :destroy ]

      def index
        @users = User.all
        render json: @users.as_json(except: [ :password, :encrypted_password ])
      end

      def show
        render json: @user.as_json(except: [ :password, :encrypted_password ])
      end

      def create
        @user = User.new(user_params)

        if @user.save
          render json: @user.as_json(except: [ :password, :encrypted_password ]), status: :created
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if user_params[:password].blank?
          params_without_password = user_params.except(:password)
          update_successful = @user.update(params_without_password)
        else
          update_successful = @user.update(user_params)
        end

        if update_successful
          render json: @user.as_json(except: [ :password, :encrypted_password ])
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        if @user.destroy
          render json: { message: "User deleted successfully" }
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_user
        @user = User.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "User not found" }, status: :not_found
      end

      def user_params
        params.require(:user).permit(:email, :password, :role, :patient_id)
      end

      def authorize_admin
        unless current_user&.admin?
          render json: { error: "You are not authorized to perform this action" }, status: :forbidden
        end
      end
    end
  end
end
