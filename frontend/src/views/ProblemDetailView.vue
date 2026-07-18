<template>
  <AppLayout>
    <div class="detail-page">
      <!-- Loading State -->
      <template v-if="loading">
        <div class="container-narrow">
          <div class="skeleton-detail">
            <el-skeleton animated :rows="1" style="width: 120px; margin-bottom: 16px;" />
            <el-skeleton animated :rows="1" style="width: 70%; height: 32px; margin-bottom: 24px;" />
            <el-skeleton animated :rows="5" style="margin-bottom: 24px;" />
            <el-skeleton animated :rows="8" />
          </div>
        </div>
      </template>

      <!-- Error State: Not Found -->
      <el-result
        v-else-if="notFound"
        icon="warning"
        title="题目未找到"
        sub-title="可能已被删除或链接无效"
      >
        <template #extra>
          <el-button type="primary" @click="$router.push('/problems')">返回列表</el-button>
        </template>
      </el-result>

      <!-- Error State: Network -->
      <el-result
        v-else-if="networkError"
        icon="error"
        title="加载失败"
        sub-title="请检查网络后重试"
      >
        <template #extra>
          <el-button type="primary" @click="fetchData">重新加载</el-button>
        </template>
      </el-result>

      <!-- Main Content -->
      <template v-else-if="problem">
        <div class="container-narrow detail-container">
          <!-- Back Button -->
          <div class="back-row">
            <el-button text :icon="ArrowLeft" @click="goBack">返回列表</el-button>
          </div>

          <!-- Problem Header -->
          <div class="problem-header" id="problem-desc">
            <div class="problem-meta">
              <span class="problem-id">#{{ problem.id }}</span>
              <DifficultyTag :difficulty="problem.difficulty" />
              <WeightStars :value="problem.weight" />
            </div>
            <h1 class="problem-title">{{ problem.title }}</h1>
            <div class="problem-tags" v-if="problem.tags && problem.tags.length > 0">
              <TagBadge
                v-for="tag in problem.tags"
                :key="tag.id"
                :name="tag.name"
                :color="tag.color"
                clickable
                @click="goToTagSearch(tag.name)"
              />
            </div>
          </div>

          <!-- Action Buttons -->
          <div class="action-bar">
            <el-button :icon="Download" @click="handleExport" class="export-btn">
              导出笔记
            </el-button>
            <el-button :icon="Printer" @click="handlePrint" class="print-btn">
              打印
            </el-button>
          </div>

          <!-- Source Code Links -->
          <div v-if="sourceLinks.length > 0" class="source-links-card">
            <h3 class="source-links-title">🔗 关联源码</h3>
            <div class="source-links-list">
              <el-link
                v-for="(link, idx) in sourceLinks"
                :key="idx"
                :underline="false"
                class="source-link-item"
                @click="openSource(link)"
              >
                <span class="source-link-badge">{{ link.project }}</span>
                <span class="source-link-class">{{ link.className?.split('.').pop() }}.java</span>
                <span v-if="link.line" class="source-link-line">L{{ link.line }}</span>
                <span v-if="link.label" class="source-link-label">{{ link.label }}</span>
              </el-link>
            </div>
          </div>

          <!-- Problem Description -->
          <div class="problem-desc-section">
            <MarkdownRenderer :content="problem.description" />
          </div>

          <el-divider />

          <!-- 🎯 Key Points -->
          <KeyPointList
            v-if="solution && solution.keyPoints && solution.keyPoints.length > 0"
            :key-points="solution.keyPoints"
            :solution-id="solution.id"
          />

          <el-divider v-if="solution && solution.keyPoints && solution.keyPoints.length > 0" />

          <!-- 📝 Solution Content -->
          <div v-if="solution" class="solution-section" id="solution">
            <h2 class="section-title">
              <span class="section-icon">📝</span> 题解
            </h2>

            <!-- Single Solution (no tabs) -->
            <template v-if="allSolutions.length <= 1">
              <div class="solution-info">
                <span v-if="solution.language" class="solution-lang">
                  <el-tag size="small" effect="plain">{{ solution.language }}</el-tag>
                </span>
                <span v-if="solution.timeComplexity" class="complexity-badge">
                  时间：<code>{{ solution.timeComplexity }}</code>
                </span>
                <span v-if="solution.spaceComplexity" class="complexity-badge">
                  空间：<code>{{ solution.spaceComplexity }}</code>
                </span>
              </div>
              <MarkdownRenderer :content="solution.content" />
            </template>

            <!-- Multi-Solution Tabs -->
            <template v-else>
              <el-tabs v-model="activeSolutionTab" type="card" class="solution-tabs">
                <el-tab-pane
                  v-for="sol in allSolutions"
                  :key="sol.id"
                  :label="sol.title"
                  :name="String(sol.id)"
                >
                  <div class="solution-info">
                    <span v-if="sol.language" class="solution-lang">
                      <el-tag size="small" effect="plain">{{ sol.language }}</el-tag>
                    </span>
                    <span v-if="sol.timeComplexity" class="complexity-badge">
                      时间：<code>{{ sol.timeComplexity }}</code>
                    </span>
                    <span v-if="sol.spaceComplexity" class="complexity-badge">
                      空间：<code>{{ sol.spaceComplexity }}</code>
                    </span>
                  </div>
                  <MarkdownRenderer :content="sol.content" />
                </el-tab-pane>
              </el-tabs>
            </template>
          </div>

          <el-divider v-if="solution" />

          <!-- 💬 Follow-ups — inline render -->
          <div v-if="solution && solution.followUps && solution.followUps.length > 0" class="follow-up-section" id="follow-ups">
            <el-divider />
            <h2 class="section-title">💬 面试官追问（{{ followUpTotalCount }} 条）</h2>
            <div v-for="fu in solution.followUps" :key="fu.id" style="border:1px solid #e5e7eb;border-radius:8px;padding:16px;margin-bottom:12px;background:#fff;">
              <div style="display:flex;align-items:center;gap:8px;margin-bottom:8px;">
                <DifficultyTag :difficulty="fu.difficulty" size="small" />
                <strong style="font-size:15px;">{{ fu.question }}</strong>
              </div>
              <div v-if="fu.triggerContext" style="font-size:12px;color:#6b7280;margin-bottom:8px;">
                📌 {{ fu.triggerContext }}
              </div>
              <div v-if="fu.hint" style="font-size:12px;color:#b45309;background:#fffbeb;padding:8px;border-radius:4px;margin-bottom:8px;">
                💡 {{ fu.hint }}
              </div>
              <div style="background:#f9fafb;padding:12px;border-radius:6px;border-left:3px solid #3b82f6;font-size:14px;line-height:1.7;">
                <div style="font-size:11px;color:#9ca3af;margin-bottom:6px;">📝 参考回答</div>
                <MarkdownRenderer v-if="fu.referenceAnswer" :content="fu.referenceAnswer" />
                <span v-else style="color:#9ca3af;">暂无</span>
              </div>
              <!-- Children -->
              <div v-if="fu.children && fu.children.length > 0" style="margin:12px 0 0 20px;padding-left:12px;border-left:2px solid #3b82f6;">
                <div v-for="child in fu.children" :key="child.id" style="border:1px solid #e5e7eb;border-radius:6px;padding:12px;margin-bottom:8px;background:#fafafa;">
                  <div style="display:flex;align-items:center;gap:8px;margin-bottom:6px;">
                    <DifficultyTag :difficulty="child.difficulty" size="small" />
                    <strong style="font-size:14px;">{{ child.question }}</strong>
                  </div>
                  <div v-if="child.triggerContext" style="font-size:12px;color:#6b7280;margin-bottom:6px;">
                    📌 {{ child.triggerContext }}
                  </div>
                  <div style="background:#f9fafb;padding:10px;border-radius:4px;font-size:14px;line-height:1.7;">
                    <div style="font-size:11px;color:#9ca3af;margin-bottom:4px;">📝 参考回答</div>
                    <MarkdownRenderer v-if="child.referenceAnswer" :content="child.referenceAnswer" />
                    <span v-else style="color:#9ca3af;">暂无</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <el-divider v-if="solution && solution.followUps && solution.followUps.length > 0" />

          <!-- 📚 Extended Knowledge -->
          <ExtendedKnowledge
            v-if="solution && solution.extendedKnowledge && solution.extendedKnowledge.length > 0"
            :items="solution.extendedKnowledge"
          />

          <el-divider v-if="solution && solution.extendedKnowledge && solution.extendedKnowledge.length > 0" />

          <!-- Bottom Navigation (Prev / Next) -->
          <div class="bottom-nav">
            <el-button
              v-if="problem.prevProblem"
              :icon="ArrowLeft"
              size="large"
              @click="goToProblem(problem.prevProblem.id)"
            >
              {{ problem.prevProblem.title }}
            </el-button>
            <span v-else />
            <el-button
              v-if="problem.nextProblem"
              :icon="ArrowRight"
              size="large"
              @click="goToProblem(problem.nextProblem.id)"
            >
              {{ problem.nextProblem.title }}
            </el-button>
          </div>
        </div>

        <!-- TOC Floating -->
        <TocFloating :items="tocData" :has-solutions="allSolutions.length > 0" />

        <!-- Back to Top -->
        <el-backtop :right="40" :bottom="40" :visibility-height="300" />
      </template>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppLayout from './AppLayout.vue'
