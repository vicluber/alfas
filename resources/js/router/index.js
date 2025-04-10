import { createRouter, createWebHistory } from 'vue-router'
import Index from '../components/Index.vue'
import Login from '../components/views/Login.vue'
import Register from '../components/views/Register.vue'
import EmailConfirmation from '../components/views/EmailConfirmation.vue'
import CreateSale from '../components/dashboards/sales-agent-components/CreateSale.vue'
import AdministratorDashboard from '@/js/components/dashboards/Administrator.vue'
import SalesAgentDashboard from '@/js/components/dashboards/SalesAgent.vue'
import UsersTable from '../components/dashboards/administrator-components/UsersTable.vue'
import AgenciesTable from '../components/dashboards/administrator-components/AgenciesTable.vue'
import ProductsTable from '../components/dashboards/administrator-components/ProductsTable.vue'
import api from '@/js/services/api'
import { useUserStore } from '@/js/stores/user'

const routes = [
  { path: '/', component: Index, meta: { requiresAuth: true } },
  { path: '/login', component: Login },
  { path: '/register', component: Register },
  { path: '/email-confirmation', component: EmailConfirmation },

  {
    path: '/admin',
    component: AdministratorDashboard,
    meta: { requiresAuth: true },
    children: [
      {
        path: 'users-table',
        components: {
          admin: UsersTable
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
    component: SalesAgentDashboard,
    meta: { requiresAuth: true },
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to, from, next) => {
  const userStore = useUserStore()

  if (to.path === '/login' || to.path === '/register') {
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

  if (to.path === '/admin' && userStore.role !== 'admin') {
    return next('/')
  }

  if (to.path === '/sales' && userStore.role !== 'sales_agent') {
    return next('/')
  }

  if (to.meta.requiresAuth && !userStore.isLoggedIn) {
    return next('/login')
  }

  next()
})

export default router
