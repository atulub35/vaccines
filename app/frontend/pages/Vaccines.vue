<template>
  <div>
    <div class="d-flex justify-space-between align-center mb-4">
      <h1 class="text-h4">Vaccines</h1>
      <v-btn color="primary" prepend-icon="mdi-plus" @click="openAddDialog">
        Add Vaccine
      </v-btn>
    </div>

    <v-card>
      <v-card-title>
        <v-text-field
          v-model="search"
          prepend-inner-icon="mdi-magnify"
          label="Search vaccines"
          single-line
          hide-details
          clearable
          @keyup.enter="applySearch"
        ></v-text-field>
      </v-card-title>
      
      <v-data-table
        :headers="headers"
        :items="vaccines"
        :loading="loading"
        :items-per-page="10"
        class="elevation-1"
      >
        <template v-slot:item.expiration_date="{ item }">
          {{ formatDate(item.expiration_date) }}
          <v-chip
            v-if="isExpiring(item.expiration_date)"
            size="small"
            color="warning"
            class="ml-2"
          >
            Expiring soon
          </v-chip>
          <v-chip
            v-if="isExpired(item.expiration_date)"
            size="small"
            color="error"
            class="ml-2"
          >
            Expired
          </v-chip>
        </template>
        
        <template v-slot:item.barcode="{ item }">
          <div class="d-flex align-center">
            {{ item.barcode }}
            <v-btn
              icon="mdi-content-copy"
              size="small"
              variant="text"
              @click="copyBarcode(item.barcode)"
              class="ml-2"
            ></v-btn>
          </div>
        </template>
        
        <template v-slot:item.actions="{ item }">
          <v-btn variant="flat" icon="mdi-eye" size="small" class="mr-2" @click="viewVaccine(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-pencil" size="small" class="mr-2" @click="editVaccine(item)"></v-btn>
          <v-btn variant="flat" icon="mdi-delete" size="small" @click="confirmDelete(item)"></v-btn>
        </template>
      </v-data-table>
    </v-card>

    <!-- Vaccine Detail Dialog -->
    <v-dialog v-model="viewDialog" max-width="700px">
      <v-card v-if="selectedVaccine">
        <v-card-title class="text-h5">
          Vaccine Details
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="viewDialog = false"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-row>
            <v-col cols="12" md="6">
              <v-list>
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-needle"></v-icon>
                  </template>
                  <v-list-item-title>Name</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedVaccine.name }}</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-factory"></v-icon>
                  </template>
                  <v-list-item-title>Manufacturer</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedVaccine.manufacturer }}</v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-package-variant-closed"></v-icon>
                  </template>
                  <v-list-item-title>Batch Number</v-list-item-title>
                  <v-list-item-subtitle>{{ selectedVaccine.batch_number }}</v-list-item-subtitle>
                </v-list-item>
              </v-list>
            </v-col>
            
            <v-col cols="12" md="6">
              <v-list>
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-barcode"></v-icon>
                  </template>
                  <v-list-item-title>Barcode</v-list-item-title>
                  <v-list-item-subtitle class="d-flex align-center">
                    {{ selectedVaccine.barcode }}
                    <v-btn
                      icon="mdi-content-copy"
                      size="x-small"
                      variant="text"
                      @click="copyBarcode(selectedVaccine.barcode)"
                      class="ml-2"
                    ></v-btn>
                  </v-list-item-subtitle>
                </v-list-item>
                
                <v-list-item>
                  <template v-slot:prepend>
                    <v-icon icon="mdi-calendar"></v-icon>
                  </template>
                  <v-list-item-title>Expiration Date</v-list-item-title>
                  <v-list-item-subtitle>
                    {{ formatDate(selectedVaccine.expiration_date) }}
                    <v-chip
                      v-if="isExpiring(selectedVaccine.expiration_date)"
                      size="x-small"
                      color="warning"
                      class="ml-2"
                    >
                      Expiring soon
                    </v-chip>
                    <v-chip
                      v-if="isExpired(selectedVaccine.expiration_date)"
                      size="x-small"
                      color="error"
                      class="ml-2"
                    >
                      Expired
                    </v-chip>
                  </v-list-item-subtitle>
                </v-list-item>
              </v-list>
            </v-col>
            
            <v-col cols="12">
              <h3 class="text-subtitle-1 mb-2">Description</h3>
              <p>{{ selectedVaccine.description }}</p>
            </v-col>
          </v-row>
          
          <v-divider class="my-4"></v-divider>
          
          <div>
            <h3 class="text-h6 mb-2">Administered Records</h3>
            <v-data-table
              :headers="vaccinationHeaders"
              :items="vaccineAdministrations"
              :loading="loadingAdministrations"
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
          <v-btn color="primary" @click="editVaccine(selectedVaccine)">Edit</v-btn>
          <v-btn color="grey" @click="viewDialog = false">Close</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Add/Edit Vaccine Dialog -->
    <v-dialog v-model="editDialog" max-width="600px">
      <v-card>
        <v-card-title class="text-h5">
          {{ formTitle }}
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="closeEditDialog"></v-btn>
        </v-card-title>
        
        <v-card-text>
          <v-form ref="form" v-model="valid" @submit.prevent="saveVaccine">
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
                  v-model="editedItem.manufacturer"
                  label="Manufacturer"
                  placeholder="Manufacturer name"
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
                <v-text-field
                  v-model="editedItem.barcode"
                  label="Barcode*"
                  required
                  :rules="[v => !!v || 'Barcode is required']"
                  placeholder="Unique barcode identifier"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12">
                <v-text-field
                  v-model="editedItem.expiration_date"
                  label="Expiration Date"
                  type="date"
                  placeholder="Expiration date"
                ></v-text-field>
              </v-col>
              
              <v-col cols="12">
                <v-textarea
                  v-model="editedItem.description"
                  label="Description"
                  rows="3"
                  placeholder="Vaccine description"
                ></v-textarea>
              </v-col>
            </v-row>
          </v-form>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="closeEditDialog">Cancel</v-btn>
          <v-btn color="blue-darken-1" variant="text" @click="saveVaccine" :disabled="!valid">Save</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Delete Confirmation Dialog -->
    <v-dialog v-model="deleteDialog" max-width="500px">
      <v-card>
        <v-card-title class="text-h5">Delete Vaccine</v-card-title>
        <v-card-text>
          Are you sure you want to delete this vaccine? This action cannot be undone.
        </v-card-text>
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="blue-darken-1" variant="text" @click="deleteDialog = false">Cancel</v-btn>
          <v-btn color="red-darken-1" variant="text" @click="deleteVaccine">Delete</v-btn>
          <v-spacer></v-spacer>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <!-- Copy Success Snackbar -->
    <v-snackbar v-model="copySnackbar" :timeout="2000" color="success">
      Barcode copied to clipboard!
    </v-snackbar>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue';