import MarkdownRenderer from '../components/MarkdownRenderer.vue'
import DifficultyTag from '../components/DifficultyTag.vue'
import WeightStars from '../components/WeightStars.vue'
import KeyPointList from '../components/KeyPointList.vue'
import ExtendedKnowledge from '../components/ExtendedKnowledge.vue'
import TocFloating from '../components/TocFloating.vue'
import TagBadge from '../components/TagBadge.vue'
import { getProblemDetail } from '../api/problems'
import { getSolutionDetail } from '../api/solutions'
import { useExportNote } from '../composables/useExportNote'
import { ElMessage } from 'element-plus'

const route = useRoute()
const router = useRouter()
const { exportMarkdown } = useExportNote()

// ── State ──
const loading = ref(true)
const networkError = ref(false)
const notFound = ref(false)
const problem = ref(null)
const solution = ref(null)
const activeSolutionTab = ref('')

// ── Follow-up total count ──
const followUpTotalCount = computed(() => {
  let count = 0
  const list = solution.value?.followUps
  if (!list) return count
  const walk = (items) => {
    for (const item of items) {
      count++
      if (item.children?.length > 0) walk(item.children)
    }
  }
  walk(list)
  return count
})

// ── All solutions from the problem ──
const allSolutions = computed(() => {
  if (!problem.value?.solutions) return []
  return problem.value.solutions
})

