<template>
  <div class="code-block-wrapper" @mouseenter="showCopy = true" @mouseleave="showCopy = false">
    <button
      v-show="showCopy"
      class="copy-btn"
      :class="{ copied: isCopied }"
      @click="handleCopy"
    >
      <el-icon :size="14">
        <Check v-if="isCopied" />
        <CopyDocument v-else />
      </el-icon>
      <span>{{ isCopied ? '已复制' : '复制' }}</span>
    </button>
    <pre class="code-block"><code v-html="highlightedCode" /></pre>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import hljs from 'highlight.js'

const props = defineProps({
  code: {
    type: String,
    required: true
  },
  language: {
    type: String,
    default: ''
  }
})

const showCopy = ref(false)
const isCopied = ref(false)

const highlightedCode = computed(() => {
  const lang = props.language || ''
  if (lang && hljs.getLanguage(lang)) {
    try {
      return hljs.highlight(props.code, { language: lang, ignoreIllegals: true }).value
    } catch (__) {}
  }
  try {
    return hljs.highlightAuto(props.code).value
  } catch (__) {}
  // Fallback - escape HTML entities
  return props.code.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
})

async function handleCopy() {
  try {
    await navigator.clipboard.writeText(props.code)
    isCopied.value = true
    setTimeout(() => {
      isCopied.value = false
    }, 1500)
  } catch {
    // Fallback for older browsers
    const textarea = document.createElement('textarea')
    textarea.value = props.code
    textarea.style.position = 'fixed'
    textarea.style.opacity = '0'
    document.body.appendChild(textarea)
    textarea.select()
    document.execCommand('copy')
    document.body.removeChild(textarea)
    isCopied.value = true
    setTimeout(() => {
      isCopied.value = false
    }, 1500)
  }
}
</script>

<style scoped>
.code-block-wrapper {
  position: relative;
  margin: 12px 0;
}

.copy-btn {
  position: absolute;
  top: 8px;
  right: 8px;
  z-index: 10;
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: var(--radius-sm);
  background: rgba(255, 255, 255, 0.08);
  color: rgba(255, 255, 255, 0.7);
  font-size: var(--font-caption-sm);
  cursor: pointer;
  transition: all 0.2s ease;
  opacity: 0;
}

.code-block-wrapper:hover .copy-btn {
  opacity: 1;
}

.copy-btn:hover {
  background: rgba(255, 255, 255, 0.15);
  color: #fff;
}

.copy-btn.copied {
  background: var(--color-success);
  border-color: var(--color-success);
  color: #fff;
}

.code-block {
  margin: 0;
  padding: 16px;
  background: var(--code-bg);
  border-radius: var(--radius-md);
  overflow-x: auto;
  font-family: var(--font-family-code);
  font-size: var(--font-code);
  line-height: 1.6;
}

.code-block code {
  color: var(--code-text);
  background: transparent;
  padding: 0;
  font-size: inherit;
  font-family: inherit;
}
</style>
