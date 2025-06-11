module Api
  module V1
    class PatientsController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :set_patient, only: [ :show, :update, :destroy ]

      def index
        @patients = policy_scope(Patient)

        if params[:query].present?
          @patients = @patients.search(params[:query])
        end

        render json: @patients
      end

      def show
        authorize @patient
        render json: @patient.as_json(methods: [ :age ])
      end

      def create
        @patient = Patient.new(patient_params)
        authorize @patient

        if @patient.save
          render json: @patient, status: :created
        else
          render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @patient

        if @patient.update(patient_params)
          render json: @patient
        else
          render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @patient

        if @patient.destroy
          render json: { message: "Patient deleted successfully" }
        else
          render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def search
        authorize Patient, :search?
        query = params[:query]

        if query.present?
          @patients = policy_scope(Patient).search(query)
          render json: @patients.as_json(methods: [ :age ])
        else
          render json: { error: "Search query is required" }, status: :bad_request
        end
      end

      private

      def set_patient
        @patient = Patient.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Patient not found" }, status: :not_found
      end

      def patient_params
        params.require(:patient).permit(:name, :date_of_birth, :gender, :contact_number, :email, :address, :guardian_name)
      end
    end
  end
end
