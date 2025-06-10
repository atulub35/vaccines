import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '../pages/Dashboard.vue'
import Patients from '../pages/Patients.vue'
import Vaccines from '../pages/Vaccines.vue'
import VaccinationRecords from '../pages/VaccinationRecords.vue'
import ScanVaccine from '../pages/ScanVaccine.vue'

const routes = [
  {
    path: '/',
    name: 'Dashboard',
    component: Dashboard
  },
  {
    path: '/patients',
    name: 'Patients',
    component: Patients
  },
  {
    path: '/vaccines',
    name: 'Vaccines',
    component: Vaccines
  },
  {
    path: '/vaccination-records',
    name: 'VaccinationRecords',
    component: VaccinationRecords
  },
  {
    path: '/scan',
    name: 'ScanVaccine',
    component: ScanVaccine
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router 