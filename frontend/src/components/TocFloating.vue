<template>
  <div v-if="visible" class="toc-floating">
    <el-affix :offset="80">
      <div class="toc-card">
        <div class="toc-header">
          <el-icon :size="14"><List /></el-icon>
          <span>目录</span>
        </div>
        <div class="toc-list">
          <a
            v-for="item in tocItems"
            :key="item.id"
            class="toc-item"
            :class="{
              active: activeId === item.id,
              'is-child': item.level > 1
            }"
            :style="{ paddingLeft: `${8 + (item.level - 1) * 16}px` }"
            :href="`#${item.id}`"
            @click.prevent="scrollTo(item.id)"
          >
            <span class="toc-dot" :class="{ active: activeId === item.id }" />
            <span class="toc-text">{{ item.label }}</span>
          </a>
        </div>
      </div>
    </el-affix>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, computed } from 'vue'

const props = defineProps({
  items: {
    type: Array,
    default: () => []
  },
  hasSolutions: {
    type: Boolean,
    default: false
  }
})

const visible = ref(false)
const activeId = ref('')
let observer = null

const tocItems = computed(() => props.items)

function checkWidth() {
  visible.value = window.innerWidth >= 1366
}

function scrollTo(id) {
  const el = document.getElementById(id)
  if (el) {
    el.scrollIntoView({ behavior: 'smooth', block: 'start' })
  }
}

function setupObserver() {
  if (observer) observer.disconnect()

  const targets = tocItems.value
    .map(item => document.getElementById(item.id))
    .filter(Boolean)

  if (targets.length === 0) return

  observer = new IntersectionObserver(
    (entries) => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          activeId.value = entry.target.id
        }
      }
    },
    {
      rootMargin: '-80px 0px -60% 0px',
      threshold: 0
    }
  )

  targets.forEach(el => observer.observe(el))
}

onMounted(() => {
  checkWidth()
  window.addEventListener('resize', checkWidth)
  // Delay to ensure DOM is ready
  setTimeout(setupObserver, 500)
})

onUnmounted(() => {
  window.removeEventListener('resize', checkWidth)
  if (observer) observer.disconnect()
})
</script>

<style scoped>
.toc-floating {
  position: fixed;
  right: max(24px, calc((100vw - 860px) / 2 - 224px));
  top: 0;
  z-index: 900;
  width: 200px;
}

.toc-card {
  background: var(--color-bg-card);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  padding: 12px;
  max-height: calc(100vh - 120px);
  overflow-y: auto;
}

.toc-header {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: var(--font-caption);
  color: var(--color-text-secondary);
  font-weight: 600;
  padding-bottom: 8px;
  border-bottom: 1px solid var(--color-border-light);
  margin-bottom: 8px;
}

/* ── TOC Items ── */
.toc-list {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.toc-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 8px;
  border-radius: var(--radius-sm);
  font-size: var(--font-caption-sm);
  color: var(--color-text-secondary);
  text-decoration: none;
  transition: all 0.15s ease;
  cursor: pointer;
}

.toc-item:hover {
  color: var(--color-primary);
  background: var(--color-primary-lighter);
}

.toc-item.active {
  color: var(--color-primary);
  font-weight: 600;
}

.toc-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--color-text-placeholder);
  flex-shrink: 0;
  transition: all 0.15s ease;
}

.toc-dot.active {
  background: var(--color-primary);
  transform: scale(1.5);
}

.toc-text {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>
