<template>
  <div class="table-page-container">
    <div class="search-bar">
      <el-button type="success" @click="openDialog()">新增分类</el-button>
    </div>
    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="name" label="分类名称" />
      <el-table-column prop="description" label="描述" />
      <el-table-column prop="sortOrder" label="排序" width="80" />
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button size="small" @click="openDialog(row)">编辑</el-button>
          <el-popconfirm title="确定删除?" @confirm="handleDelete(row.id)">
            <template #reference>
              <el-button size="small" type="danger">删除</el-button>
            </template>
          </el-popconfirm>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="editId ? '编辑分类' : '新增分类'" width="400px">
      <el-form :model="form" label-width="80px">
        <el-form-item label="名称"><el-input v-model="form.name" /></el-form-item>
        <el-form-item label="描述"><el-input v-model="form.description" type="textarea" /></el-form-item>
        <el-form-item label="排序"><el-input-number v-model="form.sortOrder" :min="0" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getCategoryList, createCategory, updateCategory, deleteCategory } from '@/api/business'
import { ElMessage } from 'element-plus'

defineOptions({ name: 'CameraCategory' })

const loading = ref(false)
const tableData = ref<any[]>([])
const dialogVisible = ref(false)
const editId = ref<number | null>(null)
const form = reactive({ name: '', description: '', sortOrder: 0 })

onMounted(() => loadData())

async function loadData() {
  loading.value = true
  try { tableData.value = await getCategoryList() } finally { loading.value = false }
}

function openDialog(row?: any) {
  if (row) {
    editId.value = row.id
    Object.assign(form, row)
  } else {
    editId.value = null
    Object.assign(form, { name: '', description: '', sortOrder: 0 })
  }
  dialogVisible.value = true
}

async function handleSubmit() {
  if (editId.value) {
    await updateCategory(editId.value, form)
    ElMessage.success('更新成功')
  } else {
    await createCategory(form)
    ElMessage.success('创建成功')
  }
  dialogVisible.value = false
  loadData()
}

async function handleDelete(id: number) {
  await deleteCategory(id)
  ElMessage.success('删除成功')
  loadData()
}
</script>

<style scoped>
.table-page-container { padding: 20px; }
.search-bar { margin-bottom: 16px; }
</style>
