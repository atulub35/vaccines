<template>
  <div>
    <div class="d-flex justify-space-between align-center mb-4">
      <h1 class="text-h4">Vaccination Records</h1>
      <div>
        <v-btn color="success" class="mr-2" prepend-icon="mdi-barcode-scan" @click="navigateToScan">
          Scan Vaccine
        </v-btn>
        <v-btn color="primary" prepend-icon="mdi-plus" @click="openAddDialog">
          Add Record
        </v-btn>
      </div>
    </div>

    <v-card>
      <v-card-title>
        <v-row>
          <v-col cols="12" md="4">
            <v-text-field
              v-model="filters.patient"
              label="Filter by patient"
              placeholder="Patient name"
              prepend-inner-icon="mdi-account-search"
              clearable
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="4">
            <v-text-field
              v-model="filters.vaccine"
              label="Filter by vaccine"
              placeholder="Vaccine name"
              prepend-inner-icon="mdi-needle"
              clearable
            ></v-text-field>
          </v-col>
          <v-col cols="12" md="4">
            <v-text-field
              v-model="filters.dateRange"
              label="Filter by date range"
              placeholder="MM/DD/YYYY - MM/DD/YYYY"
              prepend-inner-icon="mdi-calendar-range"
              clearable
            ></v-text-field>
          </v-col>
        </v-row>
      </v-card-title>
      
      <v-data-table
        :headers="headers"
        :items="records"
        :loading="loading"
        :items-per-page="10"
        class="elevation-1"
      >
        <template v-slot:item.patient="{ item }">
          {{ item.patient.name }}
        </template>
        
        <template v-slot:item.vaccine="{ item }">
          {{ item.vaccine.name }}
        </template>
        
        <template v-slot:item.administered_at="{ item }">
          {{ formatDate(item.administered_at) }}
        </template>
        
        <template v-slot:item.actions="{ item }">
          <v-btn variant="flat" icon="mdi-eye" size="small" class="mr-2" @click="viewRecord(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-pencil" size="small" class="mr-2" @click="editRecord(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-delete" size="small" @click="confirmDelete(item)"></v-btn>
        </template>
      </v-data-table>
    </v-card>

    <!-- Record Detail Dialog -->
    <v-dialog v-model="viewDialog" max-width="800px">
      <v-card v-if="selectedRecord">
        <v-card-title class="text-h5">
          Vaccination Record Details
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="viewDialog = false"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-row>
            <v-col cols="12" md="6">
              <v-card class="mb-4">
                <v-card-title class="text-subtitle-1">
                  <v-icon left color="primary" class="mr-2">mdi-account</v-icon>
                  Patient Information
                </v-card-title>
                <v-card-text>
                  <p><strong>Name:</strong> {{ selectedRecord.patient.name }}</p>
                  <p><strong>Age:</strong> {{ selectedRecord.patient.age }} years</p>
                  <p><strong>Contact:</strong> {{ selectedRecord.patient.contact_number }}</p>
                </v-card-text>
              </v-card>
            </v-col>
            
            <v-col cols="12" md="6">
              <v-card class="mb-4">
                <v-card-title class="text-subtitle-1">
                  <v-icon left color="primary" class="mr-2">mdi-needle</v-icon>
                  Vaccine Information
                </v-card-title>
                <v-card-text>
                  <p><strong>Name:</strong> {{ selectedRecord.vaccine.name }}</p>
                  <p><strong>Manufacturer:</strong> {{ selectedRecord.vaccine.manufacturer }}</p>
                  <p><strong>Batch Number:</strong> {{ selectedRecord.batch_number || selectedRecord.vaccine.batch_number }}</p>
                </v-card-text>
              </v-card>
            </v-col>
          </v-row>
          
          <v-card class="mb-4">
            <v-card-title class="text-subtitle-1">
              <v-icon left color="primary" class="mr-2">mdi-clipboard-text</v-icon>
              Administration Details
            </v-card-title>
            <v-card-text>
              <v-row>
                <v-col cols="12" md="6">
                  <p><strong>Date:</strong> {{ formatDate(selectedRecord.administered_at) }}</p>
                  <p><strong>Administrator:</strong> {{ selectedRecord.administrator }}</p>
                  <p><strong>Location:</strong> {{ selectedRecord.location }}</p>
                </v-col>
                <v-col cols="12" md="6">
                  <p><strong>Dosage:</strong> {{ selectedRecord.dosage }}</p>
                  <p><strong>Notes:</strong> {{ selectedRecord.notes || 'None' }}</p>
                </v-col>
              </v-row>
            </v-card-text>
          </v-card>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="primary" @click="editRecord(selectedRecord)">Edit</v-btn>
          <v-btn color="grey" @click="viewDialog = false">Close</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Add/Edit Record Dialog -->
    <v-dialog v-model="editDialog" max-width="800px">
      <v-card>
        <v-card-title class="text-h5">
          {{ formTitle }}
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="closeEditDialog"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-form ref="form" v-model="valid" @submit.prevent="saveRecord">
            <v-row>
              <v-col cols="12" md="6">
                <v-select
                  v-model="editedItem.patient_id"
                  :items="patientOptions"
                  item-title="name"
                  item-value="id"
                  label="Patient*"
                  required
                  :rules="[v => !!v || 'Patient is required']"
                  return-object
                ></v-select>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-select
                  v-model="editedItem.vaccine_id"
                  :items="vaccineOptions"
                  item-title="name"
                  item-value="id"
                  label="Vaccine*"
                  required
                  :rules="[v => !!v || 'Vaccine is required']"
                  return-object
                  @update:model-value="updateBatchNumber"
                ></v-select>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.administered_at"
                  label="Administration Date*"
                  type="datetime-local"
                  required
                  :rules="[v => !!v || 'Administration date is required']"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.administrator"
                  label="Administrator"
                  placeholder="Name of healthcare professional"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.location"
                  label="Location"
                  placeholder="Where vaccine was administered"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.dosage"
                  label="Dosage"
                  placeholder="e.g., 0.5 ml"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12" md="6">
                <v-text-field
                  v-model="editedItem.batch_number"
                  label="Batch Number"
                  placeholder="Batch/Lot number"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12">
                <v-textarea
                  v-model="editedItem.notes"
                  label="Notes"
                  rows="3"
                  placeholder="Additional notes or observations"
                ></v-textarea>
              </v-col>
            </v-row>
          </v-form>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="closeEditDialog">Cancel</v-btn>
          <v-btn color="blue-darken-1" variant="text" @click="saveRecord" :disabled="!valid">Save</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Delete Confirmation Dialog -->
    <v-dialog v-model="deleteDialog" max-width="500px">
      <v-card>
        <v-card-title class="text-h5">Delete Vaccination Record</v-card-title>
        <v-card-text>
          Are you sure you want to delete this vaccination record? This action cannot be undone.
        </v-card-text>
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="deleteDialog = false">Cancel</v-btn>
          <v-btn color="red-darken-1" variant="text" @click="deleteRecord">Delete</v-btn>
          <v-spacer></v-spacer>
        </v-card-actions>
      </v-card>
    </v-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue';
