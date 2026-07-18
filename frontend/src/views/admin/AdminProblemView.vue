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

        <!-- Toolbar -->
        <div class="toolbar">
          <div class="toolbar-left">
            <el-input
              v-model="searchKeyword"
              placeholder="搜索题目..."
              :prefix-icon="Search"
              clearable
              size="default"
              style="width: 260px;"
              @clear="fetchData"
              @keyup.enter="fetchData"
            />
            <el-select v-model="filterDifficulty" placeholder="全部难度" clearable size="default" style="width: 130px;" @change="fetchData">
              <el-option label="全部" value="" />
              <el-option label="简单" value="Easy" />
              <el-option label="中等" value="Medium" />
              <el-option label="困难" value="Hard" />
            </el-select>
          </div>
          <el-button type="primary" :icon="Plus" @click="openDialog()">新建题目</el-button>
        </div>

        <!-- Table -->
        <el-table :data="list" v-loading="loading" border stripe class="problem-table">
          <el-table-column prop="id" label="ID" width="60" align="right" />
          <el-table-column prop="title" label="标题" min-width="200" show-overflow-tooltip />
          <el-table-column label="难度" width="100" align="center">
            <template #default="{ row }">
              <DifficultyTag :difficulty="row.difficulty" size="small" />
            </template>
          </el-table-column>
          <el-table-column label="标签" width="200">
            <template #default="{ row }">
              <TagBadge
                v-for="tag in (row.tags || [])"
                :key="tag.id"
                :name="tag.name"
                :color="tag.color"
                class="admin-tag-item"
              />
            </template>
          </el-table-column>
          <el-table-column label="权重" width="90" align="center">
            <template #default="{ row }">
              <WeightStars :value="row.weight" size="small" />
            </template>
          </el-table-column>
          <el-table-column prop="createTime" label="创建时间" width="150" />
          <el-table-column label="操作" width="180" fixed="right" align="center">
            <template #default="{ row }">
              <el-button type="primary" link size="small" @click="openDialog(row)">编辑</el-button>
              <el-button type="success" link size="small" @click="goToSolution(row.id)">题解</el-button>
              <el-popconfirm
                title="确定删除此题目吗？此操作不可恢复"
                @confirm="handleDelete(row.id)"
              >
                <template #reference>
                  <el-button type="danger" link size="small">删除</el-button>
                </template>
              </el-popconfirm>
            </template>
          </el-table-column>
          <template #empty>
            <el-empty description="还没有题目，点击新建开始" :image-size="100" />
          </template>
        </el-table>

        <!-- Pagination -->
        <div class="pagination-wrapper" v-if="total > 0">
          <el-pagination
            v-model:current-page="currentPage"
            :page-size="pageSize"
            :total="total"
            :page-sizes="[10, 20, 50]"
            background
            layout="total, sizes, prev, pager, next, jumper"
            @current-change="fetchData"
            @size-change="handleSizeChange"
          />
        </div>

        <!-- Edit Dialog -->
        <el-dialog
          v-model="dialogVisible"
          :title="editingId ? '编辑题目' : '新建题目'"
          width="640px"
          top="8vh"
          destroy-on-close
        >
          <el-form ref="formRef" :model="form" :rules="rules" label-position="top">
            <el-form-item label="标题" prop="title">
              <el-input v-model="form.title" maxlength="200" show-word-limit />
            </el-form-item>
            <el-row :gutter="16">
              <el-col :span="12">
                <el-form-item label="难度" prop="difficulty">
                  <el-select v-model="form.difficulty" style="width: 100%;">
                    <el-option label="简单" value="Easy" />
                    <el-option label="中等" value="Medium" />
                    <el-option label="困难" value="Hard" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="权重" prop="weight">
                  <WeightStars v-model="form.weight" :interactive="true" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-form-item label="标签" prop="tagIds">
              <el-select v-model="form.tagIds" multiple filterable placeholder="选择标签" style="width: 100%;">
                <el-option v-for="tag in allTags" :key="tag.id" :label="tag.name" :value="tag.id" />
              </el-select>
            </el-form-item>
            <el-form-item label="题目描述（Markdown）" prop="description">
              <el-input v-model="form.description" type="textarea" :rows="6" placeholder="支持 Markdown 格式" />
            </el-form-item>
            <el-form-item label="状态">
              <el-radio-group v-model="form.status">
                <el-radio value="draft">草稿</el-radio>
                <el-radio value="published">已发布</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-form>
          <template #footer>
            <el-button @click="dialogVisible = false">取消</el-button>
            <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
          </template>
        </el-dialog>
      </div>
    </div>
  </AppLayout>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppLayout from '../AppLayout.vue'
