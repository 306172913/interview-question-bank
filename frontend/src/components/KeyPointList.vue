<template>
  <div v-if="keyPoints && keyPoints.length > 0" class="key-point-section">
    <div class="section-header">
      <h2 class="section-title" id="key-points">
        <span class="section-icon">🎯</span>
        回答重点
        <span class="section-count">（共 {{ keyPoints.length }} 条）</span>
      </h2>
      <el-button
        size="small"
        text
        type="warning"
        :icon="RefreshRight"
        class="reset-btn"
        @click="handleReset"
      >
        重置自检
      </el-button>
    </div>

    <div class="key-point-list">
      <div
        v-for="(kp, index) in keyPoints"
        :key="kp.id"
        class="key-point-card"
        :class="[
          `weight-${kp.weight.toLowerCase()}`,
          { checked: isChecked(kp.id) }
        ]"
      >
        <span
          class="key-point-checkbox"
          :class="{ checked: isChecked(kp.id) }"
          @click="handleToggle(kp.id, index, $event)"
        >
          <el-icon v-if="isChecked(kp.id)" :size="14"><Check /></el-icon>
        </span>
        <div class="key-point-body">
          <span class="weight-tag" :class="`weight-${kp.weight.toLowerCase()}`">
            {{ kp.weight }} {{ weightLabel(kp.weight) }}
          </span>
          <span class="key-point-title">{{ kp.title }}</span>
          <span v-if="kp.brief" class="key-point-brief">{{ kp.brief }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { ElMessageBox } from 'element-plus'
import { useKeyPointCheck } from '../composables/useKeyPointCheck'

const props = defineProps({
  keyPoints: {
    type: Array,
    default: () => []
  },
  solutionId: {
    type: Number,
    required: true
  }
})

const { isChecked, toggle, resetAll, shiftRangeToggle, setLastClicked } =
  useKeyPointCheck(computed(() => props.solutionId))

const allIds = computed(() => props.keyPoints.map(kp => kp.id))

function weightLabel(weight) {
  const map = { P0: '必答', P1: '加分', P2: '可选' }
  return map[weight] || ''
}

function handleToggle(kpId, index, event) {
  if (event.shiftKey) {
    const targetState = !isChecked(kpId)
    shiftRangeToggle(kpId, allIds.value, targetState)
  } else {
    setLastClicked(index)
    toggle(kpId)
  }
}

async function handleReset() {
  try {
    await ElMessageBox.confirm(
      '确定要重置所有自检勾选吗？',
      '重置确认',
      { confirmButtonText: '确定', cancelButtonText: '取消', type: 'info' }
    )
    resetAll()
  } catch {
    // Cancelled
  }
}
</script>

<style scoped>
.key-point-section {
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

/* ── Key Point Card ── */
.key-point-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.key-point-card {
  display: flex;
  align-items: flex-start;
  padding: 12px 16px;
  border-radius: var(--radius-md);
  background: var(--color-bg-card);
  border: 1px solid var(--color-border);
  border-left: 3px solid;
  transition: all 0.3s ease;
  gap: 12px;
}

.key-point-card.weight-p0 { border-left-color: var(--color-danger); }
.key-point-card.weight-p1 { border-left-color: var(--color-warning); }
.key-point-card.weight-p2 { border-left-color: var(--color-success); }

.key-point-card.checked {
  opacity: 0.6;
  background: var(--color-bg-page);
}

.key-point-card.checked .key-point-title {
  text-decoration: line-through;
  color: var(--color-text-secondary);
}

/* ── Checkbox ── */
.key-point-checkbox {
  flex-shrink: 0;
  width: 20px;
  height: 20px;
  border: 2px solid var(--color-border);
  border-radius: var(--radius-sm);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
  margin-top: 1px;
  background: var(--color-bg-card);
}

.key-point-checkbox:hover {
  border-color: var(--color-primary);
}

.key-point-checkbox.checked {
  background: var(--color-success);
  border-color: var(--color-success);
  color: #fff;
  transform: scale(1.15);
}

/* ── Key Point Body ── */
.key-point-body {
  flex: 1;
  min-width: 0;
}

.weight-tag {
  display: inline-block;
  padding: 1px 8px;
  border-radius: var(--radius-full);
  font-size: var(--font-caption-sm);
  font-weight: 600;
  margin-right: var(--spacing-sm);
}

.weight-tag.weight-p0 {
  background: #FEF2F2;
  color: var(--color-danger);
}

.weight-tag.weight-p1 {
  background: #FFFBEB;
  color: var(--color-warning);
}

.weight-tag.weight-p2 {
  background: #F0FDF4;
  color: var(--color-success);
}

.key-point-title {
  font-size: var(--font-body);
  color: var(--color-text-primary);
  line-height: 1.6;
}

.key-point-card.weight-p0 .key-point-title {
  font-weight: 600;
}

.key-point-brief {
  display: block;
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
  margin-top: 4px;
}

/* ── Reset Button ── */
.reset-btn {
  font-size: var(--font-caption);
}
</style>
