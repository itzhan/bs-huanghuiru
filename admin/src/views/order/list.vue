<template>
  <div class="table-page-container">
    <div class="search-bar">
      <el-form :inline="true" :model="searchForm">
        <el-form-item label="关键词">
          <el-input v-model="searchForm.keyword" placeholder="订单号/相机名" clearable />
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="searchForm.status" placeholder="全部" clearable>
            <el-option label="待付款" :value="0" />
            <el-option label="已付款" :value="1" />
            <el-option label="使用中" :value="2" />
            <el-option label="待归还" :value="3" />
            <el-option label="已完成" :value="4" />
            <el-option label="已取消" :value="5" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="loadData">搜索</el-button>
          <el-button @click="resetSearch">重置</el-button>
        </el-form-item>
      </el-form>
    </div>

    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="orderNo" label="订单号" width="160" />
      <el-table-column prop="cameraName" label="相机" min-width="140" />
      <el-table-column prop="userId" label="用户ID" width="80" />
      <el-table-column label="租赁日期" width="200">
        <template #default="{ row }">{{ row.startDate }} ~ {{ row.endDate }}</template>
      </el-table-column>
      <el-table-column prop="rentalDays" label="天数" width="60" />
      <el-table-column prop="rentalFee" label="租金" width="90" />
      <el-table-column prop="deposit" label="押金" width="90" />
      <el-table-column prop="totalAmount" label="合计" width="100" />
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="statusType(row.status)">{{ statusText(row.status) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button v-if="row.status === 0" size="small" type="warning" @click="changeStatus(row.id, 1)">确认付款</el-button>
          <el-button v-if="row.status === 1" size="small" type="primary" @click="changeStatus(row.id, 2)">确认取机</el-button>
          <el-button v-if="row.status === 2" size="small" @click="changeStatus(row.id, 3)">标记归还</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-pagination class="mt-4"
      v-model:current-page="page" v-model:page-size="size" :total="total"
      layout="total, sizes, prev, pager, next" :page-sizes="[10, 20, 50]"
      @current-change="loadData" @size-change="loadData"
    />
  </div>
</template>

<script setup lang="ts">
import { getOrderList, updateOrderStatus } from '@/api/business'
import { ElMessage } from 'element-plus'

defineOptions({ name: 'OrderList' })

const loading = ref(false)
const tableData = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
const searchForm = reactive({ keyword: '', status: null as number | null })

const statusMap: Record<number, string> = { 0:'待付款', 1:'已付款', 2:'使用中', 3:'待归还', 4:'已完成', 5:'已取消' }
const typeMap: Record<number, string> = { 0:'warning', 1:'primary', 2:'success', 3:'info', 4:'success', 5:'danger' }
function statusText(s: number) { return statusMap[s] || '未知' }
function statusType(s: number) { return (typeMap[s] || 'info') as any }

onMounted(() => loadData())

async function loadData() {
  loading.value = true
  try {
    const res = await getOrderList({ page: page.value, size: size.value, ...searchForm })
    tableData.value = res.records || []
    total.value = res.total || 0
  } finally { loading.value = false }
}

function resetSearch() {
  searchForm.keyword = ''
  searchForm.status = null
  loadData()
}

async function changeStatus(id: number, status: number) {
  await updateOrderStatus(id, status)
  ElMessage.success('状态更新成功')
  loadData()
}
</script>

<style scoped>
.table-page-container { padding: 20px; }
.search-bar { margin-bottom: 16px; }
.mt-4 { margin-top: 16px; }
</style>
