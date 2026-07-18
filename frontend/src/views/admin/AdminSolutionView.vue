<template>
  <AppLayout>
    <div class="admin-page">
      <div class="container-wide">
        <div class="admin-header">
          <h1 class="admin-title">管理后台</h1>
        </div>

        <el-tabs v-model="activeTab" @tab-change="handleTabChange" class="admin-tabs">
          <el-tab-pane label="题目管理" name="problems" />
          <el-tab-pane label="题解编辑" name="solutions" />
          <el-tab-pane label="标签管理" name="tags" />
          <el-tab-pane label="导入题目" name="import" />
        </el-tabs>

        <!-- Problem Selector -->
        <div class="problem-selector">
          <span class="selector-label">选择题目：</span>
          <el-select
            v-model="selectedProblemId"
            filterable
            placeholder="搜索并选择题目"
            style="width: 400px;"
            @change="loadSolutions"
          >
            <el-option
              v-for="p in problemList"
              :key="p.id"
              :label="`#${p.id} ${p.title}`"
              :value="p.id"
            />
          </el-select>
        </div>

        <template v-if="selectedProblemId">
          <!-- Solution Tabs -->
          <div class="solution-tabs-header">
            <span class="tab-label">解法管理</span>
            <el-button size="small" :icon="Plus" @click="addSolution">添加解法</el-button>
          </div>

          <el-tabs v-model="activeSolutionId" type="card" editable class="solution-editor-tabs" @edit="handleTabEdit">
            <el-tab-pane
              v-for="sol in solutions"
              :key="sol.id"
              :label="sol.title || '新解法'"
              :name="String(sol.id)"
            >
              <el-form :model="sol" :rules="solutionRules" class="solution-form">
                <el-row :gutter="16">
                  <el-col :span="12">
                    <el-form-item label="解法标题" prop="title">
                      <el-input v-model="sol.title" placeholder="如：解法一：暴力枚举" />
                    </el-form-item>
                  </el-col>
                  <el-col :span="12">
                    <el-form-item label="编程语言">
                      <el-select v-model="sol.language" style="width: 100%;">
                        <el-option label="Java" value="Java" />
                        <el-option label="Python" value="Python" />
                        <el-option label="Go" value="Go" />
                        <el-option label="C++" value="C++" />
                      </el-select>
                    </el-form-item>
                  </el-col>
                </el-row>

                <el-row :gutter="16">
                  <el-col :span="12">
                    <el-form-item label="时间复杂度">
                      <el-input v-model="sol.timeComplexity" placeholder="如：O(n)" />
                    </el-form-item>
                  </el-col>
                  <el-col :span="12">
                    <el-form-item label="空间复杂度">
                      <el-input v-model="sol.spaceComplexity" placeholder="如：O(1)" />
                    </el-form-item>
                  </el-col>
                </el-row>

                <el-form-item label="题解内容" prop="content" class="content-form-item">
                  <div class="editor-split">
                    <div class="editor-pane">
                      <div class="pane-label">Markdown 编辑</div>
                      <el-input
                        v-model="sol.content"
                        type="textarea"
                        :rows="15"
                        placeholder="输入题解内容（Markdown）..."
                      />
                    </div>
                    <div class="editor-pane">
                      <div class="pane-label">实时预览</div>
                      <div class="preview-box markdown-body">
                        <MarkdownRenderer :content="sol.content" />
                      </div>
                    </div>
                  </div>
                </el-form-item>

                <div class="solution-actions">
                  <el-button type="primary" size="small" :loading="saving" @click="saveSolution(sol)">
                    保存解法
                  </el-button>
                </div>
              </el-form>
            </el-tab-pane>
          </el-tabs>

          <!-- Three Module Editors -->
          <div class="module-editors" v-if="activeSolutionId">
            <h3 class="module-section-title">三模块编辑</h3>

            <!-- Key Points Editor -->
            <el-collapse v-model="activeModulePanels" class="module-collapse">
              <el-collapse-item title="🎯 回答重点" name="keypoints">
                <div class="module-toolbar">
                  <el-button size="small" :icon="Plus" @click="addKeyPoint">添加重点</el-button>
                </div>
                <el-table :data="keyPoints" border size="small">
                  <el-table-column label="排序" width="60">
                    <template #default="{ $index }">{{ $index + 1 }}</template>
                  </el-table-column>
                  <el-table-column label="权重" width="90">
                    <template #default="{ row }">
                      <el-select v-model="row.weight" size="small">
                        <el-option label="P0" value="P0" />
                        <el-option label="P1" value="P1" />
                        <el-option label="P2" value="P2" />
                      </el-select>
                    </template>
                  </el-table-column>
                  <el-table-column prop="title" label="标题" min-width="200">
                    <template #default="{ row }">
                      <el-input v-model="row.title" size="small" />
                    </template>
                  </el-table-column>
                  <el-table-column prop="brief" label="提示" min-width="150">
                    <template #default="{ row }">
                      <el-input v-model="row.brief" size="small" />
                    </template>
                  </el-table-column>
                  <el-table-column label="操作" width="80" align="center">
                    <template #default="{ $index }">
                      <el-popconfirm title="确定删除？" @confirm="removeKeyPoint($index)">
                        <template #reference>
                          <el-button type="danger" size="small" text :icon="Delete" />
                        </template>
                      </el-popconfirm>
                    </template>
                  </el-table-column>
                </el-table>
                <el-button type="primary" size="small" :loading="saving" style="margin-top: 12px;" @click="saveKeyPoints">
                  保存回答重点
                </el-button>
              </el-collapse-item>

              <!-- Follow-ups Editor -->
              <el-collapse-item title="💬 面试官追问" name="followups">
                <div class="module-toolbar">
                  <el-button size="small" :icon="Plus" @click="addFollowUp(null)">添加一级追问</el-button>
                </div>
                <div class="follow-up-editor-list">
                  <div v-for="(fu, index) in allFollowUps" :key="fu._key || fu.id || index" class="fu-editor-item" :style="{ marginLeft: (fu.depth - 1) * 24 + 'px' }">
                    <div class="fu-header">
                      <span class="fu-depth">L{{ fu.depth }}</span>
                      <el-input v-model="fu.triggerContext" placeholder="触发条件" size="small" style="width: 200px;" />
                      <el-input v-model="fu.question" placeholder="追问问题" size="small" style="flex: 1;" />
                      <el-select v-model="fu.difficulty" size="small" style="width: 100px;">
                        <el-option label="简单" value="Easy" />
                        <el-option label="中等" value="Medium" />
                        <el-option label="困难" value="Hard" />
                      </el-select>
                      <el-button
                        v-if="fu.depth < 3"
                        size="small"
                        text
                        :icon="Plus"
                        title="添加子追问"
                        @click="addFollowUp(fu._key || fu.id)"
                      />
                      <el-popconfirm title="确定删除？" @confirm="removeFollowUp(fu._key || fu.id)">
                        <template #reference>
                          <el-button type="danger" size="small" text :icon="Delete" />
                        </template>
                      </el-popconfirm>
                    </div>
                    <div class="fu-body">
                      <el-input v-model="fu.hint" placeholder="思考提示" size="small" style="margin-top: 4px;" />
                      <el-input
                        v-model="fu.referenceAnswer"
                        type="textarea"
                        :rows="3"
                        placeholder="参考回答（Markdown）"
                        size="small"
                        style="margin-top: 4px;"
                      />
                    </div>
                  </div>
                </div>
                <el-button type="primary" size="small" :loading="saving" style="margin-top: 12px;" @click="saveFollowUps">
                  保存追问
                </el-button>
              </el-collapse-item>

              <!-- Extended Knowledge Editor -->
              <el-collapse-item title="📚 拓展知识" name="knowledge">
                <div class="module-toolbar">
                  <el-button size="small" :icon="Plus" @click="addKnowledge">添加知识</el-button>
                </div>
                <el-table :data="extendedKnowledgeList" border size="small">
                  <el-table-column label="类型" width="150">
                    <template #default="{ row }">
                      <el-select v-model="row.typeCode" size="small">
                        <el-option label="关联题目" value="RELATED_PROBLEM" />
                        <el-option label="关联概念" value="RELATED_CONCEPT" />
                        <el-option label="JDK 源码" value="JDK_SOURCE" />
                        <el-option label="外部文章" value="EXTERNAL_LINK" />
                        <el-option label="应用场景" value="REAL_WORLD" />
                      </el-select>
                    </template>
                  </el-table-column>
                  <el-table-column prop="title" label="标题" min-width="150">
                    <template #default="{ row }">
                      <el-input v-model="row.title" size="small" />
                    </template>
                  </el-table-column>
                  <el-table-column prop="description" label="说明" min-width="150">
                    <template #default="{ row }">
                      <el-input v-model="row.description" size="small" />
                    </template>
                  </el-table-column>
                  <el-table-column label="操作" width="80" align="center">
                    <template #default="{ $index }">
                      <el-popconfirm title="确定删除？" @confirm="removeKnowledge($index)">
                        <template #reference>
                          <el-button type="danger" size="small" text :icon="Delete" />
                        </template>
                      </el-popconfirm>
                    </template>
                  </el-table-column>
                </el-table>
                <el-button type="primary" size="small" :loading="saving" style="margin-top: 12px;" @click="saveKnowledge">
                  保存拓展知识
                </el-button>
              </el-collapse-item>
            </el-collapse>
          </div>
        </template>

        <EmptyState
          v-else
          description="请先选择一个题目"
          :image-size="100"
        />
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import AppLayout from '../AppLayout.vue'
import MarkdownRenderer from '../../components/MarkdownRenderer.vue'
import EmptyState from '../../components/EmptyState.vue'
import {
  getAdminProblems, getAdminSolutions, createSolution, updateSolution, deleteSolution,
  getKeyPoints, createKeyPoint, updateKeyPoint, deleteKeyPoint,
  getFollowUps, createFollowUp, updateFollowUp, deleteFollowUp,
  getExtendedKnowledge, createExtendedKnowledge, updateExtendedKnowledge, deleteExtendedKnowledge
} from '../../api/admin'
import { ElMessage } from 'element-plus'

