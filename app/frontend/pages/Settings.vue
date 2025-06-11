<template>
  <div>
    <v-card class="mx-auto my-4" max-width="800">
      <v-card-title class="text-h4 py-4">
        <v-icon size="large" class="mr-2">mdi-cog</v-icon>
        Settings
      </v-card-title>
      
      <v-divider></v-divider>
      
      <v-card-text v-if="currentUser" class="py-4">
        <v-tabs v-model="tab" color="primary">
          <v-tab value="appearance">Appearance</v-tab>
          <v-tab value="notifications">Notifications</v-tab>
          <v-tab value="privacy">Privacy</v-tab>
        </v-tabs>
        
        <v-window v-model="tab" class="mt-5">
          <!-- Appearance Tab -->
          <v-window-item value="appearance">
            <v-card flat>
              <v-card-text>
                <v-switch
                  v-model="darkMode"
                  color="primary"
                  label="Dark Mode"
                  hide-details
                  @change="toggleDarkMode"
                ></v-switch>
                
                <v-divider class="my-4"></v-divider>
                
                <p class="text-subtitle-1 mb-2">Theme Color</p>
                <v-chip-group
                  v-model="selectedColor"
                  @update:model-value="changeThemeColor"
                >
                  <v-chip
                    v-for="color in themeColors"
                    :key="color.name"
                    :color="color.value"
                    filter
                    label
                  >
                    {{ color.name }}
                  </v-chip>
                </v-chip-group>
              </v-card-text>
            </v-card>
          </v-window-item>
          
          <!-- Notifications Tab -->
          <v-window-item value="notifications">
            <v-card flat>
              <v-card-text>
                <v-list>
                  <v-list-item>
                    <template v-slot:prepend>
                      <v-checkbox v-model="notifications.email" color="primary"></v-checkbox>
                    </template>
                    <v-list-item-title>Email Notifications</v-list-item-title>
                    <v-list-item-subtitle>Receive notifications via email</v-list-item-subtitle>
                  </v-list-item>
                  
                  <v-list-item>
                    <template v-slot:prepend>
                      <v-checkbox v-model="notifications.app" color="primary"></v-checkbox>
                    </template>
                    <v-list-item-title>In-App Notifications</v-list-item-title>
                    <v-list-item-subtitle>Receive notifications in the app</v-list-item-subtitle>
                  </v-list-item>
                  
                  <v-list-item>
                    <template v-slot:prepend>
                      <v-checkbox v-model="notifications.records" color="primary"></v-checkbox>
                    </template>
                    <v-list-item-title>Vaccination Records</v-list-item-title>
                    <v-list-item-subtitle>Get notified about new vaccination records</v-list-item-subtitle>
                  </v-list-item>
                </v-list>
              </v-card-text>
            </v-card>
          </v-window-item>
          
          <!-- Privacy Tab -->
          <v-window-item value="privacy">
            <v-card flat>
              <v-card-text>
                <v-list>
                  <v-list-item>
                    <template v-slot:prepend>
                      <v-checkbox v-model="privacy.showEmail" color="primary"></v-checkbox>
                    </template>
                    <v-list-item-title>Show Email</v-list-item-title>
                    <v-list-item-subtitle>Make your email visible to others</v-list-item-subtitle>
                  </v-list-item>
                  
                  <v-list-item>
                    <template v-slot:prepend>
                      <v-checkbox v-model="privacy.showRole" color="primary"></v-checkbox>
                    </template>
                    <v-list-item-title>Show Role</v-list-item-title>
                    <v-list-item-subtitle>Make your role visible to others</v-list-item-subtitle>
                  </v-list-item>
                </v-list>
              </v-card-text>
            </v-card>
          </v-window-item>
        </v-window>
      </v-card-text>
      
      <v-card-text v-else>
        <v-alert type="warning">
          You need to be logged in to access settings.
        </v-alert>
      </v-card-text>
      
      <v-divider></v-divider>
      
      <v-card-actions class="pa-4">
        <v-spacer></v-spacer>
        <v-btn color="secondary" @click="resetSettings">
          Reset
        </v-btn>
        <v-btn color="primary" @click="saveSettings">
          Save Changes
        </v-btn>
      </v-card-actions>
    </v-card>
  </div>
</template>

<script setup>
import { ref, onMounted, inject } from 'vue';
import { useTheme } from 'vuetify';

const theme = useTheme();
const currentUser = ref(null);
const tab = ref('appearance');
const darkMode = ref(false);
const selectedColor = ref(0);
const themeColors = [
  { name: 'Blue', value: 'blue', hex: '#1976D2' },
  { name: 'Green', value: 'green', hex: '#388E3C' },
  { name: 'Purple', value: 'purple', hex: '#7B1FA2' },
  { name: 'Red', value: 'red', hex: '#D32F2F' },
  { name: 'Orange', value: 'orange', hex: '#E64A19' }
];

const notifications = ref({
  email: true,
  app: true,
  records: true
});

const privacy = ref({
  showEmail: false,
  showRole: true
});

onMounted(() => {
  // Get current user data from window object (set by the Rails app)
  if (window.currentUser) {
    currentUser.value = window.currentUser;
  }
  
  // Load settings from localStorage
  const savedSettings = localStorage.getItem('userSettings');
  if (savedSettings) {
    const settings = JSON.parse(savedSettings);
    darkMode.value = settings.darkMode || false;
    selectedColor.value = settings.selectedColor || 0;
    
    if (settings.notifications) {
      notifications.value = {
        ...notifications.value,
        ...settings.notifications
      };
    }
    
    if (settings.privacy) {
      privacy.value = {
        ...privacy.value,
        ...settings.privacy
      };
    }
  }
});

function toggleDarkMode() {
  // Apply dark mode theme
  theme.global.name.value = darkMode.value ? 'dark' : 'light';
}

function changeThemeColor() {
  // Update theme colors
  const hexColor = themeColors[selectedColor.value].hex;
  
  // Update primary color in both light and dark themes
  theme.themes.value.light.colors.primary = hexColor;
  theme.themes.value.dark.colors.primary = hexColor;
}

function saveSettings() {
  // Save settings to localStorage
  const settings = {
    darkMode: darkMode.value,
    selectedColor: selectedColor.value,
    notifications: notifications.value,
    privacy: privacy.value
  };
  
  localStorage.setItem('userSettings', JSON.stringify(settings));
  
  // Apply the theme changes
  toggleDarkMode();
  changeThemeColor();
  
  alert('Settings saved successfully!');
}

function resetSettings() {
  darkMode.value = false;
  selectedColor.value = 0;
  notifications.value = {
    email: true,
    app: true,
    records: true
  };
  privacy.value = {
    showEmail: false,
    showRole: true
  };
  
  // Apply the reset theme changes
  theme.global.name.value = 'light';
  const hexColor = themeColors[0].hex;
  theme.themes.value.light.colors.primary = hexColor;
  theme.themes.value.dark.colors.primary = hexColor;
}
</script> 