import { useRouter } from 'vue-router';

const records = ref([]);
const loading = ref(true);
const viewDialog = ref(false);
const editDialog = ref(false);
const deleteDialog = ref(false);
const selectedRecord = ref(null);
const valid = ref(true);
const patientOptions = ref([]);
const vaccineOptions = ref([]);

const filters = ref({
  patient: '',
  vaccine: '',
  dateRange: ''
});

// Add debounce timer
const debounceTimer = ref(null);

// Watch filter changes with debounce
watch(
  () => ({...filters.value}),
  () => {
    clearTimeout(debounceTimer.value);
    debounceTimer.value = setTimeout(() => {
      applyFilters();
    }, 500); // 500ms debounce delay
  },
  { deep: true }
);

const editedIndex = ref(-1);
const editedItem = ref({
  patient_id: null,
  vaccine_id: null,
  administered_at: formatISODate(new Date()),
  administrator: '',
  location: '',
  dosage: '',
  batch_number: '',
  notes: ''
});

const defaultItem = {
  patient_id: null,
  vaccine_id: null,
  administered_at: formatISODate(new Date()),
  administrator: '',
  location: '',
  dosage: '',
  batch_number: '',
  notes: ''
};

const headers = [
  { title: 'Patient', key: 'patient', align: 'start', sortable: true },
  { title: 'Vaccine', key: 'vaccine', align: 'start', sortable: true },
  { title: 'Date', key: 'administered_at', align: 'start', sortable: true },
  { title: 'Administrator', key: 'administrator', align: 'start', sortable: true },
  { title: 'Location', key: 'location', align: 'start', sortable: true },
  { title: 'Actions', key: 'actions', sortable: false, align: 'center' }
];

const formTitle = computed(() => {
  return editedIndex.value === -1 ? 'New Vaccination Record' : 'Edit Vaccination Record';
});

const router = useRouter();

onMounted(() => {
  fetchRecords();
  fetchPatients();
  fetchVaccines();
});