const router = useRouter()
const route = useRoute()
const activeTab = ref('solutions')
const saving = ref(false)

const problemList = ref([])
const selectedProblemId = ref(null)
const solutions = ref([])
const activeSolutionId = ref('')
const activeModulePanels = ref(['keypoints'])

const solutionRules = {
  title: [{ required: true, message: '请输入解法标题', trigger: 'blur' }],
  content: [{ required: true, message: '请输入题解内容', trigger: 'blur' }]
}

const keyPoints = ref([])
const allFollowUps = ref([])
const extendedKnowledgeList = ref([])

let fuKeyCounter = 0

// ── Load Problem List ──
async function loadProblemList() {
  try {
    const res = await getAdminProblems({ size: 200 })
    problemList.value = res.data?.records || []
  } catch { /* ignore */ }
}

// ── Load Solutions ──
async function loadSolutions(problemId) {
  if (!problemId) {
    problemId = selectedProblemId.value
  }
  if (!problemId) return
  selectedProblemId.value = problemId

  try {
    const res = await getAdminSolutions(problemId)
    solutions.value = res.data || []
    if (solutions.value.length > 0) {
      activeSolutionId.value = String(solutions.value[0].id)
      await loadModules(Number(activeSolutionId.value))
    }
  } catch {
    solutions.value = []
  }
}

