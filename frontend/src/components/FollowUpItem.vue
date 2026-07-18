<template>
  <div style="margin:8px 0;padding:10px;border:1px solid #ddd;background:#fff;">
    <div style="font-weight:bold;margin-bottom:6px;">
      {{ item.question }}
      <span style="font-size:12px;color:#999;"> [{{ item.difficulty }}]</span>
    </div>
    <div v-if="item.triggerContext" style="font-size:12px;color:#666;margin-bottom:4px;">
      📌 {{ item.triggerContext }}
    </div>
    <div v-if="item.hint" style="font-size:12px;color:#b45309;background:#fffbeb;padding:6px;margin-bottom:4px;">
      💡 {{ item.hint }}
    </div>
    <div style="margin-top:6px;padding:8px;background:#f9fafb;border-left:3px solid #3b82f6;font-size:14px;line-height:1.7;">
      <div style="font-size:12px;color:#6b7280;margin-bottom:4px;">📝 参考回答：</div>
      <div v-html="renderedAnswer"></div>
    </div>
    <div v-if="item.children && item.children.length > 0" style="margin:8px 0 0 20px;padding-left:10px;border-left:2px solid #3b82f6;">
      <FollowUpItem v-for="child in item.children" :key="child.id" :item="child" :depth="depth + 1" />
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { renderMarkdown } from '../utils/markdown'

defineOptions({ name: 'FollowUpItem' })

const props = defineProps({
  item: { type: Object, required: true },
  depth: { type: Number, default: 0 }
})

const renderedAnswer = computed(() => {
  if (!props.item.referenceAnswer) return '<span style="color:#999;">无参考回答</span>'
  try {
    return renderMarkdown(props.item.referenceAnswer)
  } catch {
    return props.item.referenceAnswer
  }
})
</script>
