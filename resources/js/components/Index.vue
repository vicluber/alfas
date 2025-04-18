<template>
<div class="d-flex flex-column justify-content-center align-items-center min-vh-100" v-if="!userStore.isLoggedIn">
		<div>


			<!-- Wrap all modes inside a transition block -->
			<transition name="fade" mode="out-in">
				<div>
					<div class="text-center pb-5">
						<img :src="logo" alt="Logo" :class="['logo mb-3', { 'logo-small': authMode !== 0 }]" />
					</div>
					<div class="row mx-4">
						<div class="col-6">
							<button class="btn btn-primary w-100 fw-bolder" @click="showLogin">Ingresar</button>
						</div>
						<div class="col-6">
							<button class="btn btn-primary w-100 fw-bolder" @click="showRegister">Registrarse</button>
						</div>
						<div class="col-12 text-center mt-3">
							<a href="#" class="text-light" @click.prevent>Leer términos y condiciones</a>
						</div>
					</div>
				</div>
			</transition>
		</div>
	</div>
  </template>
  
  <script setup>
  import { useUserStore } from '@/js/stores/user'
  import { onMounted, ref } from 'vue'
  import { useRouter } from 'vue-router'

  import { roles } from '@/js/enums/roles.js'
  
  const userStore = useUserStore()
  const router = useRouter()
  const loading = ref(true)
  
  onMounted(() => {
    if (userStore.role === roles.admin.value) {
      router.push('/admin')
    } else if (userStore.role === roles.agency.value) {
      router.push('/sales')
    } else if (userStore.role === roles.host_user.value) {
      router.push('/host')
    } else if (userStore.role === roles.business_user.value) {
      router.push('/business')
    } else {
      loading.value = false
    }
  })
  </script>

<style scoped>
.logo {
	width: 65%;
	transition: width 0.3s ease;
}

.logo-small {
	width: 35%;
}

.fade-enter-active,
.fade-leave-active {
	transition: opacity 0.3s ease;
}

.fade-enter-from,
.fade-leave-to {
	opacity: 0;
}
</style>