async function fetchRecords() {
  loading.value = true;
  try {
    // Build the query parameters for server-side filtering
    const queryParams = new URLSearchParams();
    
    if (filters.value.patient) {
      queryParams.append('patient_name', filters.value.patient);
    }
    
    if (filters.value.vaccine) {
      queryParams.append('vaccine_name', filters.value.vaccine);
    }
    
    if (filters.value.dateRange) {
      // Parse date range in format "MM/DD/YYYY - MM/DD/YYYY"
      const dates = filters.value.dateRange.split(' - ');
      if (dates.length === 2) {
        queryParams.append('start_date', dates[0]);
        queryParams.append('end_date', dates[1]);
      }
    }
    
    // Append query parameters to the API URL
    const url = `/api/v1/vaccination_records${queryParams.toString() ? '?' + queryParams.toString() : ''}`;
    
    console.log('Fetching records with URL:', url);
    const response = await fetch(url);
    const data = await response.json();
    records.value = data;
  } catch (error) {
    console.error('Error fetching vaccination records:', error);
  } finally {
    loading.value = false;
  }
}

async function fetchPatients() {
  try {
    const response = await fetch('/api/v1/patients');
    const data = await response.json();
    patientOptions.value = data;
  } catch (error) {
    console.error('Error fetching patients:', error);
  }
}

async function fetchVaccines() {
  try {
    const response = await fetch('/api/v1/vaccines');
    const data = await response.json();
    vaccineOptions.value = data;
  } catch (error) {
    console.error('Error fetching vaccines:', error);
  }
}

function applyFilters() {
  fetchRecords(); // This will now include all the filter parameters
}

function viewRecord(item) {
  selectedRecord.value = item;
  viewDialog.value = true;
}

function openAddDialog() {
  editedIndex.value = -1;
  editedItem.value = Object.assign({}, defaultItem);
  editDialog.value = true;
}

function editRecord(item) {
  editedIndex.value = records.value.indexOf(item);
  
  // Convert the record structure to match the editedItem structure
  const recordForEdit = {
    id: item.id,
    patient_id: item.patient.id,
    vaccine_id: item.vaccine.id,
    administered_at: formatISODate(new Date(item.administered_at)),
    administrator: item.administrator,
    location: item.location,
    dosage: item.dosage,
    batch_number: item.batch_number,
    notes: item.notes
  };
  
  editedItem.value = Object.assign({}, recordForEdit);
  viewDialog.value = false;
  editDialog.value = true;
}

function closeEditDialog() {
  editDialog.value = false;
}

function updateBatchNumber() {
  if (editedItem.value.vaccine_id) {
    const selectedVaccine = vaccineOptions.value.find(v => v.id === editedItem.value.vaccine_id);
    if (selectedVaccine && !editedItem.value.batch_number) {
      editedItem.value.batch_number = selectedVaccine.batch_number;
    }
  }
}

async function saveRecord() {
  try {
    const recordData = {
      patient_id: typeof editedItem.value.patient_id === 'object' ? editedItem.value.patient_id.id : editedItem.value.patient_id,
      vaccine_id: typeof editedItem.value.vaccine_id === 'object' ? editedItem.value.vaccine_id.id : editedItem.value.vaccine_id,
      administered_at: editedItem.value.administered_at,
      administrator: editedItem.value.administrator,
      location: editedItem.value.location,
      dosage: editedItem.value.dosage,
      batch_number: editedItem.value.batch_number,
      notes: editedItem.value.notes
    };

    if (editedIndex.value > -1) {
      // Update existing record
      const response = await fetch(`/api/v1/vaccination_records/${editedItem.value.id}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ vaccination_record: recordData }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to update vaccination record');
      }
      
      // Refetch records to get updated data with associated objects
      await fetchRecords();
    } else {
      // Create new record
      const response = await fetch('/api/v1/vaccination_records', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ vaccination_record: recordData }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to create vaccination record');
      }
      
      // Refetch records to get updated data with associated objects
      await fetchRecords();
    }
    
    closeEditDialog();
  } catch (error) {
    console.error('Error saving vaccination record:', error);
    alert('Error saving vaccination record: ' + error.message);
  }
}

function confirmDelete(item) {
  editedIndex.value = records.value.indexOf(item);
  editedItem.value = Object.assign({}, item);
  deleteDialog.value = true;
}

async function deleteRecord() {
  try {
    const response = await fetch(`/api/v1/vaccination_records/${editedItem.value.id}`, {
      method: 'DELETE',
    });
    
    if (!response.ok) {
      throw new Error('Failed to delete vaccination record');
    }
    
    records.value.splice(editedIndex.value, 1);
    deleteDialog.value = false;
  } catch (error) {
    console.error('Error deleting vaccination record:', error);
    alert('Error deleting vaccination record: ' + error.message);
  }
}

function formatDate(dateString) {
  if (!dateString) return '';
  const date = new Date(dateString);
  return date.toLocaleDateString();
}

function formatISODate(date) {
  if (!date) return '';
  return new Date(date.getTime() - (date.getTimezoneOffset() * 60000))
    .toISOString()
    .slice(0, 16);
}

function navigateToScan() {
  router.push('/scan');
}
</script> 