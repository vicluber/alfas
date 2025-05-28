import { createApp } from 'vue';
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

import { useUserStore } from './stores/user';
import { useInvoiceStore } from './stores/invoice';
import { useAgreementStore } from './stores/agreement';
import { useCityStore } from './stores/city';
import { useStateStore } from './stores/state';
import api from './services/api';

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
  .then(async response => {
    if (response.data.authenticated !== false) {
      userStore.setUser(response.data.data);
      if (userStore.agencyId && userStore.role == 'agency_user') {
        const invoiceStore = useInvoiceStore();
        const agreementStore = useAgreementStore();
        const cityStore = useCityStore();
        const stateStore = useStateStore();
        await invoiceStore.loadInvoicesForAgency(userStore.agencyId);
        await agreementStore.loadAgreementsForAgency(userStore.agencyId);
        await cityStore.loadCities();
        await stateStore.loadStates();
      }
    } else {
      userStore.clearUser();
    }
  })
  .finally(() => {
    app.use(router);
    app.mount('#app');
  });
