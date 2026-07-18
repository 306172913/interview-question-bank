<template>
  <AppLayout>
    <div class="source-page">
      <!-- Mobile sidebar toggle -->
      <div class="mobile-toggle" v-if="isMobile" @click="showSidebar = !showSidebar">
        <span>{{ showSidebar ? '✕ 关闭目录' : '☰ 浏览类' }}</span>
        <span v-if="selectedClass" class="mobile-current-class">{{ selectedClass.split('.').pop() }}</span>
      </div>
      <div class="source-layout">
        <!-- Left Sidebar: Package Tree (lazy load) -->
        <aside class="source-sidebar" :class="{ 'sidebar-hidden': isMobile && !showSidebar, 'sidebar-mobile': isMobile }">
          <div class="sidebar-header">
            <el-input
              v-model="searchFilter"
              size="small"
              placeholder="搜索包名..."
              :prefix-icon="Search"
              clearable
            />
          </div>
          <el-tree
            ref="treeRef"
            :data="treeData"
            :props="treeProps"
            node-key="id"
            highlight-current
            :filter-node-method="filterNode"
            default-expand-all
            class="source-tree"
            @node-click="handleNodeClick"
          >
            <template #default="{ node, data }">
              <span class="tree-node">
                <el-icon :size="14" :color="data.type === 'class' ? '#4A90D9' : '#F59E0B'">
                  <component :is="data.type === 'class' ? 'Files' : 'Folder'" />
                </el-icon>
                <span class="tree-node-label">{{ node.label }}</span>
              </span>
            </template>
          </el-tree>
        </aside>

        <!-- Right Content: Source Viewer -->
        <main class="source-content">
          <div class="source-toolbar">
            <div class="toolbar-left">
              <span class="toolbar-label">JDK 版本：</span>
              <el-select v-model="selectedVersion" size="default" style="width: 130px;" @change="handleVersionChange">
                <el-option v-for="v in versions" :key="v" :label="`JDK ${v}`" :value="`jdk-${v}`" />
              </el-select>
            </div>
            <div class="toolbar-right">
              <el-breadcrumb separator="/">
                <el-breadcrumb-item v-for="(part, idx) in breadcrumbs" :key="idx">{{ part }}</el-breadcrumb-item>
              </el-breadcrumb>
            </div>
          </div>

          <!-- Source Code Area -->
          <div class="code-area">
            <EmptyState v-if="!selectedClass && !loading" description="请从左侧选择一个类查看源码" :image-size="100" />
            <div v-if="loading" class="code-loading"><el-skeleton animated :rows="20" /></div>
            <div v-if="sourceContent && !loading" class="code-viewer">
              <div class="code-meta">
                <span class="code-file-path">{{ currentClassPath }}</span>
                <span class="code-line-count">{{ sourceContent.lines || 0 }} 行</span>
              </div>
              <div class="code-scroll" ref="codeScrollRef">
                <table class="code-table">
                  <tr v-for="(line, idx) in codeLines" :key="idx" class="code-line" :class="{ highlighted: highlightLine === idx + 1 }">
                    <td class="line-number" :data-line="idx + 1">{{ idx + 1 }}</td>
                    <td class="line-content" v-html="line" />
                  </tr>
                </table>
              </div>
            </div>
            <EmptyState v-if="!loading && selectedClass && !sourceContent" :description="`未找到 ${selectedClass} 的源码`" :image-size="80" />
          </div>
        </main>
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, computed, onMounted, watch, nextTick } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppLayout from './AppLayout.vue'
import EmptyState from '../components/EmptyState.vue'
import { getPackages, getSourceContent } from '../api/source'
import hljs from 'highlight.js'

const route = useRoute()
const router = useRouter()

// ── Mobile ──
const isMobile = ref(window.innerWidth < 768)
const showSidebar = ref(!isMobile.value)
window.addEventListener('resize', () => {
  isMobile.value = window.innerWidth < 768
  if (!isMobile.value) showSidebar.value = true
})

