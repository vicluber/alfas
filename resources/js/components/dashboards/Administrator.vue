<template>
    <div class="row bg-light py-3">
        <div class="col-12 col-lg-2"><AdminSideBarMenu /></div>
        <div class="col-12 col-lg-10"><router-view name="admin" /></div>
    </div>
</template>
<script setup>
import AdminSideBarMenu from './administrator-components/AdminSideBarMenu.vue';
</script>