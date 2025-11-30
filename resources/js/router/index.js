import { createRouter, createWebHistory } from 'vue-router'
import Index from '@/js/components/Index.vue'
import Login from '@/js/components/views/Login.vue'
import Register from '@/js/components/views/Register.vue'
import ForgotPassword from '@/js/components/views/ForgotPassword.vue'
import ResetPassword from '@/js/components/views/ResetPassword.vue'
import EmailConfirmation from '@/js/components/views/EmailConfirmation.vue'
import VerifyEmail from '@/js/components/views/VerifyEmail.vue'
import AdministratorDashboard from '@/js/components/dashboards/Administrator.vue'
import AgencyDashboard from '@/js/components/dashboards/Agency.vue'
import HostDashboard from '@/js/components/dashboards/Host.vue'
import CheckAgreementStatus from '@/js/components/dashboards/host-components/CheckAgreementStatus.vue'
import CreatePlanInvitation from '@/js/components/dashboards/host-components/CreatePlanInvitation.vue'
import BusinessDashboard from '@/js/components/dashboards/Business.vue'
import TouristDashboard from '@/js/components/dashboards/Tourist.vue'
import ClientDashboard from '@/js/components/dashboards/Client.vue'
import ExternalDashboard from '@/js/components/dashboards/External.vue'
import PeopleTable from '@/js/components/dashboards/administrator-components/PeopleTable.vue'
import BusinessTable from '@/js/components/dashboards/administrator-components/BusinessTable.vue'
import AgencyTable from '@/js/components/dashboards/administrator-components/AgencyTable.vue'
import AgenciesTable from '@/js/components/dashboards/administrator-components/AgenciesTable.vue'
import ProductsTable from '@/js/components/dashboards/administrator-components/ProductsTable.vue'
import UsersTable from '@/js/components/dashboards/administrator-components/UsersTable.vue'
import InviteUsers from '@/js/components/dashboards/administrator-components/InviteUsers.vue'
import AlfaModulesTable from '@/js/components/dashboards/administrator-components/AlfaModulesTable.vue'
import RevenueDistributionRulesTable from '@/js/components/dashboards/administrator-components/RevenueDistributionRulesTable.vue'
import RevenueDistributionsTable from '@/js/components/dashboards/administrator-components/RevenueDistributionsTable.vue'
import CategoriesTable from '@/js/components/dashboards/administrator-components/CategoriesTable.vue'
import FormFieldsExample from '@/js/components/dashboards/administrator-components/FormFieldsExample.vue'
import PrimeVueExample from '@/js/components/dashboards/administrator-components/PrimeVueExample.vue'
// COMMENTED OUT: Feature may not be needed anymore
// import ModuleAssignments from '@/js/components/dashboards/administrator-components/ModuleAssignments.vue'
import CreateSale from '@/js/components/dashboards/agency-components/CreateSale.vue'
import CreateAccommodationAgreement from '@/js/components/dashboards/agency-components/CreateAccommodationAgreement.vue'
import CreateNonProfitableAgreement from '@/js/components/dashboards/agency-components/CreateNonProfitableAgreement.vue'
import SetPassword from '@/js/components/views/SetPassword.vue'
import AcceptPlanInvitation from '@/js/components/views/AcceptPlanInvitation.vue'
import AcceptAgreementInvitation from '@/js/components/views/AcceptAgreementInvitation.vue'
import RegisterAgencyInvitation from '@/js/components/views/RegisterAgencyInvitation.vue'
import RegisterBusinessInvitation from '@/js/components/views/RegisterBusinessInvitation.vue'
import RegisterInvited from '@/js/components/views/RegisterInvited.vue'
import RestrictedAccess from '@/js/components/views/RestrictedAccess.vue'
import NotFound from '@/js/components/views/NotFound.vue'
import SaleDetails from '@/js/components/dashboards/agency-components/SaleDetails.vue'
import AgreementDetails from '@/js/components/dashboards/agency-components/AgreementDetails.vue'
import CreateProduct from '@/js/components/dashboards/business-components/CreateProduct.vue'
import EditProduct from '@/js/components/dashboards/business-components/EditProduct.vue'
import UserSettings from '@/js/components/views/UserSettings.vue'
import ProductsList from '@/js/components/common/ProductsList.vue'
import MarketProducts from '@/js/components/common/MarketProducts.vue'
import PlanPurchaseSuccess from '@/js/components/views/PlanPurchaseSuccess.vue'
import { useUserStore } from '@/js/stores/user'

