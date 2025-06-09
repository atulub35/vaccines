<template>
  <MainLayout :title="currentPageTitle">
    <component :is="currentPage" />
  </MainLayout>
</template>

<script setup>
import { ref, computed } from 'vue';
import MainLayout from './layouts/MainLayout.vue';
import Dashboard from './pages/Dashboard.vue';
import Patients from './pages/Patients.vue';
import Vaccines from './pages/Vaccines.vue';
import VaccinationRecords from './pages/VaccinationRecords.vue';
import ScanVaccine from './pages/ScanVaccine.vue';

// Simple routing system (will be replaced with vue-router in a production app)
const currentRoute = ref(window.location.hash.substring(1) || '/');

// Update route when hash changes
window.addEventListener('hashchange', () => {
  currentRoute.value = window.location.hash.substring(1) || '/';
});

// Map routes to components
const routes = {
  '/': Dashboard,
  '/patients': Patients,
  '/vaccines': Vaccines,
  '/vaccination-records': VaccinationRecords,
  '/scan': ScanVaccine
};

// Determine which component to render based on route
const currentPage = computed(() => {
  return routes[currentRoute.value] || Dashboard;
});

// Determine page title based on route
const currentPageTitle = computed(() => {
  const titles = {
    '/': 'Dashboard',
    '/patients': 'Patients',
    '/vaccines': 'Vaccines',
    '/vaccination-records': 'Vaccination Records',
    '/scan': 'Scan Vaccine'
  };
  return titles[currentRoute.value] || 'Vaccine Tracking System';
});

// Expose navigation function to be used by other components
window.navigateTo = (route) => {
  window.location.hash = route;
};
</script>

<style>
/* Global styles */
.v-application {
  font-family: 'Roboto', sans-serif;
}

a {
  text-decoration: none;
}
</style> 