<template>
  <div>
    <h1 class="text-h4 mb-4">Dashboard</h1>
    <v-row>
      <!-- Patients card - only visible to medical staff -->
      <v-col v-if="canViewPatients" cols="12" md="4">
        <v-card class="mb-4">
          <v-card-title class="d-flex align-center justify-space-between">
            <div>
              <v-icon left color="primary" class="mr-2">mdi-account-group</v-icon>
              Patients
            </div>
            <div class="text-h4 text-center">{{ patientCount }}</div>
          </v-card-title>
          <v-card-actions>
            <v-btn block color="primary" @click="navigate('/patients')">View Patients</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
      
      <!-- Vaccines card - only visible to medical staff -->
      <v-col v-if="canViewPatients" cols="12" md="4">
        <v-card class="mb-4">
          <v-card-title class="d-flex align-center justify-space-between">
            <div>
              <v-icon left color="primary" class="mr-2">mdi-needle</v-icon>
              Vaccines
            </div>
            <div class="text-h4 text-center">{{ vaccineCount }}</div>
          </v-card-title>
          <v-card-actions>
            <v-btn block color="primary" @click="navigate('/vaccines')">View Vaccines</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
      
      <!-- Vaccination Records card - visible to all users -->
      <v-col :cols="12" :md="calculateColumnWidth">
        <v-card class="mb-4">
          <v-card-title class="d-flex align-center justify-space-between">
            <div>
              <v-icon left color="primary" class="mr-2">mdi-clipboard-text</v-icon>
              Vaccination Records
            </div>
            <div class="text-h4 text-center">{{ vaccinationRecordCount }}</div>
          </v-card-title>
          <v-card-actions>
            <v-btn block color="primary" @click="navigate('/vaccination-records')">View Records</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
    </v-row>
    
    <v-row>
      <v-col cols="12">
        <v-data-table
            :headers="headers"
            :items="recentRecords"
            :items-per-page="5"
            class="elevation-1">
            <template v-slot:item.administered_at="{ item }">
              {{ formatDate(item.administered_at) }}
            </template>
          </v-data-table>
      </v-col>
    </v-row>
    
    <!-- Quick Actions - Only show relevant actions based on role -->
    <v-row v-if="isLoggedIn" class="mt-4">
      <v-col cols="12">
        <v-card>
          <v-card-title>Quick Actions</v-card-title>
          <v-card-text>
            <v-row>
              <!-- Scan Vaccine - Only for medical staff -->
              <v-col v-if="canScanVaccines" cols="12" :md="calculateActionWidth">
                <v-btn block color="info" @click="navigate('/scan')" prepend-icon="mdi-barcode-scan">
                  Scan Vaccine
                </v-btn>
              </v-col>
              
              <!-- Add Patient - Only for medical staff -->
              <v-col v-if="canViewPatients" cols="12" :md="calculateActionWidth">
                <v-btn block color="info" @click="navigate('/patients/new')" prepend-icon="mdi-account-plus">
                  Add Patient
                </v-btn>
              </v-col>
              
              <!-- Add Vaccine - Only for doctors and admins -->
              <v-col v-if="canManageVaccines" cols="12" :md="calculateActionWidth">
                <v-btn block color="info" @click="navigate('/vaccines/new')" prepend-icon="mdi-plus">
                  Add Vaccine
                </v-btn>
              </v-col>
              
              <!-- User Management - Only for admins -->
              <v-col v-if="isAdmin" cols="12" :md="calculateActionWidth">
                <v-btn block color="info" @click="navigate('/users')" prepend-icon="mdi-account-cog">
                  User Management
                </v-btn>
              </v-col>
            </v-row>
          </v-card-text>
        </v-card>
      </v-col>
    </v-row>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue';
import { useRouter } from 'vue-router';
import { useUserPermissions } from '../composables/useUserPermissions';

// Get user permissions
const {
  isLoggedIn,
  isAdmin,
  isMedicalStaff,
  canViewPatients,
  canManageVaccines,
  canScanVaccines
} = useUserPermissions();

// Mock data - will be replaced with actual API calls
const patientCount = ref(0);
const vaccineCount = ref(0);
const vaccinationRecordCount = ref(0);
const recentRecords = ref([]);
const loading = ref(false);

// Dynamic layout calculations
const calculateColumnWidth = computed(() => {
  return canViewPatients.value ? 4 : 12;
});

const calculateActionWidth = computed(() => {
  let visibleActions = 0;
  if (canScanVaccines.value) visibleActions++;
  if (canViewPatients.value) visibleActions++;
  if (canManageVaccines.value) visibleActions++;
  if (isAdmin.value) visibleActions++;
  
  return visibleActions > 0 ? 12 / Math.min(visibleActions, 3) : 12;
});

const headers = [
  { title: 'Patient Name', key: 'patient_name' },
  { title: 'Vaccine', key: 'vaccine_name' },
  { title: 'Date', key: 'administered_at' },
  { title: 'Administrator', key: 'administrator' },
  { title: 'Location', key: 'location' }
];

const router = useRouter();

onMounted(async () => {
  // Fetch data from API when component is mounted
  await fetchDashboardData();
});

async function fetchDashboardData() {
  try {
    loading.value = true;
    
    // Fetch data in parallel for better performance
    const [patientsResponse, vaccinesResponse, recordsResponse] = await Promise.all([
      fetch('/api/v1/patients'),
      fetch('/api/v1/vaccines'),
      fetch('/api/v1/vaccination_records')
    ]);
    
    // Process responses in parallel
    const [patients, vaccines, records] = await Promise.all([
      patientsResponse.json(),
      vaccinesResponse.json(),
      recordsResponse.json()
    ]);
    
    // Update component state
    patientCount.value = patients.length;
    vaccineCount.value = vaccines.length;
    vaccinationRecordCount.value = records.length;
    
    // Format records for the data table (only take the most recent 5)
    recentRecords.value = records.slice(0, 5).map(record => ({
      patient_name: record.patient.name,
      vaccine_name: record.vaccine.name,
      administered_at: record.administered_at,
      administrator: record.administrator,
      location: record.location
    }));
    
    loading.value = false;
  } catch (error) {
    console.error('Error fetching dashboard data:', error);
    loading.value = false;
  }
}

function formatDate(dateString) {
  if (!dateString) return '';
  const date = new Date(dateString);
  return date.toLocaleDateString();
}

function navigate(route) {
  router.push(route);
}
</script> 