import { createRouter, createWebHistory } from 'vue-router'
import Index from '../components/Index.vue'
import Login from '../components/views/Login.vue'
import Register from '../components/views/Register.vue'
import EmailConfirmation from '../components/views/EmailConfirmation.vue'
import AdministratorDashboard from '@/js/components/dashboards/Administrator.vue'
import AgencyDashboard from '@/js/components/dashboards/Agency.vue'
import HostDashboard from '@/js/components/dashboards/Host.vue'
import BusinessDashboard from '@/js/components/dashboards/Business.vue'
import PeopleTable from '../components/dashboards/administrator-components/PeopleTable.vue'
import AgenciesTable from '../components/dashboards/administrator-components/AgenciesTable.vue'
import ProductsTable from '../components/dashboards/administrator-components/ProductsTable.vue'
import SetPassword from '../components/views/SetPassword.vue'
import api from '@/js/services/api'
import { useUserStore } from '@/js/stores/user'

const routes = [
  { path: '/', component: Index, meta: { requiresAuth: true } },
  { path: '/login', component: Login },
  { path: '/register', component: Register },
  { path: '/email-confirmation', component: EmailConfirmation },
  { path: '/set-password', component: SetPassword },
  {
    path: '/admin',
    component: AdministratorDashboard,
    meta: { requiresAuth: true },
    children: [
      {
        path: 'people-table',
        components: {
          admin: PeopleTable
        }
      },
      {
        path: 'agencies-table',
        components: {
          admin: AgenciesTable
        }
      },
      {
        path: 'products-table',
        components: {
          admin: ProductsTable
        }
      }
    ]
  },

  {
    path: '/sales',
    component: AgencyDashboard,
    meta: { requiresAuth: true },
  },
  {
    path: '/host',
    component: HostDashboard,
    meta: { requiresAuth: true },
  },
  {
    path: '/business',
    component: BusinessDashboard,
    meta: { requiresAuth: true },
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to, from, next) => {
  const userStore = useUserStore()

  if (to.path === '/' || to.path === '/login' || to.path === '/register' ) {
    return next()
  }

  if (!userStore.isLoggedIn) {
    try {
      const userResponse = await api.getUser()
      userStore.setUser(userResponse.data)
    } catch {
      return next('/login')
    }
  }

  next()
})

export default router
