<template>
  <v-app>
    <v-main>
      <v-container class="fill-height" fluid>
        <v-row align="center" justify="center">
          <v-col cols="12" sm="8" md="6" lg="4">
            <v-card class="elevation-12">
              <v-toolbar color="primary" dark flat>
                <v-toolbar-title>{{ title }}</v-toolbar-title>
                <v-spacer></v-spacer>
                <v-btn 
                  v-if="currentView === 'login'" 
                  text 
                  @click="currentView = 'register'"
                >
                  Sign Up
                </v-btn>
                <v-btn 
                  v-if="currentView === 'register'" 
                  text 
                  @click="currentView = 'login'"
                >
                  Login
                </v-btn>
              </v-toolbar>
              
              <v-card-text>
                <login-component v-if="currentView === 'login'" />
                <register-component v-else />
              </v-card-text>
              <v-sheet class="mx-auto py-8 px-1" width="400">
                <div v-if="currentView === 'login'" class="px-4 pb-3">
                  <div class="text-body-2 text-medium-emphasis mb-2 text-center">
                    Don't have an account?
                  </div>
                  <v-btn color="secondary" variant="tonal" block @click="currentView = 'register'">
                    Register
                  </v-btn>
                </div>
              </v-sheet>
              
              <v-card-actions class="pa-4">
                <v-spacer></v-spacer>
                <v-btn color="secondary" @click="goToHomePage">
                  Back to Home
                </v-btn>
              </v-card-actions>
            </v-card>
          </v-col>
        </v-row>
      </v-container>
    </v-main>
    
    <v-footer app>
      <span>&copy; {{ new Date().getFullYear() }} Medic App - Vaccine Tracking System</span>
    </v-footer>
  </v-app>
</template>

<script setup>
import { ref, computed } from 'vue';
import Login from './components/Login.vue';
import Register from './components/Register.vue';

// Rename imported components to avoid conflicts with template refs
const LoginComponent = Login;
const RegisterComponent = Register;

// Determine initial view based on URL path
const path = window.location.pathname;
const initialView = path.includes('sign_up') ? 'register' : 'login';
const currentView = ref(initialView);

const title = computed(() => {
  return currentView.value === 'login' ? 'Login' : 'Create Account';
});

function goToHomePage() {
  window.location.href = '/';
}
</script>

<style>
.v-application {
  font-family: 'Roboto', sans-serif;
}

.auth-form {
  width: 100%;
}
</style> 