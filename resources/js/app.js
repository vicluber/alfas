import { createApp } from 'vue';

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js');
  });
}
import App from './App.vue';
import router from './router';
import PrimeVue from 'primevue/config';
import Aura from '@primeuix/themes/aura';
import 'bootstrap/dist/css/bootstrap.css';
import 'bootstrap/dist/js/bootstrap.bundle.min.js';
import 'primeicons/primeicons.css';
import '@/css/app.scss';

import { createPinia } from 'pinia';
import ToastService from 'primevue/toastservice';
import ConfirmationService from 'primevue/confirmationservice';
import Tooltip from 'primevue/tooltip';

import { useUserStore } from './stores/user';
import { hydrateStores } from '@/js/helpers/hydrateStores';
import api from './services/api';

const app = createApp(App);

app.use(PrimeVue, {
  theme: {
    preset: Aura,
    options: {
      darkModeSelector: 'none'
    }
  },
  zIndex: {
    overlay: 2000
  }
});
app.use(ToastService);
app.use(ConfirmationService);
app.directive('tooltip', Tooltip);
app.use(createPinia());

const userStore = useUserStore();


api.checkSession()
  .then(async response => {
    if (response.data.authenticated !== false) {
      userStore.setUser(response.data.data);
      await hydrateStores();
    } else {
      userStore.clearUser();
    }
  })
  .finally(() => {
    app.use(router);
    app.mount('#app');
  });