// ── Source links ──
const sourceLinks = computed(() => {
  try {
    return JSON.parse(problem.value?.sourceLinks || '[]')
  } catch { return [] }
})

function openSource(link) {
  const q = new URLSearchParams({
    project: link.project || 'jdk',
    version: link.version || 'jdk-21',
    class: link.className || '',
    line: link.line || ''
  })
  window.open(`/source?${q.toString()}`, '_blank')
}

// ── TOC Data ──
const tocData = computed(() => {
  const items = [
    { id: 'problem-desc', label: '题目描述', level: 1 }
  ]

  if (solution.value?.keyPoints?.length > 0) {
    items.push({ id: 'key-points', label: '🎯 回答重点', level: 1 })
  }

  if (solution.value) {
    if (allSolutions.value.length <= 1) {
      items.push({ id: 'solution', label: '📝 题解', level: 1 })
    } else {
      items.push({ id: 'solution', label: '📝 题解', level: 1 })
      for (const sol of allSolutions.value) {
        items.push({ id: `tab-${sol.id}`, label: sol.title, level: 2 })
      }
    }
  }

  if (solution.value?.followUps?.length > 0) {
    items.push({ id: 'follow-ups', label: '💬 面试官追问', level: 1 })
  }

  if (solution.value?.extendedKnowledge?.length > 0) {
    items.push({ id: 'extended-knowledge', label: '📚 拓展知识', level: 1 })
  }

  return items
})

// ── Fetch Data ──
async function fetchData() {
  const id = route.params.id
  loading.value = true
  networkError.value = false
  notFound.value = false

  try {
    const problemRes = await getProblemDetail(id)
    problem.value = problemRes.data

    // Find the first solution and load full detail
    const solutions = problem.value?.solutions || []
    if (solutions.length > 0) {
      const firstSolutionId = solutions[0].id
      activeSolutionTab.value = String(firstSolutionId)

      try {
        const solRes = await getSolutionDetail(firstSolutionId)
        solution.value = solRes.data
      } catch {
        // Solution detail may not exist yet
        solution.value = null
      }
    }
  } catch (e) {
    if (e.response?.status === 404) {
      notFound.value = true
    } else {
      networkError.value = true
    }
    problem.value = null
    solution.value = null
  } finally {
    loading.value = false
  }
}

// ── Watch solution tab change ──
watch(activeSolutionTab, async (newTabId) => {
  if (!newTabId) return
  try {
    const solRes = await getSolutionDetail(Number(newTabId))
    solution.value = solRes.data
  } catch {
    // Keep current solution
  }
})

// ── Navigation ──
function goBack() {
  router.push('/problems')
}

function goToProblem(id) {
  router.push(`/problems/${id}`)
}

function goToTagSearch(tagName) {
  router.push({ path: '/problems', query: { keyword: tagName } })
}

// ── Export ──
function handleExport() {
  if (!problem.value || !solution.value) return
  exportMarkdown(
    problem.value.title,
    solution.value.content,
    solution.value.keyPoints,
    solution.value.followUps,
    solution.value.extendedKnowledge
  )
  ElMessage.success('笔记已导出')
}

// ── Print ──
function handlePrint() {
  window.print()
}