// ── State ──
const versions = ['8', '11', '17', '18', '19', '20', '21', '25']
const selectedVersion = ref('jdk-21')
const searchFilter = ref('')
const treeData = ref([])
const treeRef = ref(null)
const loading = ref(false)
const sourceContent = ref(null)
const selectedClass = ref('')
const highlightLine = ref(0)
const codeScrollRef = ref(null)

const treeProps = {
  label: 'name',
  isLeaf: (data) => data.type === 'class'
}

// ── Breadcrumbs ──
const breadcrumbs = computed(() => {
  if (!selectedClass.value) return []
  return selectedClass.value.split('.')
})

const currentClassPath = computed(() => {
  if (!selectedClass.value) return ''
  return '/' + selectedClass.value.replace(/\./g, '/') + '.java'
})

// ── Code Lines ──
const codeLines = computed(() => {
  if (!sourceContent.value?.source) return []
  try {
    const result = hljs.highlight(sourceContent.value.source, { language: 'java' })
    return result.value.split('\n')
  } catch {
    const lines = sourceContent.value.source.split('\n')
    return lines.map(l => l.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'))
  }
})

// ── Tree Filter ──
function filterNode(value, data) {
  if (!value) return true
  return (data.name || '').toLowerCase().includes(value.toLowerCase())
}

// ── Load full tree ──
async function loadFullTree() {
  try {
    const res = await getPackages(selectedVersion.value)
    treeData.value = (res.data || []).map(buildTreeNode)
  } catch {
    treeData.value = []
  }
}

function buildTreeNode(node) {
  const children = (node.children || []).map(buildTreeNode)
  return {
    id: node.fullName,
    name: node.name,
    fullName: node.fullName,
    type: node.type || (children.length > 0 ? 'package' : 'class'),
    children: children.length > 0 ? children : (node.type === 'class' ? undefined : [])
  }
}

// ── Handle Node Click ──
function handleNodeClick(data) {
  if (data.type === 'class') {
    loadSource(data.fullName)
  }
}

async function loadSource(className) {
  loading.value = true
  selectedClass.value = className
  sourceContent.value = null
  if (isMobile.value) showSidebar.value = false
  try {
    const res = await getSourceContent(selectedVersion.value, className)
    sourceContent.value = res.data
  } catch {
    sourceContent.value = null
  } finally {
    loading.value = false
    await nextTick()
    const line = parseInt(route.query.line)
    if (line && codeScrollRef.value) {
      highlightLine.value = line
      const lineEl = codeScrollRef.value.querySelector(`[data-line="${line}"]`)
      if (lineEl) lineEl.scrollIntoView({ block: 'center' })
    }
  }
}

// ── Version Change ──
async function handleVersionChange() {
  selectedClass.value = ''
  sourceContent.value = null
  await loadFullTree()
}

// ── Watch search filter ──
watch(searchFilter, (val) => {
  treeRef.value?.filter(val)
})

// ── Init ──
onMounted(async () => {
  const className = route.query.class
  const version = route.query.version
  if (version && versions.includes(String(version))) {
    selectedVersion.value = `jdk-${version}`
  }
  await loadFullTree()
  if (className) {
    await loadSource(className)
  }
})
</script>

<style scoped>
.source-page {
  height: calc(100vh - var(--topbar-height));
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.source-layout {
  display: flex;
  flex: 1;
  overflow: hidden;
}

/* ── Sidebar ── */
.source-sidebar {
  width: var(--sidebar-width);
  flex-shrink: 0;
  border-right: 1px solid var(--color-border);
  background: var(--color-bg-card);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.sidebar-header {
  padding: var(--spacing-sm);
  border-bottom: 1px solid var(--color-border-light);
}

.source-tree {
  flex: 1;
  overflow-y: auto;
  padding: var(--spacing-sm);
  font-size: var(--font-caption);
}

.source-tree :deep(.el-tree-node__content) {
  height: 30px;
  padding-right: 8px;
}

.source-tree :deep(.el-tree-node.is-current > .el-tree-node__content) {
  background-color: var(--color-primary-lighter);
}

.tree-node {
  display: flex;
  align-items: center;
  gap: 6px;
  overflow: hidden;
}

.tree-node-label {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ── Content ── */
.source-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 0;
}

.source-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--spacing-sm) var(--spacing-md);
  border-bottom: 1px solid var(--color-border);
  background: var(--color-bg-card);
  flex-shrink: 0;
}

.toolbar-left {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
}

.toolbar-label {
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
  white-space: nowrap;
}

.toolbar-right {
  font-size: var(--font-caption-sm);
}

/* ── Code ── */
.code-area {
  flex: 1;
  overflow: hidden;
  display: flex;
  align-items: center;
  justify-content: center;
}

.code-loading {
  width: 100%;
  padding: var(--spacing-lg);
}

.code-viewer {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
}

.code-meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 16px;
  background: #252e3f;
  border-bottom: 1px solid rgba(255,255,255,0.08);
  flex-shrink: 0;
}

