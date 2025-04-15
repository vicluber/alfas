import { createApp } from 'vue';
import 'bootstrap/dist/css/bootstrap.css';
import 'bootstrap/dist/js/bootstrap.bundle.min.js';
import App from './App.vue';
import router from './router';
import PrimeVue from 'primevue/config';
import Aura from '@primeuix/themes/aura';
import '@/css/app.scss';
import 'primeicons/primeicons.css';
import { createPinia } from 'pinia';
import ToastService from 'primevue/toastservice'

const app = createApp(App);
app.use(PrimeVue, {
    theme: {
        preset: Aura
    },
    zIndex: {
      overlay: 2000
    }
});
app.use(ToastService)
app.use(createPinia());
app.use(router);
app.mount('#app');
