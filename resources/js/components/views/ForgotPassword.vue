<template>
	<div class="h-100">
		<div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
			<div>
				<div class="text-center pb-3">
					<img :src="logo" alt="Logo" :class="['logo']" />
				</div>

				<div v-if="successMessage" class="alert alert-success text-center">
					{{ successMessage }}
				</div>

				<div v-if="!successMessage">
					<div class="container">
						<div class="row justify-content-center">
							<div class="col-9">
								<form @submit.prevent="forgotPassword">
									<h1 class="h3 mb-3 fw-normal text-white">Recuperar contraseña</h1>
									<p class="text-white mb-4">Ingresa tu correo electrónico y te enviaremos un enlace
										para restablecer tu contraseña.</p>

									<div class="form-floating mb-3">
										<InputText v-model="email" type="email" class="form-control bg-white"
											id="floatingInput" placeholder="nombre@example.com" required />
										<label for="floatingInput">Correo electrónico</label>
									</div>

									<button class="w-100 btn btn-lg btn-primary fw-bolder" type="submit"
										:disabled="loading">
										<span v-if="loading">Enviando...</span>
										<span v-else>Enviar enlace</span>
									</button>
									<div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
								</form>
								<div class="mt-3">
									<router-link to="/login"
										class="btn btn-link text-white w-100 fw-bolder decoration-none"
										role="button">Volver al inicio de sesión</router-link>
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
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import api from '@/js/services/api';
import logo from '@/assets/logo.png';

const email = ref('');
const error = ref('');
const successMessage = ref('');
const loading = ref(false);

const router = useRouter();

const forgotPassword = async () => {
	error.value = '';
	loading.value = true;

	try {
		const response = await api.forgotPassword({ email: email.value });
		successMessage.value = response.data.message;
	} catch (err) {
		error.value = err.response?.data?.message || 'Error al enviar el enlace de recuperación';
	} finally {
		loading.value = false;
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