const search = ref('');
const vaccines = ref([]);
const loading = ref(true);
const viewDialog = ref(false);
const editDialog = ref(false);
const deleteDialog = ref(false);
const selectedVaccine = ref(null);
const vaccineAdministrations = ref([]);
const loadingAdministrations = ref(false);
const valid = ref(true);
const copySnackbar = ref(false);

const editedIndex = ref(-1);
const editedItem = ref({
  name: '',
  manufacturer: '',
  batch_number: '',
  barcode: '',
  description: '',
  expiration_date: ''
});

const defaultItem = {
  name: '',
  manufacturer: '',
  batch_number: '',
  barcode: '',
  description: '',
  expiration_date: ''
};

const headers = [
  { title: 'Name', key: 'name', align: 'start', sortable: true },
  { title: 'Manufacturer', key: 'manufacturer', align: 'start', sortable: true },
  { title: 'Batch Number', key: 'batch_number', align: 'start', sortable: true },
  { title: 'Barcode', key: 'barcode', align: 'start', sortable: true },
  { title: 'Expiration Date', key: 'expiration_date', align: 'start', sortable: true },
  { title: 'Actions', key: 'actions', sortable: false, align: 'center' }
];

const vaccinationHeaders = [
  { title: 'Patient', key: 'patient.name', align: 'start', sortable: true },
  { title: 'Date', key: 'administered_at', align: 'start', sortable: true },
  { title: 'Administrator', key: 'administrator', align: 'start', sortable: true },
  { title: 'Location', key: 'location', align: 'start', sortable: true },
  { title: 'Batch Number', key: 'batch_number', align: 'start', sortable: true }
];

const formTitle = computed(() => {
  return editedIndex.value === -1 ? 'New Vaccine' : 'Edit Vaccine';
});

// Add debounce timer
const debounceTimer = ref(null);

