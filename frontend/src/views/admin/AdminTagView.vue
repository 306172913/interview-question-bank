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
          <div />
          <el-button type="primary" :icon="Plus" @click="openDialog()">新建标签</el-button>
        </div>

        <!-- Table -->
        <el-table :data="list" v-loading="loading" border stripe>
          <el-table-column prop="id" label="ID" width="60" align="right" />
          <el-table-column prop="name" label="标签名" min-width="150">
            <template #default="{ row }">
              <TagBadge :name="row.name" :color="row.color" />
            </template>
          </el-table-column>
          <el-table-column prop="category" label="分类" width="120" />
          <el-table-column prop="color" label="颜色" width="80" align="center">
            <template #default="{ row }">
              <span class="color-dot" :style="{ background: row.color }" />
            </template>
          </el-table-column>
          <el-table-column prop="problemCount" label="题目数" width="80" align="center" />
          <el-table-column prop="createTime" label="创建时间" width="140" />
          <el-table-column label="操作" width="180" fixed="right" align="center">
            <template #default="{ row }">
              <el-button type="primary" link size="small" @click="openDialog(row)">编辑</el-button>
              <el-popconfirm title="确定删除此标签吗？" @confirm="handleDelete(row.id)">
                <template #reference>
                  <el-button type="danger" link size="small">删除</el-button>
                </template>
              </el-popconfirm>
            </template>
          </el-table-column>
          <template #empty>
            <el-empty description="还没有标签" :image-size="100" />
          </template>
        </el-table>

        <!-- Edit Dialog -->
        <el-dialog
          v-model="dialogVisible"
          :title="editingId ? '编辑标签' : '新建标签'"
          width="400px"
          destroy-on-close
        >
          <el-form ref="formRef" :model="form" :rules="rules" label-position="top">
            <el-form-item label="标签名称" prop="name">
              <el-input v-model="form.name" maxlength="30" show-word-limit />
            </el-form-item>
            <el-form-item label="分类" prop="category">
              <el-select v-model="form.category" filterable allow-create style="width: 100%;">
                <el-option v-for="cat in categories" :key="cat" :label="cat" :value="cat" />
              </el-select>
            </el-form-item>
            <el-form-item label="颜色">
              <div class="color-palette">
                <span
                  v-for="c in colorPalette"
                  :key="c"
                  class="color-swatch"
                  :class="{ selected: form.color === c }"
                  :style="{ background: c }"
                  @click="form.color = c"
                />
              </div>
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
import TagBadge from '../../components/TagBadge.vue'
import { getAdminTags, createTag, updateTag, deleteTag } from '../../api/admin'
import { ElMessage } from 'element-plus'

const router = useRouter()
const activeTab = ref('tags')
const loading = ref(false)
const saving = ref(false)
const list = ref([])

const dialogVisible = ref(false)
const editingId = ref(null)
const formRef = ref(null)

const categories = ['集合', '并发', 'JVM', 'MySQL', '框架', '中间件', '网络', '操作系统', '设计模式', '其他']

const colorPalette = [
  '#409EFF', '#67C23A', '#E6A23C', '#F56C6C', '#909399',
  '#B37FEB', '#2F9BDA', '#85CE61', '#F2D024', '#FF6B6B',
  '#1A6FF5', '#6C63FF', '#22C55E', '#EF4444', '#F59E0B',
  '#6366F1', '#EC4899', '#14B8A6', '#F97316', '#78716C'
]

const form = reactive({
  name: '',
  category: '',
  color: '#409EFF'
})

const rules = {
  name: [{ required: true, message: '请输入标签名称', trigger: 'blur' }]
}

async function fetchData() {
  loading.value = true
  try {
    const res = await getAdminTags()
    list.value = res.data || []
  } catch {
    list.value = []
  } finally {
    loading.value = false
  }
}

function openDialog(row) {
  if (row) {
    editingId.value = row.id
    form.name = row.name
    form.category = row.category || ''
    form.color = row.color || '#409EFF'
  } else {
    editingId.value = null
    form.name = ''
    form.category = ''
    form.color = '#409EFF'
  }
  dialogVisible.value = true
}

async function handleSave() {
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  saving.value = true
  try {
    if (editingId.value) {
      await updateTag(editingId.value, { ...form })
      ElMessage.success('更新成功')
    } else {
      await createTag({ ...form })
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
    await deleteTag(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch {
    ElMessage.error('删除失败')
  }
}

function handleTabChange(tab) {
  router.push(`/admin/${tab}`)
}

onMounted(fetchData)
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
  margin: 0;
}

.admin-tabs {
  margin-bottom: var(--spacing-md);
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--spacing-md);
}

/* ── Color Dot ── */
.color-dot {
  display: inline-block;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  border: 2px solid var(--color-border);
}

/* ── Color Palette ── */
.color-palette {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.color-swatch {
  width: 28px;
  height: 28px;
  border-radius: var(--radius-sm);
  cursor: pointer;
  border: 2px solid transparent;
  transition: all 0.15s ease;
}

.color-swatch:hover {
  transform: scale(1.15);
}

.color-swatch.selected {
  border-color: var(--color-text-primary);
  transform: scale(1.1);
  box-shadow: 0 0 0 2px var(--color-bg-card), 0 0 0 4px var(--color-text-primary);
}
</style>
