<template>
  <div class="markdown-renderer markdown-body" v-html="renderedHtml" />
</template>

<script setup>
import { computed } from 'vue'
import { renderMarkdown } from '../utils/markdown'

const props = defineProps({
  content: {
    type: String,
    default: ''
  }
})

const renderedHtml = computed(() => renderMarkdown(props.content))
</script>

<style scoped>
.markdown-renderer {
  line-height: 1.7;
}

.markdown-renderer :deep(pre) {
  position: relative;
  margin: 12px 0;
  border-radius: var(--radius-md);
  overflow-x: auto;
  background: var(--code-bg);
  padding: 16px;
}

.markdown-renderer :deep(pre code) {
  color: var(--code-text);
  font-family: var(--font-family-code);
  font-size: var(--font-code);
  line-height: 1.6;
  background: transparent;
  padding: 0;
}

.markdown-renderer :deep(img) {
  max-width: 100%;
  border-radius: var(--radius-md);
  cursor: pointer;
}
</style>