const routes = [
  { path: '/', component: Index, meta: { requiresAuth: false } },
  { path: '/login', component: Login, meta: { requiresAuth: false } },
  { path: '/register', component: Register, meta: { requiresAuth: false } },
  { path: '/forgot-password', component: ForgotPassword, meta: { requiresAuth: false } },
  { path: '/reset-password', component: ResetPassword, meta: { requiresAuth: false } },
  { path: '/verify-email', component: VerifyEmail, meta: { requiresAuth: false } },
  { path: '/email-confirmation', component: EmailConfirmation, meta: { requiresAuth: false } },
  { path: '/set-password', component: SetPassword, meta: { requiresAuth: false } },
  { path: '/plan-invitation', component: AcceptPlanInvitation, meta: { requiresAuth: false } },
  { path: '/agreement-invitation', component: AcceptAgreementInvitation, meta: { requiresAuth: false } },
  { path: '/register-agency', component: RegisterAgencyInvitation, meta: { requiresAuth: false } },
  { path: '/register-business', component: RegisterBusinessInvitation, meta: { requiresAuth: false } },
  { path: '/register-invited', component: RegisterInvited, meta: { requiresAuth: false } },
  { path: '/plan-purchase-success', component: PlanPurchaseSuccess, meta: { requiresAuth: false } },
  {
    path: '/admin',
    component: AdministratorDashboard,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  { 
    path: '/admin/products-table', 
    component: ProductsTable, 
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  { 
    path: '/admin/agencies-table', 
    component: AgenciesTable, 
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/people-table',
    component: PeopleTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/business-table',
    component: BusinessTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/agency-table',
    component: AgencyTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/users-table',
    component: UsersTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/user-invitations',
    component: InviteUsers,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  // COMMENTED OUT: Feature may not be needed anymore
  // {
  //   path: '/admin/module-assignments',
  //   component: ModuleAssignments,
  //   meta: { requiresAuth: true, roles: ['admin'] }
  // },
  {
    path: '/admin/alfa-modules',
    component: AlfaModulesTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/categories',
    component: CategoriesTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/revenue-distribution-rules',
    component: RevenueDistributionRulesTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/revenue-distributions',
    component: RevenueDistributionsTable,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/form-examples/custom',
    component: FormFieldsExample,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/admin/form-examples/primevue',
    component: PrimeVueExample,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/sales',
    component: AgencyDashboard,
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  { 
    path: '/sales/create-sale', 
    component: CreateSale, 
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  {
    path: '/sales/create-accommodation-agreement',
    component: CreateAccommodationAgreement,
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  { 
    path: '/sales/create-non-profitable-agreement', 
    component: CreateNonProfitableAgreement, 
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  { 
    path: '/sale/details/:id', 
    component: SaleDetails, 
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  { 
    path: '/agreement/details/:id', 
    component: AgreementDetails, 
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  
  {
    path: '/host',
    component: HostDashboard,
    meta: { requiresAuth: true, roles: ['host_user'] },
  },
  {
    path: '/host/check-agreement-status',
    component: CheckAgreementStatus,
    meta: { requiresAuth: true, roles: ['host_user'] },
  },
  {
    path: '/host/host-plan-init',
    component: CreatePlanInvitation,
    meta: { requiresAuth: true, roles: ['host_user'] },
  },
  {
    path: '/business',
    component: BusinessDashboard,
    meta: { requiresAuth: true, roles: ['business_user'] },
  },
  {
    path: '/business/create-product',
    meta: { requiresAuth: true, roles: ['business_user'] },
    component: CreateProduct
  },
  {
    path: '/business/edit-product/:id',
    meta: { requiresAuth: true, roles: ['business_user'] },
    name: 'edit-product-business',
    component: EditProduct
  },
  {
    path: '/client',
    component: ClientDashboard,
    meta: { requiresAuth: true, roles: ['client'] },
  },
  {
    path: '/external',
    component: ExternalDashboard,
    meta: { requiresAuth: true, roles: ['external_user'] },
  },
  {
    path: '/client/business/:id/products',
    name: 'client-business-products',
    component: ProductsList,
    meta: { requiresAuth: true, roles: ['client'] },
  },
  {
    path: '/market',
    component: MarketProducts,
    meta: { requiresAuth: false },
  },

  // User settings per role
  {
    path: '/admin/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['admin'] }
  },
  {
    path: '/sales/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['agency_user'] }
  },
  {
    path: '/host/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['host_user'] }
  },
  {
    path: '/business/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['business_user'] }
  },
  {
    path: '/client/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['client'] }
  },
  {
    path: '/external/user-settings',
    component: UserSettings,
    meta: { requiresAuth: true, roles: ['external_user'] }
  },
  
  { path: '/restricted', component: RestrictedAccess, meta: { requiresAuth: false } },
  { path: '/:pathMatch(.*)*', component: NotFound, meta: { requiresAuth: false } }, // Catch-all for 404
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

// Navigation Guard
router.beforeEach((to, from, next) => {
  const userStore = useUserStore()
  const isLoggedIn = userStore.isLoggedIn
  const userRole = userStore.role

  // If the route requires authentication
  if (to.meta.requiresAuth) {
    if (!isLoggedIn) {
      // Redirect to login if not authenticated
      return next('/login')
    }

    // Check if the user has the required role
    if (to.meta.roles && !to.meta.roles.includes(userRole)) {
      // Redirect to restricted access page
      return next('/restricted')
    }
  }

  // Allow access to public routes
  next()
})

export default router
