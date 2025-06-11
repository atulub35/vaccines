import { createApp } from 'vue'
import { createVuetify } from 'vuetify'
import * as components from 'vuetify/components'
import * as directives from 'vuetify/directives'
import 'vuetify/styles'
import '@mdi/font/css/materialdesignicons.css'
import App from '../app.vue'
import router from '../router'

// Get saved theme settings from localStorage
const savedSettings = localStorage.getItem('userSettings')
const parsedSettings = savedSettings ? JSON.parse(savedSettings) : {}
const isDarkMode = parsedSettings.darkMode || false
const themeColors = [
  { name: 'Blue', value: '#1976D2' },
  { name: 'Green', value: '#388E3C' },
  { name: 'Purple', value: '#7B1FA2' },
  { name: 'Red', value: '#D32F2F' },
  { name: 'Orange', value: '#E64A19' }
]
const selectedColorIndex = parsedSettings.selectedColor || 0
const primaryColor = themeColors[selectedColorIndex].value

const vuetify = createVuetify({
  components,
  directives,
  theme: {
    defaultTheme: isDarkMode ? 'dark' : 'light',
    themes: {
      light: {
        colors: {
          primary: primaryColor,
          secondary: '#424242',
          accent: '#82B1FF',
          error: '#FF5252',
          info: '#2196F3',
          success: '#4CAF50',
          warning: '#FFC107',
        },
      },
      dark: {
        colors: {
          primary: primaryColor,
          secondary: '#616161',
          accent: '#82B1FF',
          error: '#FF5252',
          info: '#2196F3',
          success: '#4CAF50',
          warning: '#FFC107',
        },
      },
    },
  },
})

const app = createApp(App)
app.use(vuetify)
app.use(router)
app.mount('#app') 