async function loadModules(solutionId) {
  await Promise.all([
    loadKeyPoints(solutionId),
    loadFollowUps(solutionId),
    loadKnowledge(solutionId)
  ])
}

// ── Solution CRUD ──
function addSolution() {
  const newSol = {
    _new: true,
    id: Date.now(),
    title: '新解法',
    content: '',
    language: 'Java',
    timeComplexity: '',
    spaceComplexity: '',
    approach: 'general'
  }
  solutions.value.push(newSol)
  activeSolutionId.value = String(newSol.id)
}

async function saveSolution(sol) {
  if (!sol.title?.trim()) {
    ElMessage.warning('请输入解法标题')
    return
  }
  if (!sol.content?.trim()) {
    ElMessage.warning('请输入题解内容')
    return
  }

  saving.value = true
  try {
    if (sol._new) {
      const res = await createSolution(selectedProblemId.value, {
        title: sol.title,
        content: sol.content,
        language: sol.language,
        timeComplexity: sol.timeComplexity,
        spaceComplexity: sol.spaceComplexity,
        approach: sol.approach
      })
      sol.id = res.data?.id
      sol._new = false
      activeSolutionId.value = String(sol.id)
      ElMessage.success('解法已创建')
    } else {
      await updateSolution(sol.id, {
        title: sol.title,
        content: sol.content,
        language: sol.language,
        timeComplexity: sol.timeComplexity,
        spaceComplexity: sol.spaceComplexity,
        approach: sol.approach
      })
      ElMessage.success('解法已更新')
    }
    await loadSolutions()
  } catch {
    ElMessage.error('保存失败')
  } finally {
    saving.value = false
  }
}

