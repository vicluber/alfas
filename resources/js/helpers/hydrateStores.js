import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import { useProductStore } from '@/js/stores/product';
import { useCityStore } from '@/js/stores/city';
import { useStateStore } from '@/js/stores/state';
import { useNeighborhoodStore } from '@/js/stores/neighborhood';
import { useDestinationStore } from '@/js/stores/destination';
import { useAgencyStore } from '@/js/stores/agency';
import { useBusinessStore } from '@/js/stores/business';
import { useCategoriesStore } from '@/js/stores/categories';
import { useLoadingStore } from '@/js/stores/useLoadingStore';

// Shared cache for common data that all roles need
let commonDataPromise = null;

export function clearAllCaches() {
  // Clear the shared common data cache
  commonDataPromise = null;
  
  // Clear individual store caches by resetting their loaded state
  const cityStore = useCityStore();
  const stateStore = useStateStore();
  const neighborhoodStore = useNeighborhoodStore();
  const businessStore = useBusinessStore();
  const productStore = useProductStore();
  const categoriesStore = useCategoriesStore();
  
  cityStore.isLoaded = false;
  stateStore.isLoaded = false;
  neighborhoodStore.isLoaded = false;
  businessStore.isLoaded = false;
  productStore.isLoaded = false;
  categoriesStore.isLoaded = false;
}

async function loadCommonData() {
  if (commonDataPromise) {
    return commonDataPromise;
  }

  const cityStore = useCityStore();
  const stateStore = useStateStore();
  const neighborhoodStore = useNeighborhoodStore();
  const categoriesStore = useCategoriesStore();

  commonDataPromise = Promise.all([
    cityStore.loadCities(),
    stateStore.loadStates(),
    neighborhoodStore.loadNeighborhoods(),
    categoriesStore.loadActiveCategories(),
  ]).catch(err => {
    // Reset the promise on error so it can be retried
    commonDataPromise = null;
    throw err;
  });

  return commonDataPromise;
}

export async function hydrateStores() {
  const userStore = useUserStore();
  const peopleStore = usePeopleStore();
  const loadingStore = useLoadingStore();

  try {
    loadingStore.start();

    // Load common data that most roles need
    const commonDataTask = loadCommonData();

    // Load destinations for users with roles that need it
    const destinationStore = useDestinationStore();
    const destinationTask = userStore.user?.alfa_module_id 
      ? destinationStore.loadDestinations(userStore.user.alfa_module_id)
      : destinationStore.loadDestinations(null);

    // Load role-specific data in parallel with common data
    const roleSpecificTasks = [destinationTask];

    if (userStore.role === 'admin') {
      const agencyStore = useAgencyStore();
      roleSpecificTasks.push(agencyStore.loadAgencies());
    } else if (peopleStore.agencyId && userStore.role === 'agency_user') {
      const invoiceStore = useInvoiceStore();
      const agreementStore = useAgreementStore();
      roleSpecificTasks.push(
        invoiceStore.loadInvoices(),
        agreementStore.loadAgreementsForAgency(peopleStore.agencyId)
      );
    } else if (peopleStore.businessId && userStore.role === 'host_user') {
      const agreementStore = useAgreementStore();
      roleSpecificTasks.push(
        agreementStore.loadAgreementsForBusiness(peopleStore.businessId)
      );
    } else if (peopleStore.businessId && userStore.role === 'business_user') {
      const productStore = useProductStore();
      roleSpecificTasks.push(
        productStore.loadProductsForBusiness(peopleStore.businessId)
      );
    } else if (userStore.role === 'client') {
      // Client users need business data if they have an active plan
      // This will be handled by the client dashboard when needed
    }

    // Wait for all tasks to complete
    await Promise.all([commonDataTask, ...roleSpecificTasks]);

  } catch (error) {
    console.error('Error during store hydration:', error);
    throw error;
  } finally {
    loadingStore.stop();
  }
}
