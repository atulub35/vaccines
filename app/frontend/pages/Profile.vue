<template>
  <div>
    <v-card class="mx-auto my-4" max-width="800">
      <v-card-title class="text-h4 py-4">
        <v-icon size="large" class="mr-2">mdi-account-circle</v-icon>
        My Profile
      </v-card-title>
      
      <v-divider></v-divider>
      
      <v-card-text v-if="currentUser" class="py-4">
        <v-row>
          <v-col cols="12" md="4" class="d-flex justify-center">
            <v-avatar size="150" color="secondary" class="elevation-4">
              <span class="text-h3 text-uppercase">{{ userInitials }}</span>
            </v-avatar>
          </v-col>
          
          <v-col cols="12" md="8">
            <v-list>
              <v-list-item>
                <template v-slot:prepend>
                  <v-icon>mdi-email</v-icon>
                </template>
                <v-list-item-title>Email</v-list-item-title>
                <v-list-item-subtitle>{{ currentUser.email }}</v-list-item-subtitle>
              </v-list-item>
              
              <v-list-item>
                <template v-slot:prepend>
                  <v-icon>mdi-shield-account</v-icon>
                </template>
                <v-list-item-title>Role</v-list-item-title>
                <v-list-item-subtitle class="text-capitalize">{{ currentUser.role }}</v-list-item-subtitle>
              </v-list-item>
              
              <v-list-item v-if="currentUser.permissions">
                <template v-slot:prepend>
                  <v-icon>mdi-key</v-icon>
                </template>
                <v-list-item-title>Permissions</v-list-item-title>
                <v-list-item-subtitle>
                  <v-chip-group>
                    <v-chip v-if="currentUser.permissions.can_edit_patients" color="info" size="small">Edit Patients</v-chip>
                    <v-chip v-if="currentUser.permissions.can_edit_records" color="info" size="small">Edit Records</v-chip>
                    <v-chip v-if="currentUser.permissions.can_add_records" color="info" size="small">Add Records</v-chip>
                    <v-chip v-if="currentUser.permissions.can_add_vaccines" color="info" size="small">Add Vaccines</v-chip>
                    <v-chip v-if="currentUser.permissions.is_admin" color="error" size="small">Admin</v-chip>
                  </v-chip-group>
                </v-list-item-subtitle>
              </v-list-item>
            </v-list>
          </v-col>
        </v-row>
      </v-card-text>
      
      <v-card-text v-else>
        <v-alert type="warning">
          You need to be logged in to view profile information.
        </v-alert>
      </v-card-text>
      
      <v-divider></v-divider>
      
      <v-card-actions class="pa-4">
        <v-btn color="primary" prepend-icon="mdi-account-edit" @click="editProfile">
          Edit Profile
        </v-btn>
        <v-btn color="secondary" prepend-icon="mdi-lock-reset" @click="changePassword">
          Change Password
        </v-btn>
      </v-card-actions>
    </v-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';

const currentUser = ref(null);

onMounted(() => {
  // Get current user data from window object (set by the Rails app)
  if (window.currentUser) {
    currentUser.value = window.currentUser;
  }
});

const userInitials = computed(() => {
  if (!currentUser.value || !currentUser.value.email) return '';
  return currentUser.value.email
    .split('@')[0]
    .split('.')
    .map(part => part[0])
    .join('')
    .toUpperCase();
});

function editProfile() {
  // To be implemented
  alert('Edit profile functionality will be implemented soon');
}

function changePassword() {
  // To be implemented
  alert('Change password functionality will be implemented soon');
}
</script> 