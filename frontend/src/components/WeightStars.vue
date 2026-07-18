<template>
  <span class="weight-stars" :class="{ interactive }">
    <template v-if="interactive">
      <span
        v-for="i in 5"
        :key="i"
        class="star interactive-star"
        :class="{ filled: i <= modelValue }"
        @click="$emit('update:modelValue', i)"
        @mouseenter="hoverValue = i"
        @mouseleave="hoverValue = 0"
      >
        <el-icon :size="size === 'small' ? 14 : 16">
          <StarFilled v-if="i <= (hoverValue || modelValue)" />
          <Star v-else />
        </el-icon>
      </span>
    </template>
    <template v-else>
      <span
        v-for="i in 5"
        :key="i"
        class="star"
        :class="{ filled: i <= value }"
      >
        <el-icon :size="size === 'small' ? 14 : 16">
          <StarFilled v-if="i <= value" />
          <Star v-else />
        </el-icon>
      </span>
    </template>
  </span>
</template>

<script setup>
import { ref } from 'vue'

defineProps({
  value: {
    type: Number,
    default: 0
  },
  modelValue: {
    type: Number,
    default: 0
  },
  size: {
    type: String,
    default: 'default' // 'small' | 'default'
  },
  interactive: {
    type: Boolean,
    default: false
  }
})

defineEmits(['update:modelValue'])

const hoverValue = ref(0)
</script>

<style scoped>
.weight-stars {
  display: inline-flex;
  align-items: center;
  gap: 2px;
}

.star {
  color: var(--color-text-placeholder);
  transition: color 0.15s ease;
}

.star.filled {
  color: var(--color-warning);
}

.star :deep(.el-icon) {
  vertical-align: middle;
}

.interactive-star {
  cursor: pointer;
}

.interactive-star:hover {
  transform: scale(1.2);
}
</style>
