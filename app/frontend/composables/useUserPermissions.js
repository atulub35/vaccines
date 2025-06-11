import { ref, computed, onMounted } from 'vue';

export function useUserPermissions() {
  const currentUser = ref(null);
  
  // Load current user on mount
  onMounted(() => {
    if (window.currentUser) {
      currentUser.value = window.currentUser;
    }
  });
  
  // Get user role
  const userRole = computed(() => currentUser.value?.role || null);
  
  // Check if user is logged in
  const isLoggedIn = computed(() => !!currentUser.value);
  
  // Check if user has a specific role
  const hasRole = (role) => computed(() => userRole.value === role);
  
  // Check if user has any of the specified roles
  const hasAnyRole = (roles) => computed(() => {
    if (!userRole.value) return false;
    return roles.includes(userRole.value);
  });
  
  // Common role checks
  const isAdmin = computed(() => userRole.value === 'admin');
  const isDoctor = computed(() => userRole.value === 'doctor');
  const isNurse = computed(() => userRole.value === 'nurse');
  const isPatient = computed(() => userRole.value === 'patient');
  const isMedicalStaff = computed(() => ['nurse', 'doctor', 'admin'].includes(userRole.value));
  
  // Common permission checks based on role
  const canManageUsers = computed(() => isAdmin.value);
  const canManageVaccines = computed(() => ['doctor', 'admin'].includes(userRole.value));
  const canViewPatients = computed(() => isMedicalStaff.value);
  const canEditPatients = computed(() => ['doctor', 'admin'].includes(userRole.value));
  const canAddVaccinationRecords = computed(() => isMedicalStaff.value);
  const canEditVaccinationRecords = computed(() => ['doctor', 'admin'].includes(userRole.value));
  const canScanVaccines = computed(() => isMedicalStaff.value);
  
  return {
    currentUser,
    userRole,
    isLoggedIn,
    hasRole,
    hasAnyRole,
    isAdmin,
    isDoctor,
    isNurse,
    isPatient,
    isMedicalStaff,
    canManageUsers,
    canManageVaccines,
    canViewPatients,
    canEditPatients,
    canAddVaccinationRecords,
    canEditVaccinationRecords,
    canScanVaccines
  };
} 