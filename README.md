# Medic App - Vaccine Tracking System

A comprehensive application for tracking and managing vaccine administration with barcode scanning capabilities.

## Features

- **Patient Management**: Store and search patient records
- **Vaccine Inventory**: Track vaccines by barcode, manufacturer, batch, and expiration date
- **Vaccination Records**: Record administered vaccines with details like administrator, location, dosage
- **Barcode Scanning**: Scan vaccine barcodes for quick data entry and error reduction
- **Data Reporting**: Access and export vaccination data for government authorities
  
## Live Demo
[https://outsider-284373f8936c.herokuapp.com](https://vaccines-2a024e175df6.herokuapp.com/)

Admin User
```bash
admin@example.com
```
Password
```bash
password123
```

Doctor User
```bash
doctor@example.com
```
Password
```bash
password123
```

Nurse User
```bash
nurse@example.com
```
Password
```bash
password123
```

## Technology Stack

- **Backend**: Ruby on Rails
- **Frontend**: Vue.js with Vuetify UI components
- **Database**: PostgreSQL
- **Build System**: Vite.js

## Prerequisites

- Ruby 3.x
- Node.js 16+
- Yarn
- PostgreSQL

## Setup

1. Clone the repository
```bash
git clone <repository-url>
cd medic
```

2. Install dependencies
```bash
bundle install
yarn install
```

3. Setup the database
```bash
rails db:create db:migrate db:seed
```

4. Start the development server
```bash
bin/dev
```

5. Open your browser and navigate to `http://localhost:3000`

## Database Structure

### Vaccines
- `name`: Name of the vaccine
- `manufacturer`: Manufacturer name
- `batch_number`: Manufacturing batch number
- `barcode`: Unique barcode identifier for scanning
- `description`: Detailed description of the vaccine
- `expiration_date`: Date when the vaccine expires

### Patients
- `name`: Patient's full name
- `date_of_birth`: Date of birth
- `gender`: Patient's gender
- `contact_number`: Phone number
- `email`: Email address
- `address`: Physical address
- `guardian_name`: Name of parent/guardian (for children)

### Vaccination Records
- `patient_id`: Reference to the patient
- `vaccine_id`: Reference to the administered vaccine
- `administered_at`: Date and time of administration
- `administrator`: Name of the healthcare professional who administered the vaccine
- `location`: Place where the vaccine was administered
- `dosage`: Amount of vaccine administered
- `notes`: Additional notes or observations
- `batch_number`: Batch number used (can differ from the vaccine's default batch)

## API Endpoints

### Vaccines
- `GET /api/v1/vaccines`: List all vaccines
- `GET /api/v1/vaccines/:id`: Get a specific vaccine
- `POST /api/v1/vaccines`: Create a new vaccine
- `PUT /api/v1/vaccines/:id`: Update a vaccine
- `DELETE /api/v1/vaccines/:id`: Delete a vaccine

### Patients
- `GET /api/v1/patients`: List all patients
- `GET /api/v1/patients/:id`: Get a specific patient
- `GET /api/v1/patients/search?query=:query`: Search for patients
- `POST /api/v1/patients`: Create a new patient
- `PUT /api/v1/patients/:id`: Update a patient
- `DELETE /api/v1/patients/:id`: Delete a patient

### Vaccination Records
- `GET /api/v1/vaccination_records`: List all vaccination records
- `GET /api/v1/vaccination_records/:id`: Get a specific vaccination record
- `POST /api/v1/vaccination_records`: Create a new vaccination record
- `PUT /api/v1/vaccination_records/:id`: Update a vaccination record
- `DELETE /api/v1/vaccination_records/:id`: Delete a vaccination record
- `POST /api/v1/vaccination_records/scan`: Create a vaccination record from a scanned barcode

## Future Enhancements

- **Barcode Generation**: Generate and print barcodes for vaccines
- **Mobile App**: Companion mobile app for scanning barcodes with the device camera
- **Multiple Dose Tracking**: Track vaccines that require multiple doses
- **Automated Reminders**: Send reminders for upcoming vaccinations
- **Offline Mode**: Support for offline data collection with sync when online
- **Government API Integration**: Direct reporting to government health databases

## License

[MIT](LICENSE)
