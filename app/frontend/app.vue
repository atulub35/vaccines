<template>
  <MainLayout :title="currentPageTitle">
    <router-view />
  </MainLayout>
</template>

<script setup>
import { computed } from 'vue';
import { useRoute } from 'vue-router';
import MainLayout from './layouts/MainLayout.vue';

const route = useRoute();

// Determine page title based on route
const currentPageTitle = computed(() => {
  const titles = {
    '/': 'Dashboard',
    '/patients': 'Patients',
    '/vaccines': 'Vaccines',
    '/vaccination-records': 'Vaccination Records',
    '/scan': 'Scan Vaccine'
  };
  return titles[route.path] || 'Vaccine Tracking System';
});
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