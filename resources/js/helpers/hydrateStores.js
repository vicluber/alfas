import { useUserStore } from '@/js/stores/user';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import { useCityStore } from '@/js/stores/city';
import { useStateStore } from '@/js/stores/state';

export async function hydrateStores() {
  const userStore = useUserStore();

  if (userStore.agencyId && userStore.role === 'agency_user') {
    const invoiceStore = useInvoiceStore();
    const agreementStore = useAgreementStore();
    const cityStore = useCityStore();
    const stateStore = useStateStore();

    await Promise.all([
      invoiceStore.loadInvoicesForAgency(userStore.agencyId),
      agreementStore.loadAgreementsForAgency(userStore.agencyId),
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  }
}