.code-file-path {
  font-size: var(--font-caption-sm);
  font-family: var(--font-family-code);
  color: rgba(255,255,255,0.6);
}

.code-line-count {
  font-size: var(--font-caption-sm);
  color: rgba(255,255,255,0.4);
}

.code-scroll {
  flex: 1;
  overflow: auto;
  background: var(--code-bg);
}

.code-table {
  width: 100%;
  border-collapse: collapse;
}

.code-line {
  font-family: var(--font-family-code);
  font-size: var(--font-code);
  line-height: 1.7;
}

.code-line:hover {
  background: rgba(255,255,255,0.04);
}

.code-line.highlighted {
  background: rgba(26, 111, 245, 0.2);
}

.line-number {
  width: 48px;
  min-width: 48px;
  text-align: right;
  padding: 0 12px 0 8px;
  color: rgba(255,255,255,0.25);
  user-select: none;
  border-right: 1px solid rgba(255,255,255,0.06);
  vertical-align: top;
}

.line-content {
  padding: 0 16px;
  white-space: pre;
  color: var(--code-text);
}

.code-table :deep(.hljs-keyword) { color: #C084FC; }
.code-table :deep(.hljs-string) { color: #34D399; }
.code-table :deep(.hljs-comment) { color: #64748B; font-style: italic; }
.code-table :deep(.hljs-number) { color: #FBBF24; }
.code-table :deep(.hljs-type) { color: #60A5FA; }
.code-table :deep(.hljs-meta) { color: #F97316; }
.code-table :deep(.hljs-title) { color: #60A5FA; }
.code-table :deep(.hljs-attr) { color: #F59E0B; }

/* ── Mobile Toggle ── */
.mobile-toggle {
  display: none;
  padding: 8px 12px;
  background: var(--color-bg-card);
  border-bottom: 1px solid var(--color-border);
  font-size: 13px;
  font-weight: 500;
  color: var(--color-primary);
  cursor: pointer;
  flex-shrink: 0;
  justify-content: space-between;
  align-items: center;
}

.mobile-current-class {
  font-size: 12px;
  color: var(--color-text-secondary);
  font-weight: 400;
  max-width: 50%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ── Responsive ── */
@media (max-width: 1024px) {
  .source-sidebar { width: 200px; }
}

@media (max-width: 767px) {
  .mobile-toggle { display: flex; }

  .source-sidebar {
    position: fixed;
    top: var(--topbar-height);
    left: 0;
    bottom: 0;
    width: 280px;
    z-index: 100;
    box-shadow: var(--shadow-lg);
    transition: transform 0.25s ease;
  }

  .source-sidebar.sidebar-hidden {
    transform: translateX(-100%);
  }

  .source-content { width: 100%; }

  .code-meta { padding: 6px 8px; }
  .code-file-path { font-size: 11px; }

  .line-number {
    width: 32px;
    min-width: 32px;
    padding: 0 6px 0 4px;
    font-size: 11px;
  }

  .line-content { padding: 0 8px; font-size: 12px; }

  .source-toolbar {
    flex-wrap: wrap;
    gap: 6px;
    padding: 6px 8px;
  }
}
</style>
