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

        <!-- Step Indicator -->
        <el-steps :active="currentStep" finish-status="success" align-center class="import-steps">
          <el-step title="输入来源" />
          <el-step title="预览确认" />
          <el-step title="导入完成" />
        </el-steps>

        <!-- Step 1: Input Source -->
        <div v-if="currentStep === 0" class="step-content">
          <el-card shadow="hover" class="import-card">
            <template #header>
              <div class="card-title">📥 输入来源</div>
            </template>

            <el-radio-group v-model="sourceType" class="source-type-group">
              <el-radio value="text">文本粘贴</el-radio>
              <el-radio value="url">URL 输入</el-radio>
              <el-radio value="ai">AI 生成</el-radio>
            </el-radio-group>

            <!-- Text Input -->
            <div v-if="sourceType === 'text'" class="source-input">
              <el-input
                v-model="textContent"
                type="textarea"
                :rows="12"
                placeholder="粘贴面经/博客/题库页面的正文内容（支持 Markdown）..."
              />
            </div>

            <!-- URL Input -->
            <div v-else-if="sourceType === 'url'" class="source-input">
              <el-input
                v-model="urlContent"
                placeholder="输入文章 URL（支持掘金、知乎、CSDN、博客园、GitHub）"
              >
                <template #prepend>URL</template>
              </el-input>
            </div>

            <!-- AI Generate -->
            <div v-else class="source-input">
              <el-form label-position="top">
                <el-form-item label="知识点">
                  <el-input v-model="aiTopic" placeholder="如：HashMap 底层原理" />
                </el-form-item>
                <el-row :gutter="16">
                  <el-col :span="12">
                    <el-form-item label="生成题数">
                      <el-input-number v-model="aiCount" :min="1" :max="5" />
                    </el-form-item>
                  </el-col>
                  <el-col :span="12">
                    <el-form-item label="难度倾向">
                      <el-select v-model="aiDifficulty" style="width: 100%;">
                        <el-option label="自动" value="auto" />
                        <el-option label="简单" value="Easy" />
                        <el-option label="中等" value="Medium" />
                        <el-option label="困难" value="Hard" />
                      </el-select>
                    </el-form-item>
                  </el-col>
                </el-row>
              </el-form>
            </div>

            <div class="step-actions">
              <el-button
                type="primary"
                :icon="MagicStick"
                :loading="parsing"
                :disabled="!canParse"
                @click="handleParse"
              >
                {{ parsing ? 'AI 正在分析内容...' : 'AI 智能解析' }}
              </el-button>
            </div>

            <el-alert
              v-if="parseError"
              :title="parseError"
              type="error"
              :closable="false"
              show-icon
              style="margin-top: 12px;"
            />
          </el-card>
        </div>

        <!-- Step 2: Preview & Confirm -->
        <div v-if="currentStep === 1" class="step-content">
          <el-alert
            v-if="parseResult"
            :title="`AI 已识别出 ${parseResult.problems?.length || 0} 道题目，请逐条确认`"
            type="info"
            :closable="false"
            show-icon
            style="margin-bottom: 16px;"
          />

          <div v-if="parseResult?.problems" class="preview-list">
            <el-card
              v-for="(item, idx) in parseResult.problems"
              :key="idx"
              shadow="hover"
              class="preview-card"
            >
              <template #header>
                <div class="preview-card-header">
                  <span class="preview-title">题目 #{{ idx + 1 }}: {{ item.title }}</span>
                  <el-checkbox v-model="item._confirmed" :label="`确认`" />
                </div>
              </template>

              <el-row :gutter="16">
                <el-col :span="12">
                  <el-form-item label="难度">
                    <el-select v-model="item.difficulty" size="small">
                      <el-option label="简单" value="Easy" />
                      <el-option label="中等" value="Medium" />
                      <el-option label="困难" value="Hard" />
                    </el-select>
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="权重">
                    <WeightStars v-model="item.weight" :interactive="true" size="small" />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-form-item label="标签">
                <el-select v-model="item.tagIds" multiple filterable size="small" style="width: 100%;">
                  <el-option v-for="tag in allTags" :key="tag.id" :label="tag.name" :value="tag.id" />
                </el-select>
              </el-form-item>

              <el-form-item label="题目描述">
                <el-input v-model="item.description" type="textarea" :rows="4" size="small" />
              </el-form-item>

              <el-collapse class="preview-details">
                <el-collapse-item title="题解内容" name="solution">
                  <el-input v-model="item.solution.content" type="textarea" :rows="5" size="small" />
                </el-collapse-item>
                <el-collapse-item title="回答重点" name="keypoints" v-if="item.solution?.keyPoints?.length">
                  <div v-for="(kp, kpi) in item.solution.keyPoints" :key="kpi" class="inline-row">
                    <el-select v-model="kp.weight" size="small" style="width: 80px;">
                      <el-option label="P0" value="P0" />
                      <el-option label="P1" value="P1" />
                      <el-option label="P2" value="P2" />
                    </el-select>
                    <el-input v-model="kp.title" size="small" style="flex: 1;" />
                  </div>
                </el-collapse-item>
              </el-collapse>
            </el-card>
          </div>

          <div class="step-actions">
            <el-button @click="currentStep = 0">返回编辑</el-button>
            <el-button
              type="success"
              :icon="Check"
              :loading="importing"
              :disabled="!hasConfirmed"
              @click="handleConfirm"
            >
              {{ importing ? '导入中...' : `一键入库（${confirmedCount} 题）` }}
            </el-button>
          </div>
        </div>

        <!-- Step 3: Complete -->
        <div v-if="currentStep === 2" class="step-content">
          <el-result
            icon="success"
            title="导入成功"
            :sub-title="`成功导入 ${importedCount} 道题目`"
          >
            <template #extra>
              <el-button type="primary" @click="goToProblems">查看题目列表</el-button>
              <el-button @click="resetImport">继续导入</el-button>
            </template>
          </el-result>
        </div>
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppLayout from '../AppLayout.vue'
import WeightStars from '../../components/WeightStars.vue'
import { parseImport, confirmImport } from '../../api/admin'
import { getTags } from '../../api/tags'
import { ElMessage } from 'element-plus'

