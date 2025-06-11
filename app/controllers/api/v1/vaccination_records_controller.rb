module Api
  module V1
    class VaccinationRecordsController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :set_vaccination_record, only: [ :show, :update, :destroy ]

      def index
        @vaccination_records = policy_scope(VaccinationRecord).includes(:patient, :vaccine).recent

        # Filter by patient name
        if params[:patient_name].present?
          patient_query = params[:patient_name].downcase
          @vaccination_records = @vaccination_records.joins(:patient)
                                 .where("LOWER(patients.name) LIKE ?", "%#{patient_query}%")
        end

        # Filter by vaccine name
        if params[:vaccine_name].present?
          vaccine_query = params[:vaccine_name].downcase
          @vaccination_records = @vaccination_records.joins(:vaccine)
                                 .where("LOWER(vaccines.name) LIKE ?", "%#{vaccine_query}%")
        end

        # Filter by date range
        if params[:start_date].present? && params[:end_date].present?
          start_date = Date.parse(params[:start_date]).beginning_of_day
          end_date = Date.parse(params[:end_date]).end_of_day
          @vaccination_records = @vaccination_records.where(administered_at: start_date..end_date)
        end

        render json: @vaccination_records.as_json(include: { patient: { methods: [ :age ] }, vaccine: {} })
      end

      def show
        authorize @vaccination_record
        render json: @vaccination_record.as_json(include: { patient: { methods: [ :age ] }, vaccine: {} })
      end

      def create
        @vaccination_record = VaccinationRecord.new(vaccination_record_params)
        authorize @vaccination_record

        if @vaccination_record.save
          render json: @vaccination_record.as_json(include: { patient: { methods: [ :age ] }, vaccine: {} }), status: :created
        else
          render json: { errors: @vaccination_record.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @vaccination_record

        if @vaccination_record.update(vaccination_record_params)
          render json: @vaccination_record.as_json(include: { patient: { methods: [ :age ] }, vaccine: {} })
        else
          render json: { errors: @vaccination_record.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @vaccination_record

        if @vaccination_record.destroy
          render json: { message: "Vaccination record deleted successfully" }
        else
          render json: { errors: @vaccination_record.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # Endpoint for scanning vaccine barcode and recording vaccination
      def scan
        authorize VaccinationRecord, :scan?

        barcode = params[:barcode]
        patient_id = params[:patient_id]

        if barcode.blank?
          return render json: { error: "Barcode is required" }, status: :bad_request
        end

        if patient_id.blank?
          return render json: { error: "Patient ID is required" }, status: :bad_request
        end

        # Find the vaccine by barcode
        vaccine = Vaccine.find_by_barcode(barcode)

        if vaccine.nil?
          return render json: { error: "Vaccine not found with the provided barcode" }, status: :not_found
        end

        # Create the vaccination record
        @vaccination_record = VaccinationRecord.create_from_barcode(
          barcode,
          patient_id,
          {
            administrator: params[:administrator],
            location: params[:location],
            dosage: params[:dosage],
            notes: params[:notes],
            batch_number: params[:batch_number]
          }
        )

        if @vaccination_record&.persisted?
          render json: @vaccination_record.as_json(include: { patient: { methods: [ :age ] }, vaccine: {} }), status: :created
        else
          render json: { errors: @vaccination_record&.errors&.full_messages || [ "Failed to create vaccination record" ] }, status: :unprocessable_entity
        end
      end

      private

      def set_vaccination_record
        @vaccination_record = VaccinationRecord.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Vaccination record not found" }, status: :not_found
      end

      def vaccination_record_params
        params.require(:vaccination_record).permit(
          :patient_id, :vaccine_id, :administered_at, :administrator,
          :location, :dosage, :notes, :batch_number
        )
      end
    end
  end
end
