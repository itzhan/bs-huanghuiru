<template>
  <div class="table-page-container">
    <div class="search-bar">
      <el-button type="success" @click="openDialog()">新增维护记录</el-button>
    </div>
    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="cameraId" label="相机ID" width="80" />
      <el-table-column label="维护类型" width="100">
        <template #default="{ row }">
          {{ typeMap[row.maintenanceType] || '未知' }}
        </template>
      </el-table-column>
      <el-table-column prop="maintenanceContent" label="维护内容" min-width="180" />
      <el-table-column prop="maintenanceCost" label="费用" width="80" />
      <el-table-column prop="maintenanceDate" label="维护日期" width="110" />
      <el-table-column prop="nextMaintenanceDate" label="下次维护" width="110" />
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'warning'">{{ row.status === 1 ? '已完成' : '进行中' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160" fixed="right">
        <template #default="{ row }">
          <div style="display: flex; align-items: center; gap: 8px;">
            <el-button size="small" @click="openDialog(row)">编辑</el-button>
            <el-popconfirm title="确定删除?" @confirm="handleDelete(row.id)">
              <template #reference><el-button size="small" type="danger">删除</el-button></template>
            </el-popconfirm>
          </div>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination class="mt-4" v-model:current-page="page" v-model:page-size="size" :total="total"
      layout="total, prev, pager, next" @current-change="loadData" />

    <el-dialog v-model="dialogVisible" :title="editId ? '编辑' : '新增'" width="500px">
      <el-form :model="form" label-width="90px">
        <el-form-item label="相机ID"><el-input-number v-model="form.cameraId" :min="1" /></el-form-item>
        <el-form-item label="类型">
          <el-select v-model="form.maintenanceType">
            <el-option label="日常保养" :value="1" />
            <el-option label="故障维修" :value="2" />
            <el-option label="部件更换" :value="3" />
            <el-option label="深度维护" :value="4" />
          </el-select>
        </el-form-item>
        <el-form-item label="内容"><el-input v-model="form.maintenanceContent" type="textarea" /></el-form-item>
        <el-form-item label="费用"><el-input-number v-model="form.maintenanceCost" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="维护日期"><el-date-picker v-model="form.maintenanceDate" type="date" value-format="YYYY-MM-DD" /></el-form-item>
        <el-form-item label="状态">
          <el-select v-model="form.status">
            <el-option label="进行中" :value="0" />
            <el-option label="已完成" :value="1" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getMaintenanceList, createMaintenance, updateMaintenance, deleteMaintenance } from '@/api/business'
import { ElMessage } from 'element-plus'
defineOptions({ name: 'MaintenanceManage' })

const typeMap: Record<number, string> = { 1:'日常保养', 2:'故障维修', 3:'部件更换', 4:'深度维护' }
const loading = ref(false)
const tableData = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
const dialogVisible = ref(false)
const editId = ref<number | null>(null)
const form = reactive({ cameraId: 1, maintenanceType: 1, maintenanceContent: '', maintenanceCost: 0, maintenanceDate: '', status: 0 })

onMounted(() => loadData())

async function loadData() {
  loading.value = true
  try {
    const res = await getMaintenanceList({ page: page.value, size: size.value })
    tableData.value = res.records || []
    total.value = res.total || 0
  } finally { loading.value = false }
}

function openDialog(row?: any) {
  if (row) { editId.value = row.id; Object.assign(form, row) }
  else { editId.value = null; Object.assign(form, { cameraId:1, maintenanceType:1, maintenanceContent:'', maintenanceCost:0, maintenanceDate:'', status:0 }) }
  dialogVisible.value = true
}

async function handleSubmit() {
  if (editId.value) { await updateMaintenance(editId.value, form); ElMessage.success('更新成功') }
  else { await createMaintenance(form); ElMessage.success('创建成功') }
  dialogVisible.value = false; loadData()
}

async function handleDelete(id: number) {
  await deleteMaintenance(id); ElMessage.success('删除成功'); loadData()
}
</script>
<style scoped>
.table-page-container { padding: 20px; }
.search-bar { margin-bottom: 16px; }
.mt-4 { margin-top: 16px; }
</style>