// Watch search changes with debounce
watch(() => search.value, (newVal) => {
  clearTimeout(debounceTimer.value);
  debounceTimer.value = setTimeout(() => {
    applySearch();
  }, 500); // 500ms debounce delay
});

onMounted(() => {
  fetchVaccines();
});

async function fetchVaccines() {
  loading.value = true;
  try {
    const response = await fetch('/api/v1/vaccines');
    const data = await response.json();
    vaccines.value = data;
  } catch (error) {
    console.error('Error fetching vaccines:', error);
  } finally {
    loading.value = false;
  }
}

async function applySearch() {
  loading.value = true;
  
  try {
    if (search.value.trim() === '') {
      await fetchVaccines();
      return;
    }
    
    const response = await fetch(`/api/v1/vaccines?query=${encodeURIComponent(search.value)}`);
    const data = await response.json();
    vaccines.value = data;
  } catch (error) {
    console.error('Error searching vaccines:', error);
  } finally {
    loading.value = false;
  }
}

async function fetchVaccineAdministrations(vaccineId) {
  loadingAdministrations.value = true;
  try {
    const response = await fetch('/api/v1/vaccination_records');
    const records = await response.json();
    
    // Filter records for the selected vaccine
    vaccineAdministrations.value = records.filter(record => record.vaccine.id === vaccineId);
  } catch (error) {
    console.error('Error fetching vaccine administrations:', error);
    vaccineAdministrations.value = [];
  } finally {
    loadingAdministrations.value = false;
  }
}

function viewVaccine(item) {
  selectedVaccine.value = item;
  fetchVaccineAdministrations(item.id);
  viewDialog.value = true;
}

function openAddDialog() {
  editedIndex.value = -1;
  editedItem.value = Object.assign({}, defaultItem);
  editDialog.value = true;
}

function editVaccine(item) {
  editedIndex.value = vaccines.value.indexOf(item);
  editedItem.value = Object.assign({}, item);
  viewDialog.value = false;
  editDialog.value = true;
}

function closeEditDialog() {
  editDialog.value = false;
}

async function saveVaccine() {
  try {
    if (editedIndex.value > -1) {
      // Update existing vaccine
      const response = await fetch(`/api/v1/vaccines/${editedItem.value.id}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ vaccine: editedItem.value }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to update vaccine');
      }
      
      const updatedVaccine = await response.json();
      Object.assign(vaccines.value[editedIndex.value], updatedVaccine);
    } else {
      // Create new vaccine
      const response = await fetch('/api/v1/vaccines', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ vaccine: editedItem.value }),
      });
      
      if (!response.ok) {
        throw new Error('Failed to create vaccine');
      }
      
      const newVaccine = await response.json();
      vaccines.value.push(newVaccine);
    }
    
    closeEditDialog();
  } catch (error) {
    console.error('Error saving vaccine:', error);
    alert('Error saving vaccine: ' + error.message);
  }
}

function confirmDelete(item) {
  editedIndex.value = vaccines.value.indexOf(item);
  editedItem.value = Object.assign({}, item);
  deleteDialog.value = true;
}

async function deleteVaccine() {
  try {
    const response = await fetch(`/api/v1/vaccines/${editedItem.value.id}`, {
      method: 'DELETE',
    });
    
    if (!response.ok) {
      throw new Error('Failed to delete vaccine');
    }
    
    vaccines.value.splice(editedIndex.value, 1);
    deleteDialog.value = false;
  } catch (error) {
    console.error('Error deleting vaccine:', error);
    alert('Error deleting vaccine: ' + error.message);
  }
}

function formatDate(dateString) {
  if (!dateString) return '';
  const date = new Date(dateString);
  return date.toLocaleDateString();
}

function isExpiring(dateString) {
  if (!dateString) return false;
  const expirationDate = new Date(dateString);
  const currentDate = new Date();
  const oneMonthFromNow = new Date();
  oneMonthFromNow.setMonth(currentDate.getMonth() + 1);
  
  return expirationDate > currentDate && expirationDate <= oneMonthFromNow;
}

function isExpired(dateString) {
  if (!dateString) return false;
  const expirationDate = new Date(dateString);
  const currentDate = new Date();
  
  return expirationDate <= currentDate;
}

function copyBarcode(barcode) {
  navigator.clipboard.writeText(barcode)
    .then(() => {
      copySnackbar.value = true;
    })
    .catch(err => {
      console.error('Could not copy text: ', err);
    });
}
</script> 