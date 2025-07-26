<template>
    <div class="index-container h-100" v-if="!userStore.isLoggedIn">
        <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
            <div class="w-75">
                <div class="text-center pb-5">
                    <img :src="logo" alt="Logo" :class="['logo']" />
                </div>
                <div class="row mx-4">
                    <div class="col-12 col-sm-6 mb-3">
                        <button class="btn btn-primary w-100 fw-bolder" @click="showLogin">Ingresar</button>
                    </div>
                    <div class="col-12 col-sm-6">
                        <button class="btn btn-primary w-100 fw-bolder" @click="showRegister">Registrarse</button>
                    </div>
                    <div class="col-12 text-center mt-3">
                        <a href="https://alfas.com.ar/terminos-y-condiciones.html" class="text-light">Leer términos y condiciones</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<script setup>
import { useUserStore } from '@/js/stores/user'
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import logo from '@/assets/logo.png';
import { roles } from '@/js/enums/roles.js'

const userStore = useUserStore()
const router = useRouter()
const loading = ref(true)
function showLogin() {
    router.push('/login')
}
function showRegister() {
    router.push('/register')
}
onMounted(() => {
    if (userStore.role === roles.admin.value) {
        router.push('/admin')
    } else if (userStore.role === roles.agency_user.value) {
        router.push('/sales')
    } else if (userStore.role === roles.host_user.value) {
        router.push('/host')
    } else if (userStore.role === roles.business_user.value) {
        router.push('/business')
    } else if (userStore.role === roles.tourist.value) {
        router.push('/tourist')
    } else if (userStore.role === roles.external_user.value) {
        router.push('/external')
    }
})
</script>

