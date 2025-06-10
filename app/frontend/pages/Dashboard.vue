<template>
  <div>
    <h1 class="text-h4 mb-4">Dashboard</h1>
    <v-row>
      <v-col cols="12" md="4">
        <v-card class="mb-4">
          <v-card-title>
            <v-icon left color="primary" class="mr-2">mdi-account-group</v-icon>
            Patients
          </v-card-title>
          <v-card-text>
            <div class="text-h4 text-center">{{ patientCount }}</div>
          </v-card-text>
          <v-card-actions>
            <v-btn block color="primary" @click="navigate('/patients')">View Patients</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card class="mb-4">
          <v-card-title>
            <v-icon left color="primary" class="mr-2">mdi-needle</v-icon>
            Vaccines
          </v-card-title>
          <v-card-text>
            <div class="text-h4 text-center">{{ vaccineCount }}</div>
          </v-card-text>
          <v-card-actions>
            <v-btn block color="primary" @click="navigate('/vaccines')">View Vaccines</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card class="mb-4">
          <v-card-title>
            <v-icon left color="primary" class="mr-2">mdi-clipboard-text</v-icon>
            Vaccination Records
          </v-card-title>
          <v-card-text>
            <div class="text-h4 text-center">{{ vaccinationRecordCount }}</div>
          </v-card-text>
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
    
    <v-row class="mt-4">
      <v-col cols="12">
        <v-card>
          <v-card-title>Quick Actions</v-card-title>
          <v-card-text>
            <v-row>
              <v-col cols="12" md="4">
                <v-btn block color="success" @click="navigate('/scan')">
                  <v-icon left>mdi-barcode-scan</v-icon>
                  Scan Vaccine
                </v-btn>
              </v-col>
              <v-col cols="12" md="4">
                <v-btn block color="info" @click="navigate('/patients/new')">
                  <v-icon left>mdi-account-plus</v-icon>
                  Add Patient
                </v-btn>
              </v-col>
              <v-col cols="12" md="4">
                <v-btn block color="warning" @click="navigate('/vaccines/new')">
                  <v-icon left>mdi-plus</v-icon>
                  Add Vaccine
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
import { ref, onMounted } from 'vue';
import { useRouter } from 'vue-router';

// Mock data - will be replaced with actual API calls
const patientCount = ref(0);
const vaccineCount = ref(0);
const vaccinationRecordCount = ref(0);
const recentRecords = ref([]);
const loading = ref(false);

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