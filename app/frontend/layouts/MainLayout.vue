<template>
  <v-app>
    <v-navigation-drawer v-model="drawer" app>
      <v-list>
        <v-list-item title="Medic App" prepend-icon="mdi-hospital-building"></v-list-item>
        <v-divider></v-divider>
        
        <v-list-item
          v-for="(item, i) in menuItems"
          :key="i"
          :value="item"
          :title="item.title"
          :prepend-icon="item.icon"
          :active="isActive(item.route)"
          @click="navigate(item.route)"
        ></v-list-item>
      </v-list>
    </v-navigation-drawer>

    <v-app-bar color="primary" app>
      <v-app-bar-nav-icon @click="drawer = !drawer"></v-app-bar-nav-icon>
      <v-app-bar-title>{{ title }}</v-app-bar-title>
    </v-app-bar>

    <v-main>
      <v-container fluid>
        <slot></slot>
      </v-container>
    </v-main>

    <v-footer app>
      <span>&copy; {{ new Date().getFullYear() }} Medic App - Vaccine Tracking System</span>
    </v-footer>
  </v-app>
</template>

<script setup>
import { ref } from 'vue';
import { useRouter, useRoute } from 'vue-router';

const props = defineProps({
  title: {
    type: String,
    default: 'Medic App'
  }
});

const router = useRouter();
const route = useRoute();
const drawer = ref(true);

const menuItems = [
  { title: 'Dashboard', icon: 'mdi-view-dashboard', route: '/' },
  { title: 'Patients', icon: 'mdi-account-group', route: '/patients' },
  { title: 'Vaccines', icon: 'mdi-needle', route: '/vaccines' },
  { title: 'Vaccination Records', icon: 'mdi-clipboard-text', route: '/vaccination-records' },
  { title: 'Scan Vaccine', icon: 'mdi-barcode-scan', route: '/scan' }
];

function navigate(path) {
  router.push(path);
}

function isActive(path) {
  return route.path === path;
}
</script> 