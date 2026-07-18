<template>
  <AppLayout>
    <div class="problem-list-page">
      <div class="container-wide">
        <!-- Page Header -->
        <div class="page-header">
          <h1 class="page-title">面试题库</h1>
          <span class="problem-count">共 {{ total }} 道题目</span>
        </div>

        <!-- Search Bar -->
        <div class="search-bar">
          <el-input
            v-model="searchKeyword"
            size="large"
            placeholder="搜索题目标题..."
            :prefix-icon="Search"
            clearable
            class="search-input"
            @clear="handleSearch"
            @keyup.enter="handleSearch"
          >
            <template #append>
              <el-button :icon="Search" @click="handleSearch">搜索</el-button>
            </template>
          </el-input>
        </div>

        <!-- Filter Bar -->
        <div class="filter-bar">
          <div class="filter-row">
            <el-radio-group
              v-model="filterDifficulty"
              size="small"
              class="filter-pills filter-pills--difficulty"
              @change="handleFilterChange"
            >
              <el-radio-button value="">全部难度</el-radio-button>
              <el-radio-button value="Easy"><span class="diff-label diff-easy">简单</span></el-radio-button>
              <el-radio-button value="Medium"><span class="diff-label diff-medium">中等</span></el-radio-button>
              <el-radio-button value="Hard"><span class="diff-label diff-hard">困难</span></el-radio-button>
            </el-radio-group>

            <el-select
              v-model="filterTagIds"
              multiple
              collapse-tags
              collapse-tags-tooltip
              :max-collapse-tags="2"
              placeholder="标签筛选"
              filterable
              clearable
              size="small"
              class="tag-select"
              @change="handleFilterChange"
            >
              <el-option v-for="tag in allTags" :key="tag.id" :label="tag.name" :value="tag.id">
                <span class="tag-opt"><span class="tag-dot" :style="{ backgroundColor: tag.color }"></span>{{ tag.name }}</span>
                <span class="tag-opt-count">{{ tag.problemCount || 0 }}</span>
              </el-option>
            </el-select>

            <el-select v-model="filterSort" size="small" class="sort-select" @change="handleFilterChange">
              <el-option label="默认排序" value="default" />
              <el-option label="高频优先" value="weight" />
              <el-option label="最新" value="newest" />
            </el-select>

            <el-button v-if="hasActiveFilters" size="small" text type="warning" @click="handleReset">清除</el-button>
          </div>
        </div>

        <!-- Loading State -->
        <template v-if="loading">
          <div v-for="i in 4" :key="i" class="skeleton-card">
            <el-skeleton animated :rows="3" />
          </div>
        </template>

        <!-- Network Error -->
        <el-result
          v-else-if="networkError"
          icon="error"
          title="加载失败"
          sub-title="请检查网络连接后重试"
        >
          <template #extra>
            <el-button type="primary" @click="fetchData">重新加载</el-button>
          </template>
        </el-result>

        <!-- Empty (no data at all) -->
        <EmptyState
          v-else-if="!loading && total === 0 && !hasActiveFilters"
          description="题库空空如也，去后台导入第一批题目吧"
          :image-size="120"
        >
          <el-button type="primary" @click="$router.push('/admin/import')">
            去导入题目
          </el-button>
        </EmptyState>

        <!-- Search/Filter No Results -->
        <EmptyState
          v-else-if="!loading && list.length === 0 && hasActiveFilters"
          description="当前筛选条件下没有题目，试试调整筛选条件"
          :image-size="100"
        >
          <el-button @click="handleReset">清除筛选</el-button>
        </EmptyState>

        <!-- Problem Cards -->
        <div v-else class="problem-list">
          <el-card
            v-for="problem in list"
            :key="problem.id"
            shadow="hover"
            class="problem-card"
            @click="goToDetail(problem.id)"
          >
            <div class="card-content">
              <div class="card-left">
                <h3 class="problem-title">{{ problem.title }}</h3>
              </div>
              <div class="card-right">
                <DifficultyTag :difficulty="problem.difficulty" size="small" />
                <WeightStars :value="problem.weight" size="small" />
              </div>
            </div>
            <div class="card-footer">
              <div class="card-tags">
                <TagBadge
                  v-for="tag in problem.tags"
                  :key="tag.id"
                  :name="tag.name"
                  :color="tag.color"
                />
              </div>
            </div>
          </el-card>
        </div>

        <!-- Pagination -->
        <div v-if="total > 0" class="pagination-wrapper">
          <el-pagination
            v-model:current-page="currentPage"
            :page-size="pageSize"
            :total="total"
            :page-sizes="[10, 20, 50]"
            background
            layout="total, sizes, prev, pager, next, jumper"
            @current-change="handlePageChange"
            @size-change="handleSizeChange"
          />
        </div>

        <!-- Back to Top -->
        <el-backtop :right="40" :bottom="40" :visibility-height="300" />
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import AppLayout from './AppLayout.vue'
import DifficultyTag from '../components/DifficultyTag.vue'
import WeightStars from '../components/WeightStars.vue'
import TagBadge from '../components/TagBadge.vue'
import EmptyState from '../components/EmptyState.vue'
import { getProblems } from '../api/problems'
import { getTags } from '../api/tags'

const router = useRouter()
const route = useRoute()

// ── State ──
const loading = ref(false)
const networkError = ref(false)
const list = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)
const allTags = ref([])

// Filters
const searchKeyword = ref('')
const filterDifficulty = ref('')
const filterWeight = ref('')
const filterTagIds = ref([])
const filterSort = ref('default')

