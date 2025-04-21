<template>
  <div class="text-center">
    <h1>Access Denied</h1>
    <p>You do not have permission to view this page.</p>
    <router-link to="/">Go to Home</router-link>
  </div>
</template>

<script>
export default {
  name: 'RestrictedAccess',
}
</script>