<template>
  <div>
    <h1 class="text-h4 mb-4">Scan Vaccine Barcode</h1>
    
    <v-alert
      v-if="alert.show"
      :type="alert.type"
      :title="alert.title"
      closable
      @click:close="alert.show = false"
    >
      {{ alert.message }}
    </v-alert>
    
    <v-card class="mb-6">
      <v-card-title>Patient Information</v-card-title>
      <v-card-text>
        <v-row>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="searchQuery"
              label="Search Patient"
              placeholder="Enter name or phone number"
              prepend-icon="mdi-account-search"
              @keyup.enter="searchPatients"
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="6">
            <v-btn color="primary" @click="searchPatients" class="mt-2">
              <v-icon left>mdi-magnify</v-icon>
              Search
            </v-btn>
          </v-col>
        </v-row>
        
        <v-data-table
          v-if="patients.length > 0"
          :headers="patientHeaders"
          :items="patients"
          :items-per-page="5"
          class="elevation-1"
        >
          <template v-slot:item.actions="{ item }">
            <v-btn
              color="primary"
              size="small"
              @click="selectPatient(item)"
            >
              Select
            </v-btn>
          </template>
        </v-data-table>
        
        <v-card v-if="selectedPatient" class="mt-4 pa-4 bg-grey-lighten-4">
          <h3>Selected Patient:</h3>
          <p>
            <strong>Name:</strong> {{ selectedPatient.name }}<br>
            <strong>DOB:</strong> {{ formatDate(selectedPatient.date_of_birth) }}<br>
            <strong>Contact:</strong> {{ selectedPatient.contact_number }}
          </p>
        </v-card>
      </v-card-text>
    </v-card>
    
    <v-card class="mb-6">
      <v-card-title>Barcode Scanner</v-card-title>
      <v-card-text>
        <v-row>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="barcode"
              label="Vaccine Barcode"
              placeholder="Scan or type barcode"
              prepend-icon="mdi-barcode"
              @keyup.enter="searchVaccine"
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="6">
            <v-btn color="primary" @click="searchVaccine" class="mt-2">
              <v-icon left>mdi-magnify</v-icon>
              Find Vaccine
            </v-btn>
          </v-col>
        </v-row>
        
        <v-card v-if="vaccine" class="mt-4 pa-4 bg-grey-lighten-4">
          <h3>Vaccine Details:</h3>
          <p>
            <strong>Name:</strong> {{ vaccine.name }}<br>
            <strong>Manufacturer:</strong> {{ vaccine.manufacturer }}<br>
            <strong>Batch Number:</strong> {{ vaccine.batch_number }}<br>
            <strong>Expiry Date:</strong> {{ formatDate(vaccine.expiration_date) }}
          </p>
        </v-card>
      </v-card-text>
    </v-card>
    
    <v-card v-if="selectedPatient && vaccine">
      <v-card-title>Vaccination Details</v-card-title>
      <v-card-text>
        <v-row>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="vaccinationDetails.administrator"
              label="Administrator"
              placeholder="Name of person administering the vaccine"
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="vaccinationDetails.location"
              label="Location"
              placeholder="Where the vaccine was administered"
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="vaccinationDetails.dosage"
              label="Dosage"
              placeholder="e.g., 0.5 ml"
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="6">
            <v-text-field
              v-model="vaccinationDetails.batch_number"
              label="Batch Number"
              placeholder="Batch number (optional)"
            ></v-text-field>
          </v-col>
          <v-col cols="12">
            <v-textarea
              v-model="vaccinationDetails.notes"
              label="Notes"
              placeholder="Any additional notes"
              rows="3"
            ></v-textarea>
          </v-col>
        </v-row>
      </v-card-text>
      <v-card-actions>
        <v-spacer></v-spacer>
        <v-btn color="success" @click="recordVaccination">
          <v-icon left>mdi-content-save</v-icon>
          Record Vaccination
        </v-btn>
      </v-card-actions>
    </v-card>
  </div>
</template>

<script setup>
import { ref } from 'vue';

