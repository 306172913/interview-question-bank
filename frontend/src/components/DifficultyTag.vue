<template>
  <el-tag
    :size="size"
    :class="['difficulty-tag', `difficulty-${difficulty}`]"
    disable-transitions
  >
    <slot>{{ label }}</slot>
  </el-tag>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  difficulty: {
    type: String,
    required: true,
    validator: (v) => ['Easy', 'Medium', 'Hard'].includes(v)
  },
  size: {
    type: String,
    default: 'default'
  }
})

const label = computed(() => ({
  Easy: '简单',
  Medium: '中等',
  Hard: '困难'
}[props.difficulty] || props.difficulty))
</script>

<style scoped>
.difficulty-tag {
  border-radius: 6px;
  padding: 2px 10px;
  font-size: 12px;
  font-weight: 500;
  border: none;
}

.difficulty-Easy {
  background: #ECFDF5;
  color: #059669;
}

.difficulty-Medium {
  background: #FEF3C7;
  color: #D97706;
}

.difficulty-Hard {
  background: #FEE2E2;
  color: #DC2626;
}
</style>