async function handleTabEdit(targetName, action) {
  if (action === 'remove') {
    const sol = solutions.value.find(s => String(s.id) === targetName)
    if (!sol || sol._new) {
      solutions.value = solutions.value.filter(s => String(s.id) !== targetName)
      return
    }
    try {
      await deleteSolution(sol.id)
      ElMessage.success('解法已删除')
      await loadSolutions()
    } catch {
      ElMessage.error('删除失败')
    }
  }
}

// ── Key Points ──
async function loadKeyPoints(solutionId) {
  try {
    const res = await getKeyPoints(solutionId)
    keyPoints.value = res.data || []
  } catch { keyPoints.value = [] }
}

function addKeyPoint() {
  keyPoints.value.push({
    _new: true,
    title: '',
    brief: '',
    weight: 'P1',
    sortOrder: keyPoints.value.length
  })
}

function removeKeyPoint(index) {
  keyPoints.value.splice(index, 1)
}

async function saveKeyPoints() {
  saving.value = true
  const sid = Number(activeSolutionId.value)
  try {
    for (const kp of keyPoints.value) {
      if (kp._new) {
        await createKeyPoint(sid, kp)
      } else {
        await updateKeyPoint(sid, kp.id, kp)
      }
    }
    ElMessage.success('回答重点已保存')
    await loadKeyPoints(sid)
  } catch {
    ElMessage.error('保存失败')
  } finally {
    saving.value = false
  }
}

// ── Follow-ups ──
async function loadFollowUps(solutionId) {
  try {
    const res = await getFollowUps(solutionId)
    allFollowUps.value = flattenTree(res.data || [])
  } catch { allFollowUps.value = [] }
}

function flattenTree(tree, depth = 1) {
  let result = []
  for (const node of tree || []) {
    result.push({ ...node, _key: node.id || ++fuKeyCounter, depth })
    if (node.children && node.children.length > 0) {
      result = result.concat(flattenTree(node.children, depth + 1))
    }
  }
  return result
}

function addFollowUp(parentKey) {
  const parent = parentKey ? allFollowUps.value.find(f => (f._key || f.id) === parentKey) : null
  allFollowUps.value.push({
    _new: true,
    _key: ++fuKeyCounter,
    parentId: parent ? (parent.id || null) : null,
    depth: parent ? parent.depth + 1 : 1,
    sortOrder: allFollowUps.value.length,
    triggerContext: '',
    question: '',
    hint: '',
    referenceAnswer: '',
    difficulty: 'Medium'
  })
}

function removeFollowUp(key) {
  // Also remove children
  const target = allFollowUps.value.find(f => (f._key || f.id) === key)
  if (!target) return
  allFollowUps.value = allFollowUps.value.filter(f => {
    if ((f._key || f.id) === key) return false
    // Remove children recursively
    return true
  })
}

async function saveFollowUps() {
  saving.value = true
  const sid = Number(activeSolutionId.value)
  try {
    for (const fu of allFollowUps.value) {
      if (fu._new) {
        await createFollowUp(sid, fu)
      } else {
        await updateFollowUp(sid, fu.id, fu)
      }
    }
    ElMessage.success('追问已保存')
    await loadFollowUps(sid)
  } catch {
    ElMessage.error('保存失败')
  } finally {
    saving.value = false
  }
}

