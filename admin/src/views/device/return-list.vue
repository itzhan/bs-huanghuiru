<template>
  <div class="table-page-container">
    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="orderId" label="订单ID" width="80" />
      <el-table-column prop="maintainerId" label="维护员ID" width="90" />
      <el-table-column prop="appearanceCheck" label="外观检查" min-width="130" />
      <el-table-column prop="performanceCheck" label="功能检查" min-width="130" />
      <el-table-column prop="accessoryCheck" label="配件检查" min-width="110" />
      <el-table-column label="检查结果" width="90">
        <template #default="{ row }">
          <el-tag :type="row.checkResult === 1 ? 'success' : row.checkResult === 2 ? 'warning' : 'danger'">
            {{ row.checkResult === 1 ? '完好' : row.checkResult === 2 ? '轻微损坏' : '严重损坏' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="damageFee" label="损坏赔偿" width="90" />
      <el-table-column prop="returnTime" label="归还时间" width="160" />
    </el-table>
    <el-pagination class="mt-4" v-model:current-page="page" v-model:page-size="size" :total="total"
      layout="total, prev, pager, next" @current-change="loadData" />
  </div>
</template>

<script setup lang="ts">
import { getReturnList } from '@/api/business'
defineOptions({ name: 'ReturnManage' })
const loading = ref(false)
const tableData = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
onMounted(() => loadData())
async function loadData() {
  loading.value = true
  try {
    const res = await getReturnList({ page: page.value, size: size.value })
    tableData.value = res.records || []
    total.value = res.total || 0
  } finally { loading.value = false }
}
</script>
<style scoped>
.table-page-container { padding: 20px; }
.mt-4 { margin-top: 16px; }
</style>
