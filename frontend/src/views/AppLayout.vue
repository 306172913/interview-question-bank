<template>
  <div class="app-layout">
    <!-- Top Navigation Bar -->
    <header class="top-nav">
      <div class="top-nav-inner">
        <div class="nav-left">
          <router-link to="/problems" class="logo-link">
            <el-icon :size="24"><School /></el-icon>
            <span class="logo-text">面试题库学习</span>
          </router-link>
          <nav class="nav-menu">
            <router-link
              v-for="item in navItems"
              :key="item.path"
              :to="item.path"
              class="nav-item"
              :class="{ active: isActive(item.path) }"
            >
              <el-icon :size="16"><component :is="item.icon" /></el-icon>
              <span>{{ item.label }}</span>
            </router-link>
          </nav>
        </div>
        <div class="nav-right">
          <el-dropdown trigger="click">
            <span class="user-dropdown-trigger">
              <el-avatar :size="32" icon="UserFilled" />
              <span class="username-text">{{ authStore.nickname }}</span>
              <el-icon :size="14"><ArrowDown /></el-icon>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item @click="handleLogout">
                  <el-icon><SwitchButton /></el-icon>
                  退出登录
                </el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="main-content">
      <slot />
    </main>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'
import { ElMessageBox } from 'element-plus'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()

const navItems = computed(() => {
  const items = [
    { path: '/problems', label: '题库', icon: 'Collection' },
    { path: '/source', label: '源码阅读', icon: 'Document' }
  ]
  if (authStore.isAdmin) {
    items.push({ path: '/admin', label: '管理', icon: 'Setting' })
  }
  return items
})

function isActive(path) {
  if (path === '/admin') {
    return route.path.startsWith('/admin')
  }
  return route.path === path || route.path.startsWith(path + '/')
}

async function handleLogout() {
  try {
    await ElMessageBox.confirm('确定要退出登录吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    authStore.logout()
    router.push('/login')
  } catch {
    // Cancelled
  }
}
</script>

<style scoped>
.app-layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

/* ── Top Navigation ── */
.top-nav {
  position: sticky;
  top: 0;
  z-index: 1000;
  height: var(--topbar-height);
  background: var(--color-bg-card);
  border-bottom: 1px solid var(--color-border);
  box-shadow: var(--shadow-sm);
}

.top-nav-inner {
  max-width: var(--container-wide);
  margin: 0 auto;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 var(--spacing-lg);
}

.nav-left {
  display: flex;
  align-items: center;
  gap: var(--spacing-xl);
}

.logo-link {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  color: var(--color-text-primary);
  font-size: 18px;
  font-weight: 600;
  text-decoration: none;
}

.logo-link:hover {
  color: var(--color-primary);
}

.logo-text {
  white-space: nowrap;
}

.nav-menu {
  display: flex;
  align-items: center;
  gap: var(--spacing-xs);
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border-radius: var(--radius-md);
  color: var(--color-text-regular);
  font-size: var(--font-body-sm);
  text-decoration: none;
  transition: all 0.2s ease;
  position: relative;
}

.nav-item:hover {
  color: var(--color-primary);
  background: var(--color-primary-lighter);
}

.nav-item.active {
  color: var(--color-primary);
  font-weight: 600;
}

.nav-item.active::after {
  content: '';
  position: absolute;
  bottom: -1px;
  left: 16px;
  right: 16px;
  height: 2px;
  background: var(--color-primary);
  border-radius: 1px 1px 0 0;
}

/* ── User Dropdown ── */
.nav-right {
  display: flex;
  align-items: center;
}

.user-dropdown-trigger {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  cursor: pointer;
  padding: 4px 8px;
  border-radius: var(--radius-md);
  transition: background 0.2s;
}

.user-dropdown-trigger:hover {
  background: var(--color-bg-hover);
}

.username-text {
  font-size: var(--font-body-sm);
  color: var(--color-text-regular);
  max-width: 120px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ── Main Content ── */
.main-content {
  flex: 1;
  display: flex;
  flex-direction: column;
}

/* ── Responsive ── */
@media (max-width: 1024px) {
  .nav-menu {
    gap: 0;
  }
  .nav-item span {
    display: none;
  }
}

@media (max-width: 768px) {
  .logo-text {
    display: none;
  }
  .username-text {
    display: none;
  }
}
</style>
