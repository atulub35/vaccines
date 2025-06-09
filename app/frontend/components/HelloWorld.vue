<template>
  <div class="hello-world">
    <v-card>
      <v-card-title>{{ title }}</v-card-title>
      <v-card-text>
        <p>{{ message }}</p>
        <v-btn color="primary" @click="count++">
          Count: {{ count }}
        </v-btn>
      </v-card-text>
    </v-card>
  </div>
</template>

<script setup>
import { ref } from 'vue'

defineProps({
  title: {
    type: String,
    default: 'Hello World'
  },
  message: {
    type: String,
    default: 'Welcome to your Vue.js application!'
  }
})

const count = ref(0)
</script>

<style scoped>
.hello-world {
  margin: 20px 0;
}
</style> 