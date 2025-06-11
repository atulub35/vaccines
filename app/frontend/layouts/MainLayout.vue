<template>
  <v-app>
    <v-navigation-drawer v-model="drawer" app>
      <v-list>
        <v-list-item title="Medic App" prepend-icon="mdi-hospital-building"></v-list-item>
        <v-divider></v-divider>
        
        <v-list-item
          v-for="(item, i) in filteredMenuItems"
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
      <v-spacer></v-spacer>
      
      <!-- User Menu -->
      <v-menu v-if="currentUser" location="bottom">
        <template v-slot:activator="{ props }">
          <v-btn
            v-bind="props"
            variant="text"
            class="text-none"
          >
            <v-avatar size="32" color="secondary" class="mr-2">
              <span class="text-h6 text-uppercase">{{ userInitials }}</span>
            </v-avatar>
            <v-icon end>mdi-chevron-down</v-icon>
          </v-btn>
        </template>
        <v-card min-width="200">
          <v-list>
            <v-list-item>
              <template v-slot:prepend>
                <v-avatar color="secondary">
                  <span class="text-h6 text-uppercase">{{ userInitials }}</span>
                </v-avatar>
              </template>
              <v-list-item-title>{{ currentUser.email }}</v-list-item-title>
              <v-list-item-subtitle class="text-capitalize">Role: {{ currentUser.role }}</v-list-item-subtitle>
            </v-list-item>
            <v-divider></v-divider>
            <v-list-item :prepend-icon="'mdi-account'" title="My Profile" @click="navigate('/profile')"></v-list-item>
            <v-list-item :prepend-icon="'mdi-cog'" title="Settings" @click="navigate('/settings')"></v-list-item>
            <v-divider></v-divider>
            <v-list-item :prepend-icon="'mdi-logout'" title="Logout" @click="logout"></v-list-item>
          </v-list>
        </v-card>
      </v-menu>
      
      <!-- Login Button if not logged in -->
      <v-btn v-else color="secondary" @click="navigateToLogin">
        <v-icon left>mdi-login</v-icon>
        Login
      </v-btn>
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
import { ref, computed, onMounted } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { useUserPermissions } from '../composables/useUserPermissions';

const props = defineProps({
  title: {
    type: String,
    default: 'Medic App'
  }
});

const router = useRouter();
const route = useRoute();
const drawer = ref(false);

// Use the user permissions composable
const { 
  currentUser, 
  isLoggedIn, 
  isAdmin, 
  isMedicalStaff, 
  canViewPatients,
  canManageUsers,
  canScanVaccines
} = useUserPermissions();

const userInitials = computed(() => {
  if (!currentUser.value || !currentUser.value.email) return '';
  return currentUser.value.email
    .split('@')[0]
    .split('.')
    .map(part => part[0])
    .join('')
    .toUpperCase();
});

const menuItems = [
  { 
    title: 'Dashboard', 
    icon: 'mdi-view-dashboard', 
    route: '/',
    visible: () => true // Always visible
  },
  { 
    title: 'Patients', 
    icon: 'mdi-account-group', 
    route: '/patients',
    visible: () => canViewPatients.value
  },
  { 
    title: 'Vaccines', 
    icon: 'mdi-needle', 
    route: '/vaccines',
    visible: () => canViewPatients.value
  },
  { 
    title: 'Vaccination Records', 
    icon: 'mdi-clipboard-text', 
    route: '/vaccination-records',
    visible: () => isLoggedIn.value
  },
  { 
    title: 'Scan Vaccine', 
    icon: 'mdi-barcode-scan', 
    route: '/scan',
    visible: () => canScanVaccines.value
  },
  { 
    title: 'User Management', 
    icon: 'mdi-account-cog', 
    route: '/users',
    visible: () => canManageUsers.value
  }
];

// Filter menu items based on visibility function
const filteredMenuItems = computed(() => {
  return menuItems.filter(item => item.visible());
});

function navigate(path) {
  router.push(path);
}

function navigateToLogin() {
  window.location.href = '/users/sign_in';
}

function isActive(path) {
  return route.path === path;
}

function logout() {
  // Send request to logout endpoint
  fetch('/users/sign_out', {
    method: 'DELETE',
    headers: {
      'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
    },
    credentials: 'same-origin'
  })
  .then(() => {
    // Redirect to login page or home page after logout
    window.location.href = '/';
  })
  .catch(error => {
    console.error('Logout failed:', error);
  });
}
</script>

<style scoped>
.v-avatar {
  background-color: var(--v-secondary-base);
}
</style> 