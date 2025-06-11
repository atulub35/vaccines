<template>
  <div class="d-flex justify-center align-center">
    <v-sheet class="mx-auto py-8 px-1" width="400">
      <v-form @submit.prevent="login" ref="form" v-model="valid">
        <v-alert
          v-if="error"
          type="error"
          variant="tonal"
          closable
          class="mb-4"
        >
          {{ error }}
        </v-alert>
        
        <v-text-field
          v-model="email"
          label="Email"
          type="email"
          prepend-inner-icon="mdi-email"
          variant="outlined"
          :rules="[rules.required, rules.email]"
          required
        ></v-text-field>
        
        <v-text-field
          v-model="password"
          label="Password"
          :type="showPassword ? 'text' : 'password'"
          prepend-inner-icon="mdi-lock"
          :append-inner-icon="showPassword ? 'mdi-eye-off' : 'mdi-eye'"
          variant="outlined"
          :rules="[rules.required, rules.min]"
          required
          @click:append-inner="showPassword = !showPassword"
        ></v-text-field>
        
        <div class="d-flex align-center justify-space-between mb-4">
          <v-checkbox
            v-model="rememberMe"
            label="Remember me"
            color="primary"
            hide-details
          ></v-checkbox>
          
          <v-btn variant="text" color="primary" class="text-none" href="/users/password/new">
            Forgot Password?
          </v-btn>
        </div>
        
        <v-btn
          type="submit"
          color="primary"
          block
          size="large"
          :loading="loading"
          :disabled="!valid"
          class="mt-2"
        >
          Sign In
        </v-btn>
      </v-form>
    </v-sheet>
  </div>
</template>

<script setup>
import { ref } from 'vue';

// Optional emit for parent component communication (for AuthApp)
const emit = defineEmits(['register']);

const form = ref(null);
const valid = ref(false);
const email = ref('');
const password = ref('');
const rememberMe = ref(false);
const showPassword = ref(false);
const loading = ref(false);
const error = ref(null);

const rules = {
  required: value => !!value || 'Required',
  min: v => v.length >= 6 || 'Min 6 characters',
  email: v => /.+@.+\..+/.test(v) || 'E-mail must be valid',
};

async function login() {
  if (!form.value) return;
  
  const { valid: isValid } = await form.value.validate();
  
  if (isValid) {
    loading.value = true;
    error.value = null;
    
    try {
      // Send authentication request to server
      const response = await fetch('/users/sign_in', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          'Accept': 'application/json'
        },
        body: JSON.stringify({
          user: {
            email: email.value,
            password: password.value,
            remember_me: rememberMe.value
          }
        })
      });
      
      if (response.ok) {
        // Redirect to dashboard on success
        window.location.href = '/';
      } else {
        const data = await response.json();
        error.value = data.error || 'Invalid email or password';
      }
    } catch (err) {
      console.error('Login error:', err);
      error.value = 'An error occurred during login';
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