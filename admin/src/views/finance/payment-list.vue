<template>
  <div class="table-page-container">
    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="paymentNo" label="支付单号" width="220" />
      <el-table-column prop="orderId" label="订单ID" width="80" />
      <el-table-column prop="userId" label="用户ID" width="80" />
      <el-table-column label="支付方式" width="100">
        <template #default="{ row }">{{ row.paymentMethod === 1 ? '支付宝' : '微信' }}</template>
      </el-table-column>
      <el-table-column label="类型" width="90">
        <template #default="{ row }">
          {{ { 1:'租金', 2:'押金', 3:'赔偿', 4:'退款' }[row.paymentType as number] || '其他' }}
        </template>
      </el-table-column>
      <el-table-column prop="amount" label="金额(元)" width="100" />
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : row.status === 2 ? 'info' : 'warning'">
            {{ row.status === 1 ? '已支付' : row.status === 2 ? '已退款' : '待支付' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="paidAt" label="支付时间" width="160" />
      <el-table-column label="操作" width="100">
        <template #default="{ row }">
          <el-button v-if="row.status === 1" size="small" type="warning" @click="handleRefund(row.id)">退款</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination class="mt-4" v-model:current-page="page" v-model:page-size="size" :total="total"
      layout="total, prev, pager, next" @current-change="loadData" />
  </div>
</template>

<script setup lang="ts">
import { getPaymentList, refundPayment } from '@/api/business'
import { ElMessage } from 'element-plus'
defineOptions({ name: 'PaymentList' })
const loading = ref(false)
const tableData = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
onMounted(() => loadData())
async function loadData() {
  loading.value = true
  try {
    const res = await getPaymentList({ page: page.value, size: size.value })
    tableData.value = res.records || []
    total.value = res.total || 0
  } finally { loading.value = false }
}
async function handleRefund(id: number) {
  await refundPayment(id)
  ElMessage.success('退款成功')
  loadData()
}
</script>
<style scoped>
.table-page-container { padding: 20px; }
.mt-4 { margin-top: 16px; }
</style>
