import { createApp } from 'vue';
import 'bootstrap/dist/css/bootstrap.css';
import 'bootstrap/dist/js/bootstrap.bundle.min.js';
import App from './App.vue';
import router from './router';
import PrimeVue from 'primevue/config';
import Aura from '@primeuix/themes/aura';
import 'primeicons/primeicons.css';
import { createPinia } from 'pinia';
import ToastService from 'primevue/toastservice';
import { useUserStore } from './stores/user';
import api from './services/api';
import '@/css/app.scss';
const app = createApp(App);
app.use(PrimeVue, {
    theme: {
        preset: Aura
    },
    zIndex: {
      overlay: 2000
    }
});
app.use(ToastService);
app.use(createPinia());

const userStore = useUserStore();

api.checkSession()
  .then(response => {
    if (response.data.authenticated !== false) {
      console.log(response.data.data);
      userStore.setUser(response.data.data);
    } else {
      userStore.clearUser();
    }
  })
  .finally(() => {
    app.use(router);
    app.mount('#app');
  });
