<template>
  <div>
    <v-card class="mb-4" elevation="0">
      <v-card-title class="d-flex align-center">
        <v-icon size="large" class="mr-2">mdi-account-group</v-icon>
        User Management
        <v-spacer></v-spacer>
        <v-btn
          color="primary"
          prepend-icon="mdi-account-plus"
          @click="openAddUserDialog"
        >
          Add User
        </v-btn>
      </v-card-title>
      
      <v-card-text>
        <v-alert v-if="!isAdmin" type="warning" class="mb-4">
          You must be an administrator to manage users.
        </v-alert>
        
        <!-- Debug info -->
        <div class="mb-4 pa-2" style="background-color: #f5f5f5; border-radius: 4px;">
          <div>Admin: {{ isAdmin ? 'Yes' : 'No' }}</div>
          <div>Users: {{ users.length }}</div>
        </div>
        
        <v-data-table
          v-if="isAdmin"
          :headers="headers"
          :items="users"
          :loading="loading"
          item-value="id"
          class="elevation-1"
        >
          <template v-slot:item.role="{ item }">
            <v-chip
              :color="getRoleColor(item.role)"
              size="small"
              class="text-capitalize"
            >
              {{ item.role }}
            </v-chip>
          </template>
          
          <template v-slot:item.actions="{ item }">
            <v-icon
              size="small"
              class="me-2"
              @click="editUser(item)"
            >
              mdi-pencil
            </v-icon>
            <v-icon
              size="small"
              color="error"
              @click="confirmDeleteUser(item)"
            >
              mdi-delete
            </v-icon>
          </template>
          
          <template v-slot:no-data>
            <div class="pa-4 text-center">
              <p>No users found. This could indicate:</p>
              <ul class="text-left">
                <li>No users exist in the database</li>
                <li>API connection issue</li>
                <li>Authentication problem</li>
              </ul>
            </div>
          </template>
        </v-data-table>
      </v-card-text>
    </v-card>
    
    <!-- Add/Edit User Dialog -->
    <v-dialog v-model="dialog" max-width="500">
      <v-card>
        <v-card-title>
          {{ editedIndex === -1 ? 'New User' : 'Edit User' }}
        </v-card-title>
        
        <v-card-text>
          <v-form ref="form">
            <v-text-field
              v-model="editedItem.email"
              label="Email"
              :rules="[rules.required, rules.email]"
              required
            ></v-text-field>
            
            <v-text-field
              v-if="editedIndex === -1"
              v-model="editedItem.password"
              label="Password"
              :type="showPassword ? 'text' : 'password'"
              :append-inner-icon="showPassword ? 'mdi-eye-off' : 'mdi-eye'"
              @click:append-inner="showPassword = !showPassword"
              :rules="[rules.required, rules.min]"
              required
            ></v-text-field>
            
            <v-select
              v-model="editedItem.role"
              :items="roles"
              label="Role"
              required
              :rules="[rules.required]"
            ></v-select>
            
            <v-select
              v-if="editedItem.role === 'patient'"
              v-model="editedItem.patient_id"
              :items="patients"
              item-title="name"
              item-value="id"
              label="Link to Patient"
              :rules="[patientRule]"
            ></v-select>
          </v-form>
        </v-card-text>
        
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="secondary" text @click="closeDialog">Cancel</v-btn>
          <v-btn color="primary" @click="saveUser" :loading="saving">Save</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>
    
    <!-- Delete Confirmation Dialog -->
    <v-dialog v-model="deleteDialog" max-width="400">
      <v-card>
        <v-card-title class="text-h5">Confirm Delete</v-card-title>
        <v-card-text>
          Are you sure you want to delete this user? This action cannot be undone.
        </v-card-text>
        <v-card-actions>
          <v-spacer></v-spacer>
          <v-btn color="secondary" text @click="deleteDialog = false">Cancel</v-btn>
          <v-btn color="error" @click="deleteUser" :loading="deleting">Delete</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';

// Current user
const currentUser = ref(null);
const isAdmin = computed(() => {
  return currentUser.value && currentUser.value.role === 'admin';
});

// Data table
const loading = ref(true);
const users = ref([]);
const headers = [
  { title: 'ID', align: 'start', key: 'id' },
  { title: 'Email', key: 'email' },
  { title: 'Role', key: 'role' },
  { title: 'Created At', key: 'created_at' },
  { title: 'Actions', key: 'actions', sortable: false }
];

// Form
const dialog = ref(false);
const deleteDialog = ref(false);
const form = ref(null);
const showPassword = ref(false);
const saving = ref(false);
const deleting = ref(false);
const editedIndex = ref(-1);
const editedItem = ref({
  id: null,
  email: '',
  password: '',
  role: 'patient',
  patient_id: null
});
const defaultItem = {
  id: null,
  email: '',
  password: '',
  role: 'patient',
  patient_id: null
};
const roles = ['patient', 'nurse', 'doctor', 'admin'];
const patients = ref([]);

