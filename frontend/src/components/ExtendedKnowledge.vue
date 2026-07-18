<template>
  <div v-if="groupedItems.length > 0" class="extended-knowledge-section">
    <div class="section-header">
      <h2 class="section-title" id="extended-knowledge">
        <span class="section-icon">📚</span>
        拓展知识
        <span class="section-count">（{{ totalCount }} 条）</span>
      </h2>
    </div>

    <el-collapse v-model="activeGroups" class="knowledge-collapse">
      <el-collapse-item
        v-for="group in groupedItems"
        :key="group.type"
        :name="group.type"
      >
        <template #title>
          <div class="group-title">
            <el-icon :size="16" :style="{ color: group.color }">
              <component :is="group.icon" />
            </el-icon>
            <span>{{ group.label }}</span>
            <span class="group-count">（{{ group.items.length }} 条）</span>
          </div>
        </template>

        <div class="knowledge-cards">
          <div
            v-for="(item, idx) in getDisplayItems(group)"
            :key="item.id"
            class="knowledge-card"
            @click="handleClick(item)"
          >
            <el-icon :size="16" :style="{ color: group.color }">
              <component :is="group.icon" />
            </el-icon>
            <div class="knowledge-content">
              <span class="knowledge-title">{{ item.title }}</span>
              <span v-if="item.description" class="knowledge-desc">{{ item.description }}</span>
            </div>
            <el-icon v-if="item.typeCode === 'EXTERNAL_LINK'" :size="12" class="external-icon">
              <TopRight />
            </el-icon>
          </div>

          <el-button
            v-if="group.items.length > DISPLAY_LIMIT && !groupExpanded[group.type]"
            text
            type="primary"
            size="small"
            class="show-more-btn"
            @click="groupExpanded[group.type] = true"
          >
            查看全部（{{ group.items.length }}）
          </el-button>
          <el-button
            v-if="groupExpanded[group.type]"
            text
            type="info"
            size="small"
            class="show-more-btn"
            @click="groupExpanded[group.type] = false"
          >
            收起
          </el-button>
        </div>
      </el-collapse-item>
    </el-collapse>
  </div>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()

const DISPLAY_LIMIT = 5

const props = defineProps({
  items: {
    type: Array,
    default: () => []
  }
})

// ── Type Config ──
const typeConfig = {
  RELATED_PROBLEM: { icon: 'Link', color: '#1A6FF5', label: '关联题目' },
  RELATED_CONCEPT: { icon: 'Connection', color: '#6C63FF', label: '关联概念' },
  JDK_SOURCE: { icon: 'Document', color: '#22C55E', label: 'JDK 源码' },
  EXTERNAL_LINK: { icon: 'Share', color: '#F59E0B', label: '外部文章' },
  REAL_WORLD: { icon: 'Monitor', color: '#6366F1', label: '应用场景' }
}

const typeOrder = ['RELATED_PROBLEM', 'RELATED_CONCEPT', 'JDK_SOURCE', 'EXTERNAL_LINK', 'REAL_WORLD']

const groupExpanded = reactive({})
const activeGroups = ref(typeOrder.filter(t => hasItems(t)))

function hasItems(type) {
  return props.items.some(item => item.typeCode === type)
}

const totalCount = computed(() => props.items.length)

const groupedItems = computed(() => {
  const groups = []
  for (const type of typeOrder) {
    const items = props.items
      .filter(item => item.typeCode === type)
      .sort((a, b) => a.sortOrder - b.sortOrder)

    if (items.length > 0) {
      groups.push({
        type,
        label: typeConfig[type]?.label || type,
        icon: typeConfig[type]?.icon || 'Document',
        color: typeConfig[type]?.color || '#666',
        items
      })
    }
  }
  return groups
})

function getDisplayItems(group) {
  if (groupExpanded[group.type]) {
    return group.items
  }
  return group.items.slice(0, DISPLAY_LIMIT)
}

// ── Click handler ──
function handleClick(item) {
  switch (item.typeCode) {
    case 'RELATED_PROBLEM':
      if (item.payload?.problemId) {
        router.push(`/problems/${item.payload.problemId}`)
      }
      break
    case 'RELATED_CONCEPT':
      if (item.payload?.conceptKeywords) {
        // Trigger global search
        router.push({ path: '/problems', query: { keyword: item.title } })
      }
      break
    case 'JDK_SOURCE':
      if (item.payload?.className) {
        const version = item.payload.version || '17'
        const line = item.payload.line || 1
        window.open(`/source?class=${encodeURIComponent(item.payload.className)}&version=${version}&line=${line}`, '_blank')
      }
      break
    case 'EXTERNAL_LINK':
      if (item.payload?.url) {
        window.open(item.payload.url, '_blank', 'noopener,noreferrer')
      }
      break
    case 'REAL_WORLD':
      // Expand/focus the specific card
      break
    default:
      break
  }
}
</script>

<style scoped>
.extended-knowledge-section {
  margin: var(--spacing-xl) 0;
}

.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: var(--spacing-md);
}

.section-title {
  font-size: var(--font-h2);
  font-weight: 600;
  color: var(--color-text-primary);
  margin: 0;
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
}

.section-icon {
  font-size: 20px;
}

.section-count {
  font-size: var(--font-body-sm);
  font-weight: 400;
  color: var(--color-text-secondary);
}

/* ── Collapse ── */
.knowledge-collapse {
  border: none;
}

.knowledge-collapse :deep(.el-collapse-item__header) {
  font-size: var(--font-h4);
  font-weight: 600;
  padding: 12px 16px;
  border-radius: var(--radius-md);
  background: var(--color-bg-card);
  border: 1px solid var(--color-border);
  margin-bottom: 4px;
}

.knowledge-collapse :deep(.el-collapse-item__wrap) {
  border: none;
  padding: 8px 0;
}

.knowledge-collapse :deep(.el-collapse-item__content) {
  padding-bottom: 0;
}

.group-title {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
}

.group-count {
  font-size: var(--font-caption);
  font-weight: 400;
  color: var(--color-text-secondary);
}

/* ── Knowledge Cards ── */
.knowledge-cards {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.knowledge-card {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 16px;
  border-radius: var(--radius-md);
  cursor: pointer;
  transition: all 0.2s ease;
  border: 1px solid transparent;
}

.knowledge-card:hover {
  background: var(--color-primary-lighter);
  border-color: var(--color-primary);
  transform: translateX(4px);
}

.knowledge-content {
  flex: 1;
  min-width: 0;
}

.knowledge-title {
  font-size: var(--font-body-sm);
  color: var(--color-text-primary);
  font-weight: 500;
}

.knowledge-desc {
  display: block;
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
  margin-top: 2px;
}

.external-icon {
  color: var(--color-text-secondary);
  opacity: 0.5;
  transition: opacity 0.2s;
  flex-shrink: 0;
}

.knowledge-card:hover .external-icon {
  opacity: 1;
  color: var(--color-warning);
}

.show-more-btn {
  margin-left: 32px;
  padding: 4px 0;
  font-size: var(--font-caption);
}
</style>