// ── Keyboard navigation ──
function handleKeydown(e) {
  if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return
  if (e.key === 'ArrowLeft' && problem.value?.prevProblem) {
    goToProblem(problem.value.prevProblem.id)
  } else if (e.key === 'ArrowRight' && problem.value?.nextProblem) {
    goToProblem(problem.value.nextProblem.id)
  }
}

onMounted(() => {
  fetchData()
  window.addEventListener('keydown', handleKeydown)
})

// Re-fetch when route changes
watch(() => route.params.id, () => {
  fetchData()
  window.scrollTo({ top: 0, behavior: 'smooth' })
})
</script>

<style scoped>
.detail-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

/* ── Skeleton ── */
.skeleton-detail {
  padding: var(--spacing-lg) 0;
}

/* ── Back Row ── */
.back-row {
  margin-bottom: var(--spacing-md);
}

/* ── Problem Header ── */
.problem-header {
  margin-bottom: var(--spacing-lg);
}

.problem-meta {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  margin-bottom: var(--spacing-sm);
}

.problem-id {
  display: inline-block;
  padding: 2px 10px;
  border-radius: var(--radius-sm);
  background: var(--color-primary-lighter);
  color: var(--color-primary);
  font-size: var(--font-caption-sm);
  font-weight: 600;
}

.problem-title {
  font-size: var(--font-h1);
  font-weight: 700;
  color: var(--color-text-primary);
  line-height: 1.4;
  margin: var(--spacing-sm) 0;
}

.problem-tags {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
  margin-top: var(--spacing-sm);
}

/* ── Source Links ── */
.source-links-card {
  margin-bottom: var(--spacing-lg);
  padding: var(--spacing-md) var(--spacing-lg);
  background: linear-gradient(135deg, #f0f9ff 0%, #faf5ff 100%);
  border: 1px solid #e0e7ff;
  border-radius: var(--radius-md);
}

.source-links-title {
  font-size: var(--font-caption);
  font-weight: 600;
  color: var(--color-text-secondary);
  margin: 0 0 var(--spacing-sm) 0;
}

.source-links-list {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.source-link-item {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 12px;
  background: #fff;
  border: 1px solid var(--color-border);
  border-radius: 20px;
  font-size: var(--font-caption-sm);
  cursor: pointer;
  transition: border-color 0.2s, box-shadow 0.2s;
}

.source-link-item:hover {
  border-color: var(--color-primary);
  box-shadow: 0 1px 4px rgba(26, 111, 245, 0.15);
}

.source-link-badge {
  padding: 1px 6px;
  border-radius: 10px;
  background: var(--color-primary-lighter);
  color: var(--color-primary);
  font-size: 11px;
  font-weight: 600;
  text-transform: uppercase;
}

.source-link-class {
  font-family: var(--font-family-code);
  color: var(--color-text-primary);
}

.source-link-line {
  color: var(--color-text-secondary);
  font-size: 11px;
}

.source-link-label {
  color: var(--color-text-secondary);
  font-size: 11px;
  max-width: 120px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ── Action Bar ── */
.action-bar {
  display: flex;
  gap: var(--spacing-sm);
  margin-bottom: var(--spacing-lg);
}

/* ── Problem Description ── */
.problem-desc-section {
  padding: var(--spacing-md) 0;
}

/* ── Section Title ── */
.section-title {
  font-size: var(--font-h2);
  font-weight: 600;
  color: var(--color-text-primary);
  margin: 0 0 var(--spacing-md) 0;
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
}

.section-icon {
  font-size: 20px;
}

/* ── Solution Info ── */
.solution-info {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  margin-bottom: var(--spacing-md);
  flex-wrap: wrap;
}

.solution-lang {
  flex-shrink: 0;
}

.complexity-badge {
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
}

.complexity-badge code {
  background: var(--color-border-light);
  padding: 1px 6px;
  border-radius: var(--radius-sm);
  font-family: var(--font-family-code);
  font-size: var(--font-caption-sm);
}

/* ── Solution Tabs ── */
.solution-tabs {
  margin-bottom: var(--spacing-md);
}

.solution-tabs :deep(.el-tabs__header) {
  margin-bottom: var(--spacing-md);
}

/* ── Divider ── */
.detail-container :deep(.el-divider--horizontal) {
  margin: var(--spacing-xl) 0;
}

/* ── Bottom Navigation ── */
.bottom-nav {
  display: flex;
  justify-content: space-between;
  margin-top: var(--spacing-2xl);
  padding-top: var(--spacing-lg);
  border-top: 1px solid var(--color-border);
}

/* ── Responsive ── */
@media (max-width: 1366px) {
  .detail-container {
    max-width: 100%;
    padding: 0 var(--spacing-lg);
  }
}
</style>
