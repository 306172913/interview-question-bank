<template>
  <AppLayout>
    <div class="admin-page">
      <div class="container-wide">
        <div class="admin-header">
          <h1 class="admin-title">管理后台</h1>
        </div>

        <!-- Sub Navigation -->
        <el-tabs v-model="activeTab" @tab-change="handleTabChange" class="admin-tabs">
          <el-tab-pane label="题目管理" name="problems" />
          <el-tab-pane label="题解编辑" name="solutions" />
          <el-tab-pane label="标签管理" name="tags" />
          <el-tab-pane label="导入题目" name="import" />
        </el-tabs>

        <!-- Dashboard Overview -->
        <div class="dashboard-cards">
          <el-row :gutter="16">
            <el-col :xs="24" :sm="12" :md="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-icon" style="background: var(--color-primary-lighter);">
                  <el-icon :size="24" color="var(--color-primary)"><Collection /></el-icon>
                </div>
                <div class="stat-info">
                  <div class="stat-value">{{ stats.problemCount || 0 }}</div>
                  <div class="stat-label">题目总数</div>
                </div>
              </el-card>
            </el-col>
            <el-col :xs="24" :sm="12" :md="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-icon" style="background: #F0FDF4;">
                  <el-icon :size="24" color="var(--color-success)"><PriceTag /></el-icon>
                </div>
                <div class="stat-info">
                  <div class="stat-value">{{ stats.tagCount || 0 }}</div>
                  <div class="stat-label">标签数量</div>
                </div>
              </el-card>
            </el-col>
            <el-col :xs="24" :sm="12" :md="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-icon" style="background: #FFFBEB;">
                  <el-icon :size="24" color="var(--color-warning)"><Edit /></el-icon>
                </div>
                <div class="stat-info">
                  <div class="stat-value">{{ stats.draftCount || 0 }}</div>
                  <div class="stat-label">草稿数</div>
                </div>
              </el-card>
            </el-col>
            <el-col :xs="24" :sm="12" :md="6">
              <el-card shadow="hover" class="stat-card">
                <div class="stat-icon" style="background: #FEF2F2;">
                  <el-icon :size="24" color="var(--color-danger)"><Clock /></el-icon>
                </div>
                <div class="stat-info">
                  <div class="stat-value">{{ stats.recentUpdate || '-' }}</div>
                  <div class="stat-label">最近更新</div>
                </div>
              </el-card>
            </el-col>
          </el-row>
        </div>

        <!-- Quick Actions -->
        <div class="quick-actions">
          <h3 class="actions-title">快捷操作</h3>
          <div class="actions-grid">
            <el-button type="primary" :icon="Plus" @click="goTo('problems')">新建题目</el-button>
            <el-button type="success" :icon="Upload" @click="goTo('import')">导入题目</el-button>
            <el-button :icon="Collection" @click="goTo('tags')">管理标签</el-button>
            <el-button :icon="ArrowLeft" @click="$router.push('/problems')">返回前台</el-button>
          </div>
        </div>
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppLayout from '../AppLayout.vue'
import { getDashboardStats } from '../../api/admin'

const router = useRouter()
const activeTab = ref('problems')

const stats = reactive({
  problemCount: 0,
  tagCount: 0,
  draftCount: 0,
  recentUpdate: '-'
})

async function fetchStats() {
  try {
    const res = await getDashboardStats()
    if (res.data) {
      Object.assign(stats, res.data)
    }
  } catch {
    // Dashboard stats are optional
  }
}

function handleTabChange(tab) {
  router.push(`/admin/${tab}`)
}

function goTo(tab) {
  router.push(`/admin/${tab}`)
}

onMounted(() => {
  fetchStats()
  // Navigate to problems tab by default if on /admin
  if (router.currentRoute.value.path === '/admin') {
    router.replace('/admin/problems')
  }
})
</script>

<style scoped>
.admin-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

.admin-header {
  margin-bottom: var(--spacing-md);
}

.admin-title {
  font-size: var(--font-h1);
  font-weight: 700;
  color: var(--color-text-primary);
  margin: 0;
}

/* ── Tabs ── */
.admin-tabs {
  margin-bottom: var(--spacing-lg);
}

/* ── Dashboard Cards ── */
.dashboard-cards {
  margin-bottom: var(--spacing-xl);
}

.stat-card {
  border: 1px solid var(--color-border);
}

.stat-card :deep(.el-card__body) {
  display: flex;
  align-items: center;
  gap: var(--spacing-md);
  padding: 20px 24px;
}

.stat-icon {
  width: 48px;
  height: 48px;
  border-radius: var(--radius-md);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: var(--color-text-primary);
  line-height: 1.2;
}

.stat-label {
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
  margin-top: 2px;
}

/* ── Quick Actions ── */
.quick-actions {
  padding: var(--spacing-lg);
  background: var(--color-bg-card);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
}

.actions-title {
  font-size: var(--font-h4);
  font-weight: 600;
  color: var(--color-text-primary);
  margin: 0 0 var(--spacing-md) 0;
}

.actions-grid {
  display: flex;
  gap: var(--spacing-sm);
  flex-wrap: wrap;
}
</style>