const searchQuery = ref('');
const patients = ref([]);
const selectedPatient = ref(null);
const barcode = ref('');
const vaccine = ref(null);
const vaccinationDetails = ref({
  administrator: '',
  location: '',
  dosage: '',
  batch_number: '',
  notes: ''
});

const alert = ref({
  show: false,
  type: 'info',
  title: '',
  message: ''
});

const patientHeaders = [
  { title: 'Name', key: 'name' },
  { title: 'DOB', key: 'date_of_birth' },
  { title: 'Contact', key: 'contact_number' },
  { title: 'Actions', key: 'actions', sortable: false }
];

async function searchPatients() {
  if (!searchQuery.value) {
    showAlert('error', 'Error', 'Please enter a search term');
    return;
  }
  
  try {
    const response = await fetch(`/api/v1/patients/search?query=${encodeURIComponent(searchQuery.value)}`);
    
    if (!response.ok) {
      throw new Error('Failed to search patients');
    }
    
    const data = await response.json();
    patients.value = data;
    
    if (data.length === 0) {
      showAlert('info', 'No Results', 'No patients found with the given search term');
    }
  } catch (error) {
    showAlert('error', 'Error', error.message || 'Failed to search patients');
    console.error('Error searching patients:', error);
  }
}

function selectPatient(patient) {
  selectedPatient.value = patient;
  showAlert('success', 'Patient Selected', `${patient.name} has been selected`);
}

async function searchVaccine() {
  if (!barcode.value) {
    showAlert('error', 'Error', 'Please enter a barcode');
    return;
  }
  
  try {
    const response = await fetch(`/api/v1/vaccines?barcode=${encodeURIComponent(barcode.value)}`);
    
    if (!response.ok) {
      throw new Error('Failed to find vaccine');
    }
    
    const data = await response.json();
    
    if (data.length > 0) {
      vaccine.value = data[0];
      vaccinationDetails.value.batch_number = vaccine.value.batch_number;
      showAlert('success', 'Vaccine Found', `${vaccine.value.name} found in the system`);
    } else {
      vaccine.value = null;
      showAlert('warning', 'Not Found', 'No vaccine found with the given barcode');
    }
  } catch (error) {
    showAlert('error', 'Error', error.message || 'Failed to search for vaccine');
    console.error('Error searching vaccine:', error);
  }
}

async function recordVaccination() {
  if (!selectedPatient.value) {
    showAlert('error', 'Error', 'Please select a patient first');
    return;
  }
  
  if (!vaccine.value) {
    showAlert('error', 'Error', 'Please scan a valid vaccine barcode first');
    return;
  }
  
  if (!vaccinationDetails.value.administrator) {
    showAlert('error', 'Error', 'Administrator name is required');
    return;
  }
  
  try {
    const response = await fetch('/api/v1/vaccination_records/scan', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        barcode: barcode.value,
        patient_id: selectedPatient.value.id,
        administrator: vaccinationDetails.value.administrator,
        location: vaccinationDetails.value.location,
        dosage: vaccinationDetails.value.dosage,
        batch_number: vaccinationDetails.value.batch_number,
        notes: vaccinationDetails.value.notes
      })
    });
    
    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.error || 'Failed to record vaccination');
    }
    
    const data = await response.json();
    
    // Reset form
    resetForm();
    
    showAlert('success', 'Success', 'Vaccination recorded successfully');
  } catch (error) {
    showAlert('error', 'Error', error.message || 'Failed to record vaccination');
    console.error('Error recording vaccination:', error);
  }
}

function resetForm() {
  searchQuery.value = '';
  patients.value = [];
  selectedPatient.value = null;
  barcode.value = '';
  vaccine.value = null;
  vaccinationDetails.value = {
    administrator: '',
    location: '',
    dosage: '',
    batch_number: '',
    notes: ''
  };
}

function showAlert(type, title, message) {
  alert.value = {
    show: true,
    type,
    title,
    message
  };
  
  // Auto-hide after 5 seconds
  setTimeout(() => {
    alert.value.show = false;
  }, 5000);
}

function formatDate(dateString) {
  if (!dateString) return '';
  const date = new Date(dateString);
  return date.toLocaleDateString();
}
</script> 