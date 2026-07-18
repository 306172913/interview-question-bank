<template>
  <span
    class="tag-badge"
    :class="{ 'tag-clickable': clickable }"
    @click="clickable && $emit('click')"
  >
    <span class="tag-dot" :style="{ backgroundColor: color }"></span>
    <span class="tag-text">{{ name }}</span>
  </span>
</template>

<script setup>
defineProps({
  name: { type: String, required: true },
  color: { type: String, default: '#3B82F6' },
  clickable: { type: Boolean, default: false }
})

defineEmits(['click'])
</script>

<style scoped>
.tag-badge {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 3px 10px;
  border-radius: var(--radius-full);
  background: var(--color-bg-hover);
  font-size: var(--font-caption-sm);
  font-weight: 500;
  color: var(--color-text-regular);
  line-height: 1.6;
  transition: background 0.15s;
  white-space: nowrap;
  user-select: none;
}

.tag-clickable {
  cursor: pointer;
}

.tag-clickable:hover {
  background: var(--color-border);
}

.tag-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  flex-shrink: 0;
}

.tag-text {
  flex-shrink: 0;
}
</style>
