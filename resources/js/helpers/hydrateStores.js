import { useUserStore } from '@/js/stores/user';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import { useProductStore } from '@/js/stores/product';
import { useCityStore } from '@/js/stores/city';
import { useStateStore } from '@/js/stores/state';
import { useAgencyStore } from '@/js/stores/agency';
import { useBusinessStore } from '@/js/stores/business';

export async function hydrateStores() {
  const userStore = useUserStore();
  const cityStore = useCityStore();
  const stateStore = useStateStore();
  const agencyStore = useAgencyStore();

  if (userStore.role === 'admin') {
    await Promise.all([
      cityStore.loadCities(),
      stateStore.loadStates(),
      agencyStore.loadAgencies(),
    ]);
    return;
  }

  if (userStore.agencyId && userStore.role === 'agency_user') {
    const invoiceStore = useInvoiceStore();
    const agreementStore = useAgreementStore();

    await Promise.all([
      invoiceStore.loadInvoices(),
      agreementStore.loadAgreementsForAgency(userStore.agencyId),
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  } else if (userStore.businessId && userStore.role === 'host_user') {
    const agreementStore = useAgreementStore();

    await Promise.all([
      agreementStore.loadAgreementsForBusiness(userStore.businessId),
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  }
  else if (userStore.businessId && userStore.role === 'business_user') {
    const productStore = useProductStore();

    await Promise.all([
      productStore.loadProductsForBusiness(userStore.businessId),
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  }
  else if (userStore.role === 'tourist') {
    const businessStore = useBusinessStore();

    await Promise.all([
      businessStore.loadBusinessesForCity(),
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  } else if (userStore.role === 'external_user') {
    await Promise.all([
      cityStore.loadCities(),
      stateStore.loadStates(),
    ]);
  }
}
