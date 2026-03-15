<template>
  <div class="table-page-container">
    <div class="search-bar">
      <el-input v-model="keyword" placeholder="搜索用户名/姓名/邮箱" style="width:240px" clearable @clear="loadData" @keyup.enter="loadData" />
      <el-select v-model="roleFilter" placeholder="角色" style="width:140px;margin-left:12px" clearable @change="loadData">
        <el-option label="管理员" value="ADMIN" />
        <el-option label="维护员" value="MAINTAINER" />
        <el-option label="普通用户" value="USER" />
      </el-select>
      <el-button type="primary" style="margin-left:12px" @click="loadData">搜索</el-button>
    </div>

    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="username" label="用户名" width="120" />
      <el-table-column prop="realName" label="姓名" width="100" />
      <el-table-column prop="email" label="邮箱" min-width="180" />
      <el-table-column prop="phone" label="手机号" width="130" />
      <el-table-column label="角色" width="100">
        <template #default="{ row }">
          <el-tag :type="roleTagType[row.role]">{{ roleMap[row.role] || row.role }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'">{{ row.status === 1 ? '正常' : '禁用' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="createTime" label="注册时间" width="170" />
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <div style="display: flex; align-items: center; gap: 8px;">
            <el-button size="small" @click="openEdit(row)">编辑</el-button>
            <el-button size="small" :type="row.status === 1 ? 'warning' : 'success'"
              @click="toggleStatus(row)">{{ row.status === 1 ? '禁用' : '启用' }}</el-button>
            <el-popconfirm title="确定删除该用户?" @confirm="handleDelete(row.id)">
              <template #reference><el-button size="small" type="danger">删除</el-button></template>
            </el-popconfirm>
          </div>
        </template>
      </el-table-column>
    </el-table>

    <el-pagination class="mt-4" v-model:current-page="page" v-model:page-size="size" :total="total"
      layout="total, prev, pager, next" @current-change="loadData" />

    <!-- 编辑弹窗 -->
    <el-dialog v-model="dialogVisible" title="编辑用户" width="480px">
      <el-form :model="form" label-width="80px">
        <el-form-item label="用户名"><el-input v-model="form.username" disabled /></el-form-item>
        <el-form-item label="姓名"><el-input v-model="form.realName" /></el-form-item>
        <el-form-item label="邮箱"><el-input v-model="form.email" /></el-form-item>
        <el-form-item label="手机号"><el-input v-model="form.phone" /></el-form-item>
        <el-form-item label="角色">
          <el-select v-model="form.role">
            <el-option label="管理员" value="ADMIN" />
            <el-option label="维护员" value="MAINTAINER" />
            <el-option label="普通用户" value="USER" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleUpdate">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getUserList, updateUser, deleteUser, updateUserStatus } from '@/api/business'
import { ElMessage } from 'element-plus'
defineOptions({ name: 'UserManage' })

const roleMap: Record<string, string> = { ADMIN: '管理员', MAINTAINER: '维护员', USER: '普通用户' }
const roleTagType: Record<string, string> = { ADMIN: 'danger', MAINTAINER: 'warning', USER: '' }

const loading = ref(false)
const tableData = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
const keyword = ref('')
const roleFilter = ref('')
const dialogVisible = ref(false)
const editId = ref<number | null>(null)
const form = reactive({ username: '', realName: '', email: '', phone: '', role: '' })

onMounted(() => loadData())

async function loadData() {
  loading.value = true
  try {
    const params: any = { page: page.value, size: size.value }
    if (keyword.value) params.keyword = keyword.value
    if (roleFilter.value) params.role = roleFilter.value
    const res: any = await getUserList(params)
    tableData.value = res?.records || []
    total.value = res?.total || 0
  } finally { loading.value = false }
}

function openEdit(row: any) {
  editId.value = row.id
  Object.assign(form, { username: row.username, realName: row.realName, email: row.email, phone: row.phone, role: row.role })
  dialogVisible.value = true
}

async function handleUpdate() {
  if (!editId.value) return
  await updateUser(editId.value, { realName: form.realName, email: form.email, phone: form.phone, role: form.role })
  ElMessage.success('更新成功')
  dialogVisible.value = false
  loadData()
}

async function toggleStatus(row: any) {
  const newStatus = row.status === 1 ? 0 : 1
  await updateUserStatus(row.id, newStatus)
  ElMessage.success(newStatus === 1 ? '已启用' : '已禁用')
  loadData()
}

async function handleDelete(id: number) {
  await deleteUser(id)
  ElMessage.success('删除成功')
  loadData()
}
</script>

<style scoped>
.table-page-container { padding: 20px; }
.search-bar { margin-bottom: 16px; display: flex; align-items: center; }
.mt-4 { margin-top: 16px; }
</style>
