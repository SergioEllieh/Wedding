import { createRouter, createWebHistory } from 'vue-router'
import { authService } from '@/services/authService'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),

  routes: [
    {
      path: '/',
      redirect: '/invite/demo',
    },
    {
      path: '/invite/:slug',
      name: 'invitation',
      component: () => import('@/views/InvitationView.vue'),
      props: true,
    },
    {
      path: '/admin/login',
      name: 'admin-login',
      component: () => import('@/views/admin/AdminLogin.vue'),
    },
    {
      path: '/admin',
      name: 'admin',
      component: () => import('@/views/admin/AdminDashboard.vue'),
      meta: {
        requiresAdmin: true,
      },
    },
  ],
})

// ADMIN ROUTE PROTECTION
router.beforeEach(async (to) => {
  if (to.meta.requiresAdmin || to.name === 'admin-login') {
    const authenticated = await authService.isAuthenticated()

    if (to.meta.requiresAdmin && !authenticated) {
      return { name: 'admin-login' }
    }

    if (to.name === 'admin-login' && authenticated) {
      return { name: 'admin' }
    }
  }
})

export default router