// ── Computed ──
const hasActiveFilters = computed(() => {
  return searchKeyword.value || filterDifficulty.value || filterWeight.value ||
    filterTagIds.value.length > 0 || filterSort.value !== 'default'
})

// ── Methods ──
async function fetchData() {
  loading.value = true
  networkError.value = false
  try {
    const params = {
      page: currentPage.value,
      size: pageSize.value
    }
    if (filterDifficulty.value) params.difficulty = filterDifficulty.value
    if (filterWeight.value) params.weight = filterWeight.value
    if (filterTagIds.value.length > 0) params.tagIds = filterTagIds.value.join(',')
    if (searchKeyword.value) params.keyword = searchKeyword.value
    if (filterSort.value !== 'default') params.sort = filterSort.value

    const res = await getProblems(params)
    list.value = res.data?.records || []
    total.value = res.data?.total || 0
  } catch (e) {
    list.value = []
    total.value = 0
    if (!e.response || e.code === 'ERR_NETWORK') {
      networkError.value = true
    }
  } finally {
    loading.value = false
  }
}

async function fetchTags() {
  try {
    const res = await getTags()
    allTags.value = res.data || []
  } catch {
    // Tags are optional
  }
}

function handleSearch() {
  currentPage.value = 1
  fetchData()
}

function handleFilterChange() {
  currentPage.value = 1
  fetchData()
}

function handleReset() {
  searchKeyword.value = ''
  filterDifficulty.value = ''
  filterWeight.value = ''
  filterTagIds.value = []
  filterSort.value = 'default'
  currentPage.value = 1
  fetchData()
}

function handlePageChange(page) {
  currentPage.value = page
  fetchData()
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  fetchData()
}

function goToDetail(id) {
  router.push(`/problems/${id}`)
}

// ── Debounced search ──
let searchTimer = null
watch(searchKeyword, () => {
  if (searchTimer) clearTimeout(searchTimer)
  searchTimer = setTimeout(() => {
    currentPage.value = 1
    fetchData()
  }, 300)
})

// ── Init ──
onMounted(() => {
  fetchTags()
  fetchData()
})
</script>

<style scoped>
.problem-list-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

/* ── Page Header ── */
.page-header {
  display: flex;
  align-items: baseline;
  gap: var(--spacing-md);
  margin-bottom: var(--spacing-lg);
}

.page-title {
  font-size: var(--font-h1);
  font-weight: 700;
  color: var(--color-text-primary);
  margin: 0;
}

.problem-count {
  font-size: var(--font-body-sm);
  color: var(--color-text-secondary);
}

/* ── Search ── */
.search-bar {
  margin-bottom: var(--spacing-md);
}

.search-input {
  max-width: 600px;
}

/* ── Filter Bar ── */
.filter-bar {
  padding: var(--spacing-sm) 0;
  margin-bottom: var(--spacing-lg);
}

.filter-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.filter-pills :deep(.el-radio-button) { margin-right: 10px; }
.filter-pills :deep(.el-radio-button:last-child) { margin-right: 0; }
.filter-pills :deep(.el-radio-button__inner) {
  padding: 6px 20px;
  border-radius: 8px !important;
  border: 1.5px solid #e2e8f0 !important;
  background: #f8fafc;
  color: #475569;
  font-size: 13px;
  font-weight: 500;
  transition: all 0.2s;
}
.filter-pills :deep(.el-radio-button__inner:hover) {
  border-color: #cbd5e1 !important;
  background: #f1f5f9;
}
.filter-pills :deep(.el-radio-button.is-active .el-radio-button__inner) {
  border-color: #3b82f6 !important;
  background: #eff6ff;
  color: #2563eb;
  box-shadow: 0 1px 3px rgba(59,130,246,.12);
}

.diff-label { font-weight: 600; }
.diff-easy { color: #16a34a; }
.diff-medium { color: #d97706; }
.diff-hard { color: #dc2626; }

.tag-select { width: 180px; }
.tag-opt { display: inline-flex; align-items: center; gap: 6px; }
.tag-dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; flex-shrink: 0; }
.tag-opt-count { margin-left: 8px; color: var(--color-text-secondary); font-size: 12px; }

.sort-select { width: 120px; }

/* ── Skeleton Cards ── */
.skeleton-card {
  padding: 20px 24px;
  background: var(--color-bg-card);
  border-radius: var(--radius-md);
  margin-bottom: 12px;
  border: 1px solid var(--color-border);
}

/* ── Problem Cards ── */
.problem-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  min-height: 200px;
}

.problem-card {
  cursor: pointer;
  transition: all 0.2s ease;
  border: 1px solid var(--color-border);
}

.problem-card:hover {
  border-color: var(--color-primary);
  transform: translateY(-1px);
}

.problem-card :deep(.el-card__body) {
  padding: 20px 24px;
}

.card-content {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: var(--spacing-md);
}

.card-left {
  flex: 1;
  min-width: 0;
}

.problem-title {
  font-size: var(--font-h4);
  font-weight: 600;
  color: var(--color-text-primary);
  margin: 0;
  line-height: 1.4;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-right {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  flex-shrink: 0;
}

.card-footer {
  margin-top: var(--spacing-sm);
}

.card-tags {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
}

/* ── Pagination ── */
.pagination-wrapper {
  display: flex;
  justify-content: center;
  margin-top: var(--spacing-xl);
  padding-top: var(--spacing-lg);
}
</style>
