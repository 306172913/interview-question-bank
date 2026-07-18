import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const routes = [
  // ── Public ──
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/LoginView.vue'),
    meta: { guest: true }
  },

  // ── Frontend ──
  {
    path: '/',
    redirect: '/problems'
  },
  {
    path: '/problems',
    name: 'Problems',
    component: () => import('../views/ProblemListView.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/problems/:id',
    name: 'ProblemDetail',
    component: () => import('../views/ProblemDetailView.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/source',
    name: 'SourceBrowser',
    component: () => import('../views/SourceBrowserView.vue'),
    meta: { requiresAuth: true }
  },

  // ── Admin ──
  {
    path: '/admin',
    name: 'AdminDashboard',
    component: () => import('../views/admin/AdminDashboard.vue'),
    meta: { requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/problems',
    name: 'AdminProblems',
    component: () => import('../views/admin/AdminProblemView.vue'),
    meta: { requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/solutions',
    name: 'AdminSolutions',
    component: () => import('../views/admin/AdminSolutionView.vue'),
    meta: { requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/tags',
    name: 'AdminTags',
    component: () => import('../views/admin/AdminTagView.vue'),
    meta: { requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/import',
    name: 'AdminImport',
    component: () => import('../views/admin/AdminImportView.vue'),
    meta: { requiresAuth: true, requiresAdmin: true }
  },

  // ── 404 ──
  {
    path: '/:pathMatch(.*)*',
    name: 'NotFound',
    component: () => import('../views/NotFoundView.vue')
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 }
  }
})

// ── Navigation Guards ──
router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()

  // Guest-only pages (login) — redirect if already logged in
  if (to.meta.guest && authStore.isLoggedIn) {
    return next('/problems')
  }

  // Pages requiring auth
  if (to.meta.requiresAuth && !authStore.isLoggedIn) {
    return next({ path: '/login', query: { redirect: to.fullPath } })
  }

  // Admin-only pages
  if (to.meta.requiresAdmin && !authStore.isAdmin) {
    return next('/problems')
  }

  next()
})

export default router
