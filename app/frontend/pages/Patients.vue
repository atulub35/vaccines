<template>
  <div>
    <div class="d-flex justify-space-between align-center mb-4">
      <h1 class="text-h4">Patients</h1>
      <v-btn color="primary" prepend-icon="mdi-account-plus" @click="openAddDialog">
        Add Patient
      </v-btn>
    </div>

    <v-card>
      <v-card-title>
        <v-text-field
          v-model="search"
          prepend-inner-icon="mdi-magnify"
          label="Search patients"
          single-line
          hide-details
          clearable
          @keyup.enter="searchPatients"
        ></v-text-field>
      </v-card-title>
      
      <v-data-table
        :headers="headers"
        :items="patients"
        :loading="loading"
        :items-per-page="10"
        class="elevation-1"
      >
        <template v-slot:item.date_of_birth="{ item }">
          {{ formatDate(item.date_of_birth) }} ({{ item.age }} years)
        </template>
        
        <template v-slot:item.actions="{ item }">
          <v-btn variant="flat" icon="mdi-eye" size="small" class="mr-2" @click="viewPatient(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-pencil" size="small" class="mr-2" @click="editPatient(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-delete" size="small" @click="confirmDelete(item)"></v-btn>
        </template>
      </v-data-table>
    </v-card>

    <!-- Patient Detail Dialog -->
    <v-dialog v-model="viewDialog" max-width="800px">
      <v-card v-if="selectedPatient">
        <v-card-title class="text-h5">
          Patient Details
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="viewDialog = false"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-row>
            <v-col cols="12" md="6">
              <v-list>
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-account"></v-icon>
                  </template>
                  <v-list-item-title>Name</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedPatient.name }}</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-calendar"></v-icon>
                  </template>
                  <v-list-item-title>Date of Birth</v-list-item-title>
                  <v-list-item-subtitle>{{ formatDate(selectedPatient.date_of_birth) }} ({{ selectedPatient.age }} years)</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-gender-male-female"></v-icon>
                  </template>
                  <v-list-item-title>Gender</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedPatient.gender }}</v-list-item-subtitle>
                </v-list-item>
              </v-list>
            </v-col>
            
            <v-col cols="12" md="6">
              <v-list>
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-phone"></v-icon>
                  </template>
                  <v-list-item-title>Contact Number</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedPatient.contact_number }}</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-email"></v-icon>
                  </template>
                  <v-list-item-title>Email</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedPatient.email }}</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-home"></v-icon>
                  </template>
                  <v-list-item-title>Address</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedPatient.address }}</v-list-item-subtitle>
                </v-list-item>
              </v-list>
            </v-col>
          </v-row>
          
          <v-divider class="my-4"></v-divider>
          
          <div>
            <h3 class="text-h6 mb-2">Vaccination History</h3>
            <v-data-table
              :headers="vaccinationHeaders"
              :items="patientVaccinations"
              :loading="loadingVaccinations"
              :items-per-page="5"
            >
              <template v-slot:item.administered_at="{ item }">
                {{ formatDate(item.administered_at) }}
              </template>
            </v-data-table>
          </div>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="primary" @click="editPatient(selectedPatient)">Edit</v-btn>
          <v-btn color="grey" @click="viewDialog = false">Close</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Add/Edit Patient Dialog -->
    <v-dialog v-model="editDialog" max-width="600px">
      <v-card>
        <v-card-title class="text-h5">
          {{ formTitle }}
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="closeEditDialog"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-form ref="form" v-model="valid" @submit.prevent="savePatient">
            <v-row>
              <v-col cols="12">
                <v-text-field
                  v-model="editedItem.name"
                  label="Name*"
                  required
                  :rules="[v => !!v || 'Name is required']"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.date_of_birth"
                  label="Date of Birth*"
                  type="date"
                  required
                  :rules="[v => !!v || 'Date of birth is required']"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-select
                  v-model="editedItem.gender"
                  label="Gender"
                  :items="['Male', 'Female', 'Other']"
                ></v-select>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.contact_number"
                  label="Contact Number"
                  placeholder="Phone number"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.email"
                  label="Email"
                  type="email"
                  placeholder="email@example.com"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12">
                <v-textarea
                  v-model="editedItem.address"
                  label="Address"
                  rows="2"
                  placeholder="Enter patient's address"
                ></v-textarea>
              </v-col>
              
              <v-col cols="12">
                <v-text-field
                  v-model="editedItem.guardian_name"
                  label="Guardian Name"
                  placeholder="For children under 18"
                ></v-text-field>
              </v-col>
            </v-row>
          </v-form>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="closeEditDialog">Cancel</v-btn>
          <v-btn color="blue-darken-1" variant="text" @click="savePatient" :disabled="!valid">Save</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Delete Confirmation Dialog -->
    <v-dialog v-model="deleteDialog" max-width="500px">
      <v-card>
        <v-card-title class="text-h5">Delete Patient</v-card-title>
        <v-card-text>
          Are you sure you want to delete this patient? This action cannot be undone.
        </v-card-text>
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="deleteDialog = false">Cancel</v-btn>
          <v-btn color="red-darken-1" variant="text" @click="deletePatient">Delete</v-btn>
          <v-spacer></v-spacer>
        </v-card-actions>
      </v-card>
    </v-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue';

