# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Clear existing data
puts "Clearing existing data..."
VaccinationRecord.destroy_all
Vaccine.destroy_all
Patient.destroy_all
User.destroy_all

# Create vaccines
puts "Creating vaccines..."
vaccines = [
  {
    name: "COVID-19 Vaccine",
    manufacturer: "Pfizer",
    batch_number: "PFZ123456",
    barcode: "PFZ123456789",
    description: "Pfizer-BioNTech COVID-19 vaccine",
    expiration_date: 1.year.from_now
  },
  {
    name: "Measles, Mumps, and Rubella (MMR)",
    manufacturer: "Merck",
    batch_number: "MRK789012",
    barcode: "MRK789012345",
    description: "Protects against measles, mumps, and rubella",
    expiration_date: 2.years.from_now
  },
  {
    name: "Hepatitis B",
    manufacturer: "GlaxoSmithKline",
    batch_number: "GSK345678",
    barcode: "GSK345678901",
    description: "Protects against Hepatitis B virus",
    expiration_date: 18.months.from_now
  },
  {
    name: "DTP (Diphtheria, Tetanus, Pertussis)",
    manufacturer: "Sanofi Pasteur",
    batch_number: "SAN901234",
    barcode: "SAN901234567",
    description: "Protects against diphtheria, tetanus, and pertussis",
    expiration_date: 2.years.from_now
  },
  {
    name: "Polio",
    manufacturer: "Sanofi Pasteur",
    batch_number: "SAN567890",
    barcode: "SAN567890123",
    description: "Protects against poliomyelitis",
    expiration_date: 3.years.from_now
  }
]

vaccines.each do |vaccine_data|
  Vaccine.create!(vaccine_data)
end

# Create patients
puts "Creating patients..."
patients = [
  {
    name: "John Doe",
    date_of_birth: 5.years.ago,
    gender: "Male",
    contact_number: "1234567890",
    email: "john.doe@example.com",
    address: "123 Main St, City",
    guardian_name: "Jane Doe"
  },
  {
    name: "Emma Smith",
    date_of_birth: 3.years.ago,
    gender: "Female",
    contact_number: "9876543210",
    email: "emma.smith@example.com",
    address: "456 Park Ave, City",
    guardian_name: "James Smith"
  },
  {
    name: "Michael Johnson",
    date_of_birth: 7.years.ago,
    gender: "Male",
    contact_number: "5554443333",
    email: "michael.johnson@example.com",
    address: "789 Oak St, City",
    guardian_name: "Sarah Johnson"
  }
]

created_patients = []
patients.each do |patient_data|
  created_patients << Patient.create!(patient_data)
end

# Create vaccination records
puts "Creating vaccination records..."
patient_ids = Patient.pluck(:id)
vaccine_ids = Vaccine.pluck(:id)

10.times do |i|
  VaccinationRecord.create!(
    patient_id: patient_ids.sample,
    vaccine_id: vaccine_ids.sample,
    administered_at: rand(1..30).days.ago,
    administrator: [ "Dr. Smith", "Dr. Johnson", "Nurse Williams" ].sample,
    location: [ "Main Clinic", "Children's Hospital", "Community Center" ].sample,
    dosage: [ "0.5 ml", "0.3 ml" ].sample,
    notes: "Routine vaccination",
    batch_number: "BATCH#{rand(1000..9999)}"
  )
end

# Create users with different roles
puts "Creating users..."

# Create admin user
admin = User.create!(
  email: 'admin@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :admin
)
puts "Admin user created: #{admin.email}"

# Create doctor user
doctor = User.create!(
  email: 'doctor@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :doctor
)
puts "Doctor user created: #{doctor.email}"

# Create nurse user
nurse = User.create!(
  email: 'nurse@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  role: :nurse
)
puts "Nurse user created: #{nurse.email}"

# Create patient users linked to existing patients
created_patients.each_with_index do |patient, index|
  patient_user = User.create!(
    email: patient.email,
    password: 'password123',
    password_confirmation: 'password123',
    role: :patient,
    patient_id: patient.id
  )
  puts "Patient user created: #{patient_user.email}"
end

puts "Seed data created successfully!"
