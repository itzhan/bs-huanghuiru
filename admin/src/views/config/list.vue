<template>
  <div class="table-page-container">
    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="configKey" label="配置键" width="180" />
      <el-table-column prop="configValue" label="配置值" width="200">
        <template #default="{ row }">
          <el-input v-if="row.editing" v-model="row.configValue" size="small" />
          <span v-else>{{ row.configValue }}</span>
        </template>
      </el-table-column>
      <el-table-column prop="configDesc" label="描述" min-width="200" />
      <el-table-column label="操作" width="120">
        <template #default="{ row }">
          <el-button v-if="!row.editing" size="small" @click="row.editing = true">编辑</el-button>
          <el-button v-else size="small" type="primary" @click="handleSave(row)">保存</el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup lang="ts">
import { getConfigList, updateConfig } from '@/api/business'
import { ElMessage } from 'element-plus'
defineOptions({ name: 'ConfigList' })
const loading = ref(false)
const tableData = ref<any[]>([])
onMounted(() => loadData())
async function loadData() {
  loading.value = true
  try {
    const list = await getConfigList()
    tableData.value = (list || []).map((item: any) => ({ ...item, editing: false }))
  } finally { loading.value = false }
}
async function handleSave(row: any) {
  await updateConfig(row.id, { configKey: row.configKey, configValue: row.configValue, configDesc: row.configDesc })
  row.editing = false
  ElMessage.success('保存成功')
}
</script>
<style scoped>
.table-page-container { padding: 20px; }
</style>
