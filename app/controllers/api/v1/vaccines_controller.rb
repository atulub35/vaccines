module Api
  module V1
    class VaccinesController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :set_vaccine, only: [ :show, :update, :destroy ]

      def index
        @vaccines = policy_scope(Vaccine)

        if params[:query].present?
          query = params[:query].downcase
          @vaccines = @vaccines.where("LOWER(name) LIKE ? OR LOWER(manufacturer) LIKE ? OR LOWER(barcode) LIKE ? OR LOWER(batch_number) LIKE ?",
                                 "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%")
        elsif params[:barcode].present?
          # Exact match for barcode scanning
          @vaccines = @vaccines.where(barcode: params[:barcode])
        end

        render json: @vaccines
      end

      def show
        authorize @vaccine
        render json: @vaccine
      end

      def create
        @vaccine = Vaccine.new(vaccine_params)
        authorize @vaccine

        if @vaccine.save
          render json: @vaccine, status: :created
        else
          render json: { errors: @vaccine.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @vaccine

        if @vaccine.update(vaccine_params)
          render json: @vaccine
        else
          render json: { errors: @vaccine.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @vaccine

        if @vaccine.destroy
          render json: { message: "Vaccine deleted successfully" }
        else
          render json: { errors: @vaccine.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def search
        authorize Vaccine, :search?
        query = params[:query]

        if query.present?
          query = query.downcase
          @vaccines = policy_scope(Vaccine).where("LOWER(name) LIKE ? OR LOWER(manufacturer) LIKE ? OR LOWER(barcode) LIKE ? OR LOWER(batch_number) LIKE ?",
                                 "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%")
          render json: @vaccines
        else
          render json: { error: "Search query is required" }, status: :bad_request
        end
      end

      private

      def set_vaccine
        @vaccine = Vaccine.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Vaccine not found" }, status: :not_found
      end

      def vaccine_params
        params.require(:vaccine).permit(:name, :manufacturer, :batch_number, :barcode, :description, :expiration_date)
      end
    end
  end
end