const search = ref('');
const patients = ref([]);
const loading = ref(true);
const viewDialog = ref(false);
const editDialog = ref(false);
const deleteDialog = ref(false);
const selectedPatient = ref(null);
const patientVaccinations = ref([]);
const loadingVaccinations = ref(false);
const valid = ref(true);

const editedIndex = ref(-1);
const editedItem = ref({
  name: '',
  date_of_birth: '',
  gender: '',
  contact_number: '',
  email: '',
  address: '',
  guardian_name: ''
});

const defaultItem = {
  name: '',
  date_of_birth: '',
  gender: '',
  contact_number: '',
  email: '',
  address: '',
  guardian_name: ''
};

const headers = [
  { title: 'Name', key: 'name', align: 'start', sortable: true },
  { title: 'Date of Birth', key: 'date_of_birth', align: 'start', sortable: true },
  { title: 'Gender', key: 'gender', align: 'start', sortable: true },
  { title: 'Contact', key: 'contact_number', align: 'start', sortable: true },
  { title: 'Email', key: 'email', align: 'start', sortable: true },
  { title: 'Actions', key: 'actions', sortable: false, align: 'center' }
];

const vaccinationHeaders = [
  { title: 'Vaccine', key: 'vaccine.name', align: 'start', sortable: true },
  { title: 'Date', key: 'administered_at', align: 'start', sortable: true },
  { title: 'Administrator', key: 'administrator', align: 'start', sortable: true },
  { title: 'Location', key: 'location', align: 'start', sortable: true },
  { title: 'Batch Number', key: 'batch_number', align: 'start', sortable: true }
];

const formTitle = computed(() => {
  return editedIndex.value === -1 ? 'New Patient' : 'Edit Patient';
});

// Add debounce timer
const debounceTimer = ref(null);

// Watch search changes with debounce
watch(() => search.value, (newVal) => {
  clearTimeout(debounceTimer.value);
  debounceTimer.value = setTimeout(() => {
    searchPatients();
  }, 500); // 500ms debounce delay
});

onMounted(() => {
  fetchPatients();
});

async function fetchPatients() {
  loading.value = true;
  try {
    const response = await fetch('/api/v1/patients');
    const data = await response.json();
    patients.value = data;
  } catch (error) {
    console.error('Error fetching patients:', error);
  } finally {
    loading.value = false;
  }
}

async function searchPatients() {
  loading.value = true;
  try {
    if (search.value.trim() === '') {
      await fetchPatients();
      return;
    }
    
    const response = await fetch(`/api/v1/patients?query=${encodeURIComponent(search.value)}`);
    const data = await response.json();
    patients.value = data;
  } catch (error) {
    console.error('Error searching patients:', error);
  } finally {
    loading.value = false;
  }
}

async function fetchPatientVaccinations(patientId) {
  loadingVaccinations.value = true;
  try {
    const response = await fetch('/api/v1/vaccination_records');
    const records = await response.json();
    
    // Filter records for the selected patient
    patientVaccinations.value = records.filter(record => record.patient.id === patientId);
  } catch (error) {
    console.error('Error fetching patient vaccinations:', error);
    patientVaccinations.value = [];
  } finally {
    loadingVaccinations.value = false;
  }
}

function viewPatient(item) {
  selectedPatient.value = item;
  fetchPatientVaccinations(item.id);
  viewDialog.value = true;
}

function openAddDialog() {
  editedIndex.value = -1;
  editedItem.value = Object.assign({}, defaultItem);
  editDialog.value = true;
}

function editPatient(item) {
  editedIndex.value = patients.value.indexOf(item);
  editedItem.value = Object.assign({}, item);
  viewDialog.value = false;
  editDialog.value = true;
}

function closeEditDialog() {
  editDialog.value = false;
}

async function savePatient() {
  try {
    if (editedIndex.value > -1) {
      // Update existing patient
      const response = await fetch(`/api/v1/patients/${editedItem.value.id}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ patient: editedItem.value }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to update patient');
      }
      
      const updatedPatient = await response.json();
      Object.assign(patients.value[editedIndex.value], updatedPatient);
    } else {
      // Create new patient
      const response = await fetch('/api/v1/patients', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ patient: editedItem.value }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to create patient');
      }
      
      const newPatient = await response.json();
      patients.value.push(newPatient);
    }
    
    closeEditDialog();
  } catch (error) {
    console.error('Error saving patient:', error);
    alert('Error saving patient: ' + error.message);
  }
}

function confirmDelete(item) {
  editedIndex.value = patients.value.indexOf(item);
  editedItem.value = Object.assign({}, item);
  deleteDialog.value = true;
}

async function deletePatient() {
  try {
    const response = await fetch(`/api/v1/patients/${editedItem.value.id}`, {
      method: 'DELETE',
    });
    
    if (!response.ok) {
      throw new Error('Failed to delete patient');
    }
    
    patients.value.splice(editedIndex.value, 1);
    deleteDialog.value = false;
  } catch (error) {
    console.error('Error deleting patient:', error);
    alert('Error deleting patient: ' + error.message);
  }
}

function formatDate(dateString) {
  if (!dateString) return '';
  const date = new Date(dateString);
  return date.toLocaleDateString();
}
</script> 