<template>
  <MainLayout :title="currentPageTitle">
    <router-view />
  </MainLayout>
</template>

<script setup>
import { computed, onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { useTheme } from 'vuetify';
import MainLayout from './layouts/MainLayout.vue';

const route = useRoute();
const theme = useTheme();

// Initialize theme from saved settings
onMounted(() => {
  const savedSettings = localStorage.getItem('userSettings');
  if (savedSettings) {
    const settings = JSON.parse(savedSettings);
    
    // Apply dark mode if enabled
    if (settings.darkMode) {
      theme.global.name.value = 'dark';
    }
    
    // Apply theme color if saved
    if (settings.selectedColor !== undefined) {
      const themeColors = [
        { hex: '#1976D2' }, // Blue
        { hex: '#388E3C' }, // Green
        { hex: '#7B1FA2' }, // Purple
        { hex: '#D32F2F' }, // Red
        { hex: '#E64A19' }  // Orange
      ];
      
      const colorIndex = settings.selectedColor;
      const hexColor = themeColors[colorIndex].hex;
      
      // Update primary color in both themes
      theme.themes.value.light.colors.primary = hexColor;
      theme.themes.value.dark.colors.primary = hexColor;
    }
  }
});

// Determine page title based on route
const currentPageTitle = computed(() => {
  const titles = {
    '/': 'Dashboard',
    '/patients': 'Patients',
    '/vaccines': 'Vaccines',
    '/vaccination-records': 'Vaccination Records',
    '/scan': 'Scan Vaccine',
    '/profile': 'My Profile',
    '/settings': 'Settings',
    '/login': 'Login',
    '/users': 'User Management'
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