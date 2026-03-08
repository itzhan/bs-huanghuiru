<template>
  <div class="table-page-container">
    <div class="search-bar">
      <el-form :inline="true" :model="searchForm">
        <el-form-item label="关键词">
          <el-input v-model="searchForm.keyword" placeholder="名称/品牌/型号" clearable @clear="loadData" />
        </el-form-item>
        <el-form-item label="分类">
          <el-select v-model="searchForm.categoryId" placeholder="全部" clearable>
            <el-option v-for="c in categories" :key="c.id" :label="c.name" :value="c.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="searchForm.status" placeholder="全部" clearable>
            <el-option label="上架" :value="1" />
            <el-option label="下架" :value="0" />
            <el-option label="维修中" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="loadData">搜索</el-button>
          <el-button @click="resetSearch">重置</el-button>
          <el-button type="success" @click="openDialog()">新增相机</el-button>
        </el-form-item>
      </el-form>
    </div>

    <el-table :data="tableData" stripe v-loading="loading">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="name" label="名称" min-width="160" />
      <el-table-column prop="brand" label="品牌" width="100" />
      <el-table-column prop="model" label="型号" width="120" />
      <el-table-column prop="dailyPrice" label="日租金(元)" width="100" />
      <el-table-column prop="deposit" label="押金(元)" width="100" />
      <el-table-column prop="availableStock" label="可用库存" width="90" />
      <el-table-column prop="totalStock" label="总库存" width="80" />
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : row.status === 2 ? 'warning' : 'danger'">
            {{ row.status === 1 ? '上架' : row.status === 2 ? '维修中' : '下架' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160" fixed="right">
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

    <el-pagination
      class="mt-4"
      v-model:current-page="page"
      v-model:page-size="size"
      :total="total"
      layout="total, sizes, prev, pager, next"
      :page-sizes="[10, 20, 50]"
      @current-change="loadData"
      @size-change="loadData"
    />

    <!-- 新增/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="editId ? '编辑相机' : '新增相机'" width="600px">
      <el-form :model="form" label-width="100px">
        <el-form-item label="名称"><el-input v-model="form.name" /></el-form-item>
        <el-form-item label="品牌"><el-input v-model="form.brand" /></el-form-item>
        <el-form-item label="型号"><el-input v-model="form.model" /></el-form-item>
        <el-form-item label="分类">
          <el-select v-model="form.categoryId">
            <el-option v-for="c in categories" :key="c.id" :label="c.name" :value="c.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="像素"><el-input v-model="form.pixels" /></el-form-item>
        <el-form-item label="镜头"><el-input v-model="form.lensModel" /></el-form-item>
        <el-form-item label="日租金"><el-input-number v-model="form.dailyPrice" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="周租金"><el-input-number v-model="form.weeklyPrice" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="月租金"><el-input-number v-model="form.monthlyPrice" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="押金"><el-input-number v-model="form.deposit" :min="0" :precision="2" /></el-form-item>
        <el-form-item label="总库存"><el-input-number v-model="form.totalStock" :min="1" /></el-form-item>
        <el-form-item label="位置"><el-input v-model="form.location" /></el-form-item>
        <el-form-item label="描述"><el-input v-model="form.description" type="textarea" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitLoading">确认</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getCameraList, createCamera, updateCamera, deleteCamera, getCategoryList } from '@/api/business'
import { ElMessage } from 'element-plus'

defineOptions({ name: 'CameraList' })

const loading = ref(false)
const submitLoading = ref(false)
const tableData = ref<any[]>([])
const categories = ref<any[]>([])
const page = ref(1)
const size = ref(10)
const total = ref(0)
const dialogVisible = ref(false)
const editId = ref<number | null>(null)

const searchForm = reactive({ keyword: '', categoryId: null as number | null, status: null as number | null })
const form = reactive({
  name: '', brand: '', model: '', categoryId: null as number | null,
  pixels: '', lensModel: '', dailyPrice: 0, weeklyPrice: 0, monthlyPrice: 0,
  deposit: 0, totalStock: 1, location: '', description: ''
})

onMounted(() => {
  loadData()
  loadCategories()
})

async function loadCategories() {
  try { categories.value = await getCategoryList() } catch (e) { /* ignore */ }
}

async function loadData() {
  loading.value = true
  try {
    const res = await getCameraList({ page: page.value, size: size.value, ...searchForm })
    tableData.value = res.records || []
    total.value = res.total || 0
  } finally { loading.value = false }
}

function resetSearch() {
  searchForm.keyword = ''
  searchForm.categoryId = null
  searchForm.status = null
  loadData()
}

function openDialog(row?: any) {
  if (row) {
    editId.value = row.id
    Object.assign(form, row)
  } else {
    editId.value = null
    Object.assign(form, { name:'', brand:'', model:'', categoryId:null, pixels:'', lensModel:'',
      dailyPrice:0, weeklyPrice:0, monthlyPrice:0, deposit:0, totalStock:1, location:'', description:'' })
  }
  dialogVisible.value = true
}

async function handleSubmit() {
  submitLoading.value = true
  try {
    if (editId.value) {
      await updateCamera(editId.value, form)
      ElMessage.success('更新成功')
    } else {
      await createCamera(form)
      ElMessage.success('创建成功')
    }
    dialogVisible.value = false
    loadData()
  } finally { submitLoading.value = false }
}

async function handleDelete(id: number) {
  await deleteCamera(id)
  ElMessage.success('删除成功')
  loadData()
}
</script>

<style scoped>
.table-page-container { padding: 20px; }
.search-bar { margin-bottom: 16px; }
.mt-4 { margin-top: 16px; }
</style>
