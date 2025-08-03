<template>
	<div class="h-100" v-if="!userStore.isLoggedIn">
		<div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
			<div>
                                <div class="text-center pb-3">
                                        <img :src="logo" alt="Logo" :class="['logo']" />
                                </div>
                                <div v-if="emailVerified" class="alert alert-success text-center">
                                        ¡Correo verificado exitosamente! Ahora puedes iniciar sesión.
                                </div>
                                <div v-if="confirmationSent" class="alert alert-info text-center">
                                        Te enviamos un correo de confirmación. Revisa tu bandeja de entrada.
                                </div>
                                <!-- Login Form -->
				<div>
					<div class="container">
						<div class="row justify-content-center">
							<div class="col-9">
								<form @submit.prevent="login">
									<h1 class="h3 mb-3 fw-normal text-white">Bienvenido de nuevo!</h1>

									<div class="form-floating mb-3">
										<InputText v-model="email" type="email" class="form-control bg-white"
                                                                               id="floatingInput" placeholder="nombre@example.com" />
                                                                               <label for="floatingInput">Correo electrónico</label>
									</div>

									<div class="form-floating mb-3">
										<InputText v-model="password" type="password" class="form-control bg-white"
                                                                               id="floatingPassword" placeholder="Contraseña" />
                                                                               <label for="floatingPassword">Contraseña</label>
									</div>
									<button class="w-100 btn btn-lg btn-primary fw-bolder"
										type="submit">Ingresar</button>
									<div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
								</form>
								<div class="mt-3">
                                                                        <router-link to="/" class="btn btn-link text-white w-100 fw-bolder decoration-none" role="button">Atrás</router-link>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>
</template>


<script setup>
import { ref, computed } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import InputText from 'primevue/inputtext';
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';
import { hydrateStores } from '@/js/helpers/hydrateStores';
import logo from '@/assets/logo.png';
const email = ref('');
const password = ref('');
const error = ref('');

const router = useRouter();
const route = useRoute();
const emailVerified = computed(() => route.query.verified === '1');
const confirmationSent = computed(() => route.query.confirmation === '1');
const userStore = useUserStore();

const login = async () => {
        error.value = '';
        if (!validatePassword(password.value)) {
                error.value = passwordRequirementsMessage;
                return;
        }
        try {
                const res = await api.login({ email: email.value, password: password.value });
                userStore.setUser(res.data.user);
                await hydrateStores();
                router.push('/');
        } catch (err) {
                error.value = err.response?.data?.message || 'Error al iniciar sesión';
        }
};
const register = () => {
	error.value = '';
        if (password.value !== confirmPassword.value) {
                error.value = 'Las contraseñas no coinciden';
                return;
        }
};
</script>

<style scoped>
.form-control {
	color: #212529 !important;
}

.decoration-none {
	text-decoration: none !important;
}
</style>
