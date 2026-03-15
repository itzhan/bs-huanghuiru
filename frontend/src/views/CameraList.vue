<template>
  <div class="container" style="padding-top:32px;padding-bottom:64px">
    <h2 class="section-title" style="text-align:left">相机列表</h2>
    <!-- 筛选 -->
    <div class="filter-bar">
      <a-input-search v-model:value="keyword" placeholder="搜索相机名称/品牌/型号" style="width:280px"
        @search="loadData" allow-clear />
      <a-select v-model:value="categoryId" placeholder="全部分类" allowClear style="width:160px" @change="loadData">
        <a-select-option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</a-select-option>
      </a-select>
      <a-select v-model:value="brand" placeholder="全部品牌" allowClear style="width:140px" @change="loadData">
        <a-select-option v-for="b in brands" :key="b" :value="b">{{ b }}</a-select-option>
      </a-select>
    </div>
    <!-- 列表 -->
    <a-spin :spinning="loading">
      <div class="grid-4" v-if="cameras.length">
        <div v-for="cam in cameras" :key="cam.id" class="camera-card" @click="$router.push(`/cameras/${cam.id}`)">
          <div class="card-image">
            <img v-if="cam.coverImage" :src="cam.coverImage" :alt="cam.name"
                 @error="(e: any) => e.target.style.display='none'" />
            <div v-else class="card-image-text">{{ cam.brand }}</div>
          </div>
          <div class="card-body">
            <div class="card-title">{{ cam.name }}</div>
            <div class="card-meta">{{ cam.brand }} · {{ cam.model }} · 库存: {{ cam.availableStock }}</div>
            <div class="card-price">¥{{ cam.dailyPrice }}<span>/天</span></div>
          </div>
        </div>
      </div>
      <a-empty v-else description="暂无相机" style="padding:80px 0" />
    </a-spin>
    <div style="text-align:center;margin-top:24px">
      <a-pagination v-model:current="page" :total="total" :pageSize="size" @change="loadData" show-size-changer
        :pageSizeOptions="['8','12','20']" @showSizeChange="(_:any,s:number) => { size=s; loadData() }" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getCameras, getCategories, getBrands } from '@/api'

const route = useRoute()
const cameras = ref<any[]>([])
const categories = ref<any[]>([])
const brands = ref<string[]>([])
const loading = ref(false)
const keyword = ref('')
const categoryId = ref<number | undefined>(route.query.categoryId ? Number(route.query.categoryId) : undefined)
const brand = ref<string | undefined>()
const page = ref(1)
const size = ref(8)
const total = ref(0)
const colors = ['#e8d5c4', '#c4d5e8', '#d5e8c4', '#e8c4d5', '#d5c4e8']

onMounted(async () => {
  try { categories.value = await getCategories() } catch {}
  try { brands.value = await getBrands() } catch {}
  loadData()
})

async function loadData() {
  loading.value = true
  try {
    const res: any = await getCameras({
      page: page.value, size: size.value, keyword: keyword.value || undefined,
      categoryId: categoryId.value, brand: brand.value
    })
    cameras.value = res?.records || []
    total.value = res?.total || 0
  } finally { loading.value = false }
}
</script>

<style scoped>
.filter-bar { display: flex; gap: 12px; margin-bottom: 24px; flex-wrap: wrap; }
.card-image { display: flex; align-items: center; justify-content: center; height: 220px; overflow: hidden; border-radius: var(--radius) var(--radius) 0 0; background: #f0ebe4; }
.card-image img { width: 100%; height: 100%; object-fit: cover; }
.card-image-text { font-size: 28px; font-weight: 700; color: rgba(139,109,75,0.3); letter-spacing: 2px; }
</style>
