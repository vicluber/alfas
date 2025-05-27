<template>
	<div class="h-100" v-if="!userStore.isLoggedIn">
		<div class="d-flex justify-content-center align-items-center h-100">
			<div>
				<div class="text-center pb-5">
					<img :src="logo" alt="Logo" :class="['logo mb-3']" />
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
											id="floatingInput" placeholder="name@example.com" />
										<label for="floatingInput">Email address</label>
									</div>

									<div class="form-floating mb-3">
										<InputText v-model="password" type="password" class="form-control bg-white"
											id="floatingPassword" placeholder="Password" />
										<label for="floatingPassword">Password</label>
									</div>
									<button class="w-100 btn btn-lg btn-primary fw-bolder"
										type="submit">Ingresar</button>
									<div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
								</form>
								<div class="mt-3">
									<button class="btn btn-link text-white w-100 fw-bolder decoration-none"
										@click="goBack">Atrás</button>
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
import { useUserStore } from '@/js/stores/user';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import logo from '@/assets/logo.png';
const email = ref('');
const password = ref('');
const error = ref('');

const router = useRouter();
const userStore = useUserStore();

const login = async () => {
	error.value = '';
	try {
		await api.login({ email: email.value, password: password.value });
		const userResponse = await api.getUser();
		userStore.setUser(userResponse.data.data);
		if (userStore.agencyId && userStore.role == 'agency_user') {
			const invoiceStore = useInvoiceStore();
			const agreementStore = useAgreementStore();
			await invoiceStore.loadInvoicesForAgency(userStore.agencyId);
			await agreementStore.loadAgreementsForAgency(userStore.agencyId);
		}
		router.push('/');
	} catch (err) {
		error.value = err.response?.data?.message || 'Login failed';
	}
};
const goBack = () => {
	router.back();
};
const register = () => {
	error.value = '';
	if (password.value !== confirmPassword.value) {
		error.value = 'Passwords do not match';
		return;
	}
};
</script>

<style scoped>
.logo {
	width: 65%;
	transition: width 0.3s ease;
}

.logo-small {
	width: 35%;
}

.form-control {
	color: #212529 !important;
}

.decoration-none {
	text-decoration: none !important;
}
</style>
