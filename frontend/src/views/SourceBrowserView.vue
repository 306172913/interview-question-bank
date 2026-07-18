<template>
  <AppLayout>
    <div class="source-page">
      <!-- Mobile sidebar toggle -->
      <div class="mobile-toggle" v-if="isMobile" @click="showSidebar = !showSidebar">
        <span>{{ showSidebar ? '✕ 关闭目录' : '☰ 浏览类' }}</span>
        <span v-if="selectedClass" class="mobile-current-class">{{ selectedClass.split('.').pop() }}</span>
      </div>
      <div class="source-layout">
        <!-- Left Sidebar: Lazy-loading Package Tree + Search -->
        <aside class="source-sidebar" :class="{ 'sidebar-hidden': isMobile && !showSidebar, 'sidebar-mobile': isMobile }">
          <div class="sidebar-header">
            <el-autocomplete
              v-model="searchQuery"
              :fetch-suggestions="searchClasses"
              placeholder="搜索类名..."
              :trigger-on-focus="false"
              size="small"
              clearable
              :prefix-icon="Search"
              @select="handleSearchSelect"
            />
          </div>
          <el-tree
            ref="treeRef"
            :data="treeData"
            :props="treeProps"
            node-key="id"
            highlight-current
            lazy
            :load="loadNode"
            class="source-tree"
            @node-click="handleNodeClick"
          >
            <template #default="{ data }">
              <span class="tree-node">
                <el-icon :size="14" :color="data.type === 'class' ? '#4A90D9' : '#F59E0B'">
                  <component :is="data.type === 'class' ? 'Files' : 'Folder'" />
                </el-icon>
                <span class="tree-node-label">{{ data.name }}</span>
              </span>
            </template>
          </el-tree>
        </aside>

        <!-- Right Content: Source Viewer -->
        <main class="source-content">
          <div class="source-toolbar">
            <div class="toolbar-left">
              <span class="toolbar-label">项目：</span>
              <el-select v-model="selectedProject" size="default" style="width: 160px;" @change="handleProjectChange">
                <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
              </el-select>
              <span class="toolbar-label">版本：</span>
              <el-select v-model="selectedVersion" size="default" style="width: 130px;" @change="handleVersionChange" :disabled="!projectVersions.length">
                <el-option v-for="v in projectVersions" :key="v" :label="v" :value="v" />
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
import { ref, computed, onMounted, nextTick } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppLayout from './AppLayout.vue'
import EmptyState from '../components/EmptyState.vue'
import { getProjects, getVersions, getPackages, getChildren, getSourceContent, searchSource } from '../api/source'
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
const projects = ref([])
const selectedProject = ref('jdk')
const projectVersions = ref([])
const selectedVersion = ref('jdk-21')
const searchQuery = ref('')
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

// ── Lazy load tree nodes ──
const project = computed(() => selectedProject.value)
const version = computed(() => selectedVersion.value)

async function loadRootNodes() {
  try {
    const res = await getPackages(project.value, version.value)
    treeData.value = (res.data || []).map(pkg => ({
      id: pkg.fullName,
      name: pkg.name,
      fullName: pkg.fullName,
      type: 'package'
    }))
  } catch {
    treeData.value = []
  }
}

async function loadNode(node, resolve) {
  if (node.level === 0) {
    try {
      const res = await getPackages(project.value, version.value)
      const nodes = (res.data || []).map(pkg => ({
        id: pkg.fullName,
        name: pkg.name,
        fullName: pkg.fullName,
        type: 'package'
      }))
      resolve(nodes)
    } catch { resolve([]) }
    return
  }
  if (node.data.type === 'package') {
    try {
      const res = await getChildren(project.value, version.value, node.data.fullName)
      const result = []
      ;(res.data.packages || []).forEach(pkg => {
        result.push({
          id: pkg,
          name: pkg.substring(pkg.lastIndexOf('.') + 1),
          fullName: pkg,
          type: 'package'
        })
      })
      ;(res.data.classes || []).forEach(cls => {
        result.push({
          id: node.data.fullName + '.' + cls,
          name: cls,
          fullName: node.data.fullName + '.' + cls,
          type: 'class'
        })
      })
      resolve(result)
    } catch { resolve([]) }
    return
  }
  resolve([])
}

// ── Search autocomplete ──
async function searchClasses(query, cb) {
  if (!query || query.length < 2) { cb([]); return }
  try {
    const res = await searchSource(project.value, query)
    const suggestions = (res.data || [])
      .filter(r => r.exists && r.version === version.value)
      .map(r => ({
        value: query,
        version: r.version,
        className: parseClassName(r.path),
        path: r.path || ''
      }))
    cb(suggestions)
  } catch {
    cb([])
  }
}

/** Extract fully-qualified class name from module-relative path */
function parseClassName(p) {
  // "java.base/java/util/HashMap.java" or "java/util/HashMap.java"
  return p.replace(/\.java$/, '').replace(/^[^/]+\//, '').replace(/\//g, '.')
}

async function handleSearchSelect(item) {
  try {
    searchQuery.value = ''
    if (item.version !== selectedVersion.value) {
      selectedVersion.value = item.version
      await loadRootNodes()
      await nextTick()
    }
    // Load source first (critical path), then expand tree
    await loadSource(item.className)
    await nextTick()
    expandTreePath(item.className)
  } catch {
    // Don't let tree errors clear any state
  }
}

/** Expand tree nodes level-by-level to reveal the class (non-blocking, best-effort) */
function expandTreePath(fullClassName) {
  const parts = fullClassName.split('.')
  let currentKey = ''
  const step = (i) => {
    if (i >= parts.length - 1) {
      treeRef.value?.setCurrentKey(fullClassName)
      return
    }
    currentKey = currentKey ? currentKey + '.' + parts[i] : parts[i]
    const node = treeRef.value?.getNode(currentKey)
    if (node) {
      node.expand()
      setTimeout(() => step(i + 1), 150)
    }
  }
  step(0)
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
    const res = await getSourceContent(project.value, version.value, className)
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

// ── Project / Version Change ──
async function handleProjectChange() {
  selectedClass.value = ''
  sourceContent.value = null
  searchQuery.value = ''
  // Load versions for this project
  try {
    const res = await getVersions(selectedProject.value)
    projectVersions.value = res.data || []
    if (projectVersions.value.length > 0) {
      selectedVersion.value = projectVersions.value[0]
    }
    await loadRootNodes()
  } catch {
    projectVersions.value = []
    treeData.value = []
  }
}

async function handleVersionChange() {
  selectedClass.value = ''
  sourceContent.value = null
  searchQuery.value = ''
  await loadRootNodes()
}

// ── Init ──
onMounted(async () => {
  // Load projects
  try {
    const pRes = await getProjects()
    projects.value = pRes.data || []
    if (projects.value.length > 0) {
      const rp = route.query.project
      selectedProject.value = (rp && projects.value.find(p => p.id === rp)) ? rp : projects.value[0].id
    }
  } catch { /* use default */ }

  // Load versions
  try {
    const vRes = await getVersions(selectedProject.value)
    projectVersions.value = vRes.data || []
    if (projectVersions.value.length > 0) {
      const routeVer = route.query.version
      if (routeVer && projectVersions.value.includes(routeVer)) {
        selectedVersion.value = routeVer
      } else if (routeVer && projectVersions.value.includes(`jdk-${routeVer}`)) {
        selectedVersion.value = `jdk-${routeVer}`
      } else {
        selectedVersion.value = projectVersions.value[projectVersions.value.length - 1]
      }
    }
  } catch { /* use default */ }

  await loadRootNodes()

  const className = route.query.class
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
