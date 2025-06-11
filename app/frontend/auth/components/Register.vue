<template>
    <v-sheet class="mx-auto py-8 px-1" width="400" rounded="lg">
        <v-form ref="form" v-model="valid" class="auth-form" @submit.prevent="register">
            <v-alert
            v-if="errorMessage"
            type="error"
            variant="tonal"
            closable
            class="mb-4"
            >
            {{ errorMessage }}
            </v-alert>
            
            <v-text-field
            v-model="email"
            label="Email"
            type="email"
            prepend-inner-icon="mdi-email"
            variant="outlined"
            :rules="emailRules"
            required
            ></v-text-field>

            <v-text-field
            v-model="password"
            label="Password"
            :type="showPassword ? 'text' : 'password'"
            prepend-inner-icon="mdi-lock"
            :append-inner-icon="showPassword ? 'mdi-eye-off' : 'mdi-eye'"
            variant="outlined"
            :rules="passwordRules"
            required
            @click:append-inner="showPassword = !showPassword"
            hint="Min 6 characters"
            ></v-text-field>

            <v-text-field
            v-model="passwordConfirmation"
            label="Confirm Password"
            :type="showConfirmPassword ? 'text' : 'password'"
            prepend-inner-icon="mdi-lock-check"
            :append-inner-icon="showConfirmPassword ? 'mdi-eye-off' : 'mdi-eye'"
            variant="outlined"
            :rules="confirmRules"
            required
            @click:append-inner="showConfirmPassword = !showConfirmPassword"
            ></v-text-field>

            <v-btn
            type="submit"
            color="primary"
            block
            size="large"
            :loading="loading"
            :disabled="!valid"
            class="mt-2"
            >
            Sign Up
            </v-btn>
        </v-form>
    </v-sheet>
</template>

<script setup>
import { ref, computed } from 'vue';

const form = ref(null);
const valid = ref(false);
const loading = ref(false);
const showPassword = ref(false);
const showConfirmPassword = ref(false);
const errorMessage = ref('');

const email = ref('');
const password = ref('');
const passwordConfirmation = ref('');

// Use the same validation rules as the Login component
const emailRules = [
  v => !!v || 'Required',
  v => /.+@.+\..+/.test(v) || 'E-mail must be valid'
];

const passwordRules = [
  v => !!v || 'Required',
  v => v.length >= 6 || 'Min 6 characters'
];

const confirmRules = [
  v => !!v || 'Required',
  v => v === password.value || 'Passwords must match'
];

async function register() {
  if (!form.value) return;
  
  const { valid } = await form.value.validate();
  
  if (valid) {
    loading.value = true;
    errorMessage.value = '';
    
    try {
      // Get CSRF token
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content;
      
      const response = await fetch('/users', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': csrfToken,
          'Accept': 'application/json'
        },
        body: JSON.stringify({
          user: {
            email: email.value,
            password: password.value,
            password_confirmation: passwordConfirmation.value
          }
        })
      });
      
      if (response.ok) {
        // Redirect to dashboard on success
        window.location.href = '/';
      } else {
        const data = await response.json();
        if (data.errors) {
          // Format errors from Rails
          const errorMessages = Object.entries(data.errors)
            .map(([key, messages]) => `${key.charAt(0).toUpperCase() + key.slice(1)} ${messages.join(', ')}`)
            .join('. ');
          errorMessage.value = errorMessages;
        } else {
          errorMessage.value = 'Registration failed. Please try again.';
        }
      }
    } catch (error) {
      console.error('Registration error:', error);
      errorMessage.value = 'An error occurred during registration. Please try again.';
    } finally {
      loading.value = false;
    }
  }
}
</script>

<style scoped>
.auth-form {
  width: 100%;
}
</style> 