const router = useRouter()
const activeTab = ref('import')

const currentStep = ref(0)
const sourceType = ref('text')
const textContent = ref('')
const urlContent = ref('')
const aiTopic = ref('')
const aiCount = ref(1)
const aiDifficulty = ref('auto')

const parsing = ref(false)
const importing = ref(false)
const parseResult = ref(null)
const parseError = ref('')
const importedCount = ref(0)

const allTags = ref([])

const canParse = computed(() => {
  if (sourceType.value === 'text') return textContent.value.trim().length > 0
  if (sourceType.value === 'url') return urlContent.value.trim().length > 0
  return aiTopic.value.trim().length > 0
})

const hasConfirmed = computed(() => {
  if (!parseResult.value?.problems) return false
  return parseResult.value.problems.some(p => p._confirmed)
})

const confirmedCount = computed(() => {
  if (!parseResult.value?.problems) return 0
  return parseResult.value.problems.filter(p => p._confirmed).length
})

async function handleParse() {
  parsing.value = true
  parseError.value = ''
  try {
    let data = { sourceType: sourceType.value }
    if (sourceType.value === 'url') {
      data.sourceContent = urlContent.value
    } else if (sourceType.value === 'ai') {
      data.sourceContent = aiTopic.value
      data.options = { autoTag: true, autoDifficulty: true, autoWeight: true, count: aiCount.value, difficulty: aiDifficulty.value }
    } else {
      data.sourceContent = textContent.value
    }

    const res = await parseImport(data)
    // Ensure each problem has _confirmed flag
    if (res.data?.problems) {
      res.data.problems = res.data.problems.map(p => ({
        ...p,
        _confirmed: true,
        tagIds: (p.suggestedTags || []).filter(t => !t.isNew).map(t => t.existingTagId)
      }))
    }
    parseResult.value = res.data
    currentStep.value = 1
  } catch (e) {
    // Extract the specific error message from the API response
    const msg = e?.response?.data?.message || e?.message || 'AI 解析失败，请检查输入内容或重试'
    parseError.value = msg
    ElMessage.error(msg)
  } finally {
    parsing.value = false
  }
}

async function handleConfirm() {
  importing.value = true
  try {
    const confirmed = (parseResult.value.problems || []).filter(p => p._confirmed)
    await confirmImport({ problems: confirmed })
    importedCount.value = confirmed.length
    currentStep.value = 2
  } catch {
    ElMessage.error('导入失败，请重试')
  } finally {
    importing.value = false
  }
}

function resetImport() {
  currentStep.value = 0
  parseResult.value = null
  parseError.value = ''
  textContent.value = ''
  urlContent.value = ''
  aiTopic.value = ''
}

function goToProblems() {
  router.push('/problems')
}

function handleTabChange(tab) {
  router.push(`/admin/${tab}`)
}

onMounted(async () => {
  try {
    const res = await getTags()
    allTags.value = res.data || []
  } catch { /* optional */ }
})
</script>

<style scoped>
.admin-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

.admin-header { margin-bottom: var(--spacing-md); }
.admin-title { font-size: var(--font-h1); font-weight: 700; margin: 0; }
.admin-tabs { margin-bottom: var(--spacing-md); }

/* ── Steps ── */
.import-steps {
  margin-bottom: var(--spacing-xl);
}

/* ── Step Content ── */
.step-content {
  max-width: 800px;
}

.import-card {
  border: 1px solid var(--color-border);
}

.card-title {
  font-size: var(--font-h4);
  font-weight: 600;
}

.source-type-group {
  display: flex;
  gap: var(--spacing-lg);
  margin-bottom: var(--spacing-lg);
}

.source-input {
  margin-bottom: var(--spacing-lg);
}

.step-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-sm);
  padding-top: var(--spacing-md);
  border-top: 1px solid var(--color-border-light);
}

/* ── Preview ── */
.preview-list {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-md);
}

.preview-card {
  border: 1px solid var(--color-border);
}

.preview-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.preview-title {
  font-weight: 600;
  color: var(--color-text-primary);
}

.preview-details {
  margin-top: var(--spacing-sm);
  border: none;
}

.inline-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
}
</style>