// ── Extended Knowledge ──
async function loadKnowledge(solutionId) {
  try {
    const res = await getExtendedKnowledge(solutionId)
    extendedKnowledgeList.value = res.data || []
  } catch { extendedKnowledgeList.value = [] }
}

function addKnowledge() {
  extendedKnowledgeList.value.push({
    _new: true,
    typeCode: 'RELATED_PROBLEM',
    title: '',
    description: '',
    payload: '{}',
    sortOrder: extendedKnowledgeList.value.length
  })
}

function removeKnowledge(index) {
  extendedKnowledgeList.value.splice(index, 1)
}

async function saveKnowledge() {
  saving.value = true
  const sid = Number(activeSolutionId.value)
  try {
    for (const ek of extendedKnowledgeList.value) {
      let payload = ek.payload
      if (typeof payload === 'object') payload = JSON.stringify(payload)
      if (ek._new) {
        await createExtendedKnowledge(sid, { ...ek, payload })
      } else {
        await updateExtendedKnowledge(sid, ek.id, { ...ek, payload })
      }
    }
    ElMessage.success('拓展知识已保存')
    await loadKnowledge(sid)
  } catch {
    ElMessage.error('保存失败')
  } finally {
    saving.value = false
  }
}

function handleTabChange(tab) {
  router.push(`/admin/${tab}`)
}

onMounted(() => {
  loadProblemList()
  const pid = route.query.problemId
  if (pid) {
    selectedProblemId.value = Number(pid)
    loadSolutions(Number(pid))
  }
})
</script>

<style scoped>
.admin-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

.admin-header { margin-bottom: var(--spacing-md); }
.admin-title { font-size: var(--font-h1); font-weight: 700; margin: 0; }
.admin-tabs { margin-bottom: var(--spacing-md); }

/* ── Problem Selector ── */
.problem-selector {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  padding: var(--spacing-md);
  background: var(--color-bg-card);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  margin-bottom: var(--spacing-lg);
}

.selector-label {
  font-weight: 600;
  white-space: nowrap;
}

/* ── Solution Tabs ── */
.solution-tabs-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: var(--spacing-sm);
}

.tab-label {
  font-size: var(--font-h4);
  font-weight: 600;
}

.solution-editor-tabs {
  margin-bottom: var(--spacing-lg);
}

/* ── Editor Split ── */
.editor-split {
  display: flex;
  gap: var(--spacing-md);
  min-height: 400px;
}

.editor-pane {
  flex: 1;
  min-width: 0;
}

.pane-label {
  font-size: var(--font-caption);
  font-weight: 600;
  color: var(--color-text-secondary);
  margin-bottom: var(--spacing-sm);
}

.preview-box {
  padding: var(--spacing-md);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  background: var(--color-bg-card);
  min-height: 350px;
  max-height: 500px;
  overflow-y: auto;
}

.solution-actions {
  margin-top: var(--spacing-md);
  text-align: right;
}

/* ── Module Editors ── */
.module-editors {
  margin-top: var(--spacing-xl);
}

.module-section-title {
  font-size: var(--font-h3);
  font-weight: 600;
  margin: 0 0 var(--spacing-md) 0;
}

.module-collapse {
  border: none;
}

.module-collapse :deep(.el-collapse-item__header) {
  font-size: var(--font-h4);
  font-weight: 600;
}

.module-toolbar {
  display: flex;
  justify-content: flex-end;
  margin-bottom: var(--spacing-sm);
}

/* ── Follow-up Editor ── */
.follow-up-editor-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.fu-editor-item {
  padding: 12px;
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  background: var(--color-bg-card);
}

.fu-header {
  display: flex;
  align-items: center;
  gap: 8px;
}

.fu-depth {
  font-size: var(--font-caption-sm);
  font-weight: 700;
  color: var(--color-primary);
  padding: 2px 6px;
  border-radius: var(--radius-sm);
  background: var(--color-primary-lighter);
}

.fu-body {
  margin-top: 4px;
  display: flex;
  flex-direction: column;
  gap: 4px;
}
</style>
