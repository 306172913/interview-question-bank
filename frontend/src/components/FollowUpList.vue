<template>
  <div v-if="followUps && followUps.length > 0" class="follow-up-section">
    <h2 class="section-title" id="follow-ups">
      💬 面试官追问
      <span class="section-count">（{{ totalCount }} 条）</span>
    </h2>

    <div class="follow-up-list">
      <FollowUpItem
        v-for="item in followUps"
        :key="item.id"
        :item="item"
        :depth="0"
      />
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  followUps: { type: Array, default: () => [] }
})

function countAll(list) {
  let count = 0
  if (!list) return count
  for (const item of list) {
    count++
    if (item.children && item.children.length > 0) {
      count += countAll(item.children)
    }
  }
  return count
}

const totalCount = computed(() => countAll(props.followUps))
</script>

<style scoped>
.follow-up-section {
  margin: var(--spacing-xl) 0;
}

.section-title {
  font-size: var(--font-h2);
  font-weight: 600;
  color: var(--color-text-primary);
  margin: 0 0 var(--spacing-md) 0;
}

.section-count {
  font-size: var(--font-body-sm);
  font-weight: 400;
  color: var(--color-text-secondary);
}

.follow-up-list {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
</style>