import DifficultyTag from '../../components/DifficultyTag.vue'
import WeightStars from '../../components/WeightStars.vue'
import TagBadge from '../../components/TagBadge.vue'
import { getAdminProblems, createProblem, updateProblem, deleteProblem } from '../../api/admin'
import { getTags } from '../../api/tags'
import { ElMessage } from 'element-plus'

const router = useRouter()

const activeTab = ref('problems')
const loading = ref(false)
const saving = ref(false)
const list = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)
const allTags = ref([])

const searchKeyword = ref('')
const filterDifficulty = ref('')

const dialogVisible = ref(false)
const editingId = ref(null)
const formRef = ref(null)

const form = reactive({
  title: '',
  description: '',
  difficulty: 'Medium',
  weight: 3,
  tagIds: [],
  status: 'published'
})

const rules = {
  title: [{ required: true, message: '请输入题目标题', trigger: 'blur' }],
  difficulty: [{ required: true, message: '请选择难度', trigger: 'change' }],
  description: [{ required: true, message: '请输入题目描述', trigger: 'blur' }],
  tagIds: [{ type: 'array', min: 1, message: '至少选择一个标签', trigger: 'change' }]
}

async function fetchData() {
  loading.value = true
  try {
    const res = await getAdminProblems({
      page: currentPage.value,
      size: pageSize.value,
      keyword: searchKeyword.value || undefined,
      difficulty: filterDifficulty.value || undefined
    })
    list.value = res.data?.records || []
    total.value = res.data?.total || 0
  } catch {
    list.value = []
    total.value = 0
  } finally {
    loading.value = false
  }
}

async function fetchTags() {
  try {
    const res = await getTags()
    allTags.value = res.data || []
  } catch { /* optional */ }
}

function openDialog(row) {
  if (row) {
    editingId.value = row.id
    form.title = row.title
    form.description = row.description || ''
    form.difficulty = row.difficulty
    form.weight = row.weight
    form.tagIds = (row.tags || []).map(t => t.id)
    form.status = row.status || 'published'
  } else {
    editingId.value = null
    form.title = ''
    form.description = ''
    form.difficulty = 'Medium'
    form.weight = 3
    form.tagIds = []
    form.status = 'published'
  }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  saving.value = true
  try {
    const data = { ...form }
    if (editingId.value) {
      await updateProblem(editingId.value, data)
      ElMessage.success('更新成功')
    } else {
      await createProblem(data)
      ElMessage.success('创建成功')
    }
    dialogVisible.value = false
    fetchData()
  } catch {
    ElMessage.error('保存失败')
  } finally {
    saving.value = false
  }
}

async function handleDelete(id) {
  try {
    await deleteProblem(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch {
    ElMessage.error('删除失败')
  }
}

function goToSolution(problemId) {
  router.push(`/admin/solutions?problemId=${problemId}`)
}

function handleTabChange(tab) {
  router.push(`/admin/${tab}`)
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  fetchData()
}

onMounted(() => {
  fetchTags()
  fetchData()
})
</script>

<style scoped>
.admin-page {
  padding: var(--spacing-lg) 0 var(--spacing-2xl);
}

.admin-tag-item {
  margin-right: 4px;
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
  margin-bottom: var(--spacing-md);
}

/* ── Toolbar ── */
.toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: var(--spacing-md);
  margin-bottom: var(--spacing-md);
}

.toolbar-left {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
}

/* ── Table ── */
.problem-table {
  width: 100%;
  margin-bottom: var(--spacing-md);
}

/* ── Pagination ── */
.pagination-wrapper {
  display: flex;
  justify-content: center;
  padding-top: var(--spacing-md);
}
</style>
