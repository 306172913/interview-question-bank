<template>
  <div class="not-found-page">
    <el-result
      icon="warning"
      title="404"
      sub-title="页面不存在或已删除"
    >
      <template #extra>
        <el-button type="primary" @click="$router.push('/problems')">
          返回题库
        </el-button>
      </template>
    </el-result>
  </div>
</template>

<style scoped>
.not-found-page {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
}
</style>