const rules = {
  required: value => !!value || 'Required',
  min: v => v.length >= 8 || 'Min 8 characters',
  email: v => /.+@.+\..+/.test(v) || 'E-mail must be valid',
};

const patientRule = (value) => {
  if (editedItem.value.role === 'patient' && !value) {
    return 'A patient account must be linked to a patient record';
  }
  return true;
};

onMounted(async () => {
  // Get current user data from window object (set by the Rails app)
  if (window.currentUser) {
    currentUser.value = window.currentUser;
    console.log('Current user:', currentUser.value);
    console.log('Is admin:', isAdmin.value);
  } else {
    console.warn('No currentUser found in window object');
  }
  
  // Only fetch data if admin
  if (isAdmin.value) {
    await fetchUsers();
    await fetchPatients();
  } else {
    console.warn('User is not an admin, skipping data fetching');
    loading.value = false;
  }
});

async function fetchUsers() {
  try {
    loading.value = true;
    console.log('Fetching users...');
    
    const response = await fetch('/api/v1/users', {
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
      },
      credentials: 'same-origin' // Include cookies for authentication
    });
    
    console.log('Response status:', response.status);
    
    if (response.ok) {
      const data = await response.json();
      console.log('Users data:', data);
      
      if (data.length > 0) {
        console.log('First user structure:', JSON.stringify(data[0], null, 2));
      }
      
      users.value = data;
      
      if (data.length === 0) {
        console.log('No users returned from API');
      }
    } else {
      const errorData = await response.json().catch(() => ({ error: 'Unknown error' }));
      console.error('Failed to fetch users:', response.status, errorData);
      
      // Show an error alert
      alert(`Error fetching users: ${errorData.error || 'Unknown error'}`);
    }
  } catch (error) {
    console.error('Exception fetching users:', error);
    alert('Error fetching users: ' + (error.message || 'Unknown error'));
  } finally {
    loading.value = false;
  }
}

async function fetchPatients() {
  try {
    const response = await fetch('/api/v1/patients', {
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
      },
    });
    
    if (response.ok) {
      patients.value = await response.json();
    } else {
      console.error('Failed to fetch patients');
    }
  } catch (error) {
    console.error('Error fetching patients:', error);
  }
}

function getRoleColor(role) {
  const colors = {
    admin: 'error',
    doctor: 'primary',
    nurse: 'info',
    patient: 'success'
  };
  return colors[role] || 'grey';
}

function openAddUserDialog() {
  editedIndex.value = -1;
  editedItem.value = JSON.parse(JSON.stringify(defaultItem));
  dialog.value = true;
}

function editUser(item) {
  editedIndex.value = users.value.findIndex(user => user.id === item.id);
  editedItem.value = JSON.parse(JSON.stringify(item));
  dialog.value = true;
}

function confirmDeleteUser(item) {
  editedItem.value = JSON.parse(JSON.stringify(item));
  deleteDialog.value = true;
}

function closeDialog() {
  dialog.value = false;
  editedItem.value = JSON.parse(JSON.stringify(defaultItem));
  editedIndex.value = -1;
}

async function saveUser() {
  if (form.value) {
    const { valid } = await form.value.validate();
    
    if (valid) {
      saving.value = true;
      
      try {
        const isNew = editedIndex.value === -1;
        const url = isNew ? '/api/v1/users' : `/api/v1/users/${editedItem.value.id}`;
        const method = isNew ? 'POST' : 'PUT';
        
        const payload = { ...editedItem.value };
        // Only remove password for existing users if it's empty
        if (!isNew && !payload.password) {
          delete payload.password;
        }
        
        // Add user: {} wrapper to match Rails controller expectations
        const requestData = { user: payload };
        
        const response = await fetch(url, {
          method,
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          },
          body: JSON.stringify(requestData)
        });
        
        if (response.ok) {
          await fetchUsers();
          closeDialog();
        } else {
          const data = await response.json();
          console.error('Failed to save user:', data.errors);
          // Handle errors
        }
      } catch (error) {
        console.error('Error saving user:', error);
      } finally {
        saving.value = false;
      }
    }
  }
}

async function deleteUser() {
  deleting.value = true;
  
  try {
    const response = await fetch(`/api/v1/users/${editedItem.value.id}`, {
      method: 'DELETE',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
      }
    });
    
    if (response.ok) {
      await fetchUsers();
      deleteDialog.value = false;
    } else {
      const data = await response.json();
      console.error('Failed to delete user:', data.errors);
      // Handle errors
    }
  } catch (error) {
    console.error('Error deleting user:', error);
  } finally {
    deleting.value = false;
  }
}
</script> 