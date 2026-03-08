<template>
  <div>
    <!-- Hero Banner -->
    <div class="hero" :style="{ backgroundImage: `url(${heroImg})` }">
      <div class="hero-content">
        <h1>用镜头捕捉光影之美</h1>
        <p>专业摄影器材租赁平台，从入门拍立得到顶级哈苏，满足你的每一次创作灵感</p>
        <a-button type="primary" size="large" shape="round" @click="$router.push('/cameras')"
          style="height:48px;padding:0 36px;font-size:16px">
          浏览器材 →
        </a-button>
      </div>
    </div>

    <!-- 热门分类 -->
    <section class="section" style="background:var(--color-bg-warm)">
      <div class="container">
        <h2 class="section-title">选择你的拍摄伙伴</h2>
        <p class="section-subtitle">从六大品类中找到最适合你的摄影器材</p>
        <div class="grid-3">
          <div v-for="cat in categories" :key="cat.id" class="category-card"
               @click="$router.push({ path: '/cameras', query: { categoryId: cat.id } })">
            <div class="cat-icon">{{ catIcons[cat.id] || '📷' }}</div>
            <h3>{{ cat.name }}</h3>
            <p>{{ cat.description }}</p>
          </div>
        </div>
      </div>
    </section>

    <!-- 热门推荐 -->
    <section class="section">
      <div class="container">
        <h2 class="section-title">热门推荐</h2>
        <p class="section-subtitle">大家都在租的器材，品质保证</p>
        <div class="grid-4">
          <div v-for="cam in hotCameras" :key="cam.id" class="camera-card"
               @click="$router.push(`/cameras/${cam.id}`)">
            <div class="card-image" :style="{ background: camColors[cam.id % 5] }">
              <div class="card-image-text">{{ cam.brand }}</div>
            </div>
            <div class="card-body">
              <div class="card-title">{{ cam.name }}</div>
              <div class="card-meta">{{ cam.brand }} · {{ cam.model }}</div>
              <div class="card-price">¥{{ cam.dailyPrice }}<span>/天</span></div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 平台优势 -->
    <section class="section" style="background:var(--color-bg-warm)">
      <div class="container">
        <h2 class="section-title">为什么选择光影租赁</h2>
        <p class="section-subtitle">专注品质，用心服务每一位摄影爱好者</p>
        <div class="grid-4">
          <div class="advantage-card" v-for="adv in advantages" :key="adv.icon">
            <div class="adv-icon">{{ adv.icon }}</div>
            <h3>{{ adv.title }}</h3>
            <p>{{ adv.desc }}</p>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { getCameras, getCategories } from '@/api'

const heroImg = 'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?w=1600&q=80'
const categories = ref<any[]>([])
const hotCameras = ref<any[]>([])

const catIcons: Record<number, string> = { 1:'📸', 2:'🎞️', 3:'🖼️', 4:'🏄', 5:'🔭', 6:'🎬' }
const camColors = ['#e8d5c4', '#c4d5e8', '#d5e8c4', '#e8c4d5', '#d5c4e8']
const advantages = [
  { icon: '✅', title: '正品保障', desc: '全部器材均为行货正品，定期维护保养' },
  { icon: '🚚', title: '同城配送', desc: '支持门店自提和同城配送两种方式' },
  { icon: '💰', title: '灵活计价', desc: '日租/周租/月租灵活选择，长租更优惠' },
  { icon: '🛡️', title: '安心押金', desc: '归还验收通过后3天内退还全部押金' }
]

onMounted(async () => {
  try { categories.value = await getCategories() } catch {}
  try {
    const res: any = await getCameras({ page: 1, size: 8 })
    hotCameras.value = res?.records || []
  } catch {}
})
</script>

<style scoped>
.category-card {
  background: var(--color-card); border-radius: var(--radius); padding: 32px 24px;
  text-align: center; cursor: pointer; transition: var(--transition);
  box-shadow: 0 2px 12px var(--color-shadow);
}
.category-card:hover { transform: translateY(-4px); box-shadow: 0 8px 24px rgba(139,109,75,0.14); }
.cat-icon { font-size: 40px; margin-bottom: 12px; }
.category-card h3 { font-size: 18px; font-weight: 600; margin-bottom: 8px; color: var(--color-text); }
.category-card p { font-size: 14px; color: var(--color-text-secondary); }

.card-image { display: flex; align-items: center; justify-content: center; height: 220px; }
.card-image-text { font-size: 28px; font-weight: 700; color: rgba(255,255,255,0.6); letter-spacing: 2px; }

.advantage-card {
  text-align: center; padding: 28px 16px;
  background: var(--color-card); border-radius: var(--radius);
  box-shadow: 0 2px 12px var(--color-shadow);
}
.adv-icon { font-size: 36px; margin-bottom: 12px; }
.advantage-card h3 { font-size: 16px; font-weight: 600; margin-bottom: 8px; }
.advantage-card p { font-size: 14px; color: var(--color-text-secondary); }
</style>
