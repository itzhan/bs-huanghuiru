<template>
  <div class="container detail-page" v-if="camera">
    <a-breadcrumb style="margin-bottom:24px">
      <a-breadcrumb-item><router-link to="/">首页</router-link></a-breadcrumb-item>
      <a-breadcrumb-item><router-link to="/cameras">相机列表</router-link></a-breadcrumb-item>
      <a-breadcrumb-item>{{ camera.name }}</a-breadcrumb-item>
    </a-breadcrumb>

    <div class="detail-grid">
      <!-- 左：图片 -->
      <div class="detail-image">
        <img v-if="camera.coverImage" :src="camera.coverImage" :alt="camera.name"
             @error="(e: any) => e.target.style.display='none'" />
        <div v-else class="image-text">{{ camera.brand }}<br/>{{ camera.model }}</div>
      </div>
      <!-- 右：信息 -->
      <div class="detail-info">
        <h1>{{ camera.name }}</h1>
        <a-tag color="green">{{ camera.availableStock > 0 ? '可租赁' : '暂无库存' }}</a-tag>
        <div class="info-row"><span>品牌</span><b>{{ camera.brand }}</b></div>
        <div class="info-row"><span>型号</span><b>{{ camera.model }}</b></div>
        <div class="info-row" v-if="camera.pixels"><span>像素</span><b>{{ camera.pixels }}</b></div>
        <div class="info-row" v-if="camera.lensModel"><span>镜头</span><b>{{ camera.lensModel }}</b></div>
        <div class="info-row" v-if="camera.storageCapacity"><span>存储</span><b>{{ camera.storageCapacity }}</b></div>
        <div class="info-row"><span>使用年限</span><b>{{ camera.usageYears }}年</b></div>
        <div class="price-box">
          <div class="price-item"><span>日租</span><b>¥{{ camera.dailyPrice }}</b></div>
          <div class="price-item" v-if="camera.weeklyPrice"><span>周租</span><b>¥{{ camera.weeklyPrice }}</b></div>
          <div class="price-item" v-if="camera.monthlyPrice"><span>月租</span><b>¥{{ camera.monthlyPrice }}</b></div>
          <div class="price-item"><span>押金</span><b>¥{{ camera.deposit }}</b></div>
        </div>
        <div class="desc" v-if="camera.description">{{ camera.description }}</div>
        <div class="damage" v-if="camera.damageStandard">
          <strong>损坏赔偿标准：</strong>{{ camera.damageStandard }}
        </div>
        <a-button type="primary" size="large" block :disabled="camera.availableStock <= 0"
          @click="showBooking = true" style="margin-top:24px;height:48px;font-size:16px">
          {{ camera.availableStock > 0 ? '立即预约租赁' : '暂无库存' }}
        </a-button>
      </div>
    </div>

    <!-- 预约弹窗 -->
    <a-modal v-model:open="showBooking" title="租赁预约" :width="500" @ok="handleBook" ok-text="提交订单" cancel-text="取消">
      <a-form layout="vertical">
        <a-form-item label="租赁类型">
          <a-radio-group v-model:value="bookForm.rentalType">
            <a-radio :value="1">日租</a-radio>
            <a-radio :value="2">周租</a-radio>
            <a-radio :value="3">月租</a-radio>
          </a-radio-group>
        </a-form-item>
        <a-form-item label="租赁时间">
          <a-range-picker v-model:value="bookForm.dates" style="width:100%" />
        </a-form-item>
        <a-form-item label="取还方式">
          <a-radio-group v-model:value="bookForm.pickupMethod">
            <a-radio :value="1">门店自提</a-radio>
            <a-radio :value="2">同城配送(+¥30)</a-radio>
          </a-radio-group>
        </a-form-item>
        <a-form-item label="配送地址" v-if="bookForm.pickupMethod === 2">
          <a-input v-model:value="bookForm.deliveryAddress" placeholder="请填写配送地址" />
        </a-form-item>
        <a-form-item label="备注">
          <a-textarea v-model:value="bookForm.remark" placeholder="选填" :rows="2" />
        </a-form-item>
      </a-form>
    </a-modal>
  </div>
  <div v-else class="container" style="padding:120px 0;text-align:center">
    <a-spin size="large" />
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getCameraDetail, createOrder } from '@/api'
import { useUserStore } from '@/store/user'
import { message } from 'ant-design-vue'
import dayjs from 'dayjs'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const camera = ref<any>(null)
const showBooking = ref(false)
const colors = ['#e8d5c4', '#c4d5e8', '#d5e8c4', '#e8c4d5', '#d5c4e8']

const bookForm = reactive({
  rentalType: 1,
  dates: null as any,
  pickupMethod: 1,
  deliveryAddress: '',
  remark: ''
})

onMounted(async () => {
  const id = Number(route.params.id)
  try { camera.value = await getCameraDetail(id) } catch {}
})

async function handleBook() {
  if (!userStore.isLoggedIn) {
    message.warning('请先登录')
    router.push({ path: '/login', query: { redirect: route.fullPath } })
    return
  }
  if (!bookForm.dates || bookForm.dates.length < 2) {
    message.warning('请选择租赁时间')
    return
  }
  try {
    await createOrder({
      cameraId: camera.value.id,
      rentalType: bookForm.rentalType,
      startDate: dayjs(bookForm.dates[0]).format('YYYY-MM-DD'),
      endDate: dayjs(bookForm.dates[1]).format('YYYY-MM-DD'),
      pickupMethod: bookForm.pickupMethod,
      deliveryAddress: bookForm.deliveryAddress || undefined,
      remark: bookForm.remark || undefined
    })
    message.success('下单成功！')
    showBooking.value = false
    router.push('/my-orders')
  } catch {}
}
</script>

<style scoped>
.detail-page { padding-top: 32px; padding-bottom: 64px; }
.detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 40px; }
.detail-image {
  border-radius: var(--radius); height: 480px;
  display: flex; align-items: center; justify-content: center;
  overflow: hidden; background: #f0ebe4;
}
.detail-image img { width: 100%; height: 100%; object-fit: cover; }
.image-text { font-size: 36px; font-weight: 700; color: rgba(139,109,75,0.3); text-align: center; line-height: 1.4; }
.detail-info h1 { font-size: 28px; margin-bottom: 12px; }
.info-row {
  display: flex; justify-content: space-between; padding: 10px 0;
  border-bottom: 1px solid var(--color-border); font-size: 15px;
}
.info-row span { color: var(--color-text-secondary); }
.price-box {
  display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px;
  margin-top: 20px; padding: 16px; background: var(--color-primary-light);
  border-radius: var(--radius-sm);
}
.price-item { text-align: center; }
.price-item span { font-size: 13px; color: var(--color-text-secondary); display: block; margin-bottom: 4px; }
.price-item b { font-size: 18px; color: var(--color-primary); }
.desc { margin-top: 16px; color: var(--color-text-secondary); font-size: 15px; }
.damage { margin-top: 12px; padding: 12px; background: #fff8f0; border-radius: var(--radius-sm);
  font-size: 14px; color: #b8845b; }
@media (max-width: 768px) { .detail-grid { grid-template-columns: 1fr; } }
</style>
