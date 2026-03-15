<template>
  <div class="container" style="padding-top:32px;padding-bottom:64px">
    <h2 class="section-title" style="text-align:left">我的订单</h2>
    <a-tabs v-model:activeKey="activeTab" @change="loadData">
      <a-tab-pane key="" tab="全部" />
      <a-tab-pane key="0" tab="待付款" />
      <a-tab-pane key="1" tab="已付款" />
      <a-tab-pane key="2" tab="使用中" />
      <a-tab-pane key="3" tab="待归还" />
      <a-tab-pane key="4" tab="已完成" />
    </a-tabs>
    <a-spin :spinning="loading">
      <div v-if="orders.length" class="order-list">
        <div v-for="order in orders" :key="order.id" class="order-card">
          <div class="order-header">
            <span class="order-no">{{ order.orderNo }}</span>
            <a-tag :color="statusColors[order.status]">{{ statusText[order.status] }}</a-tag>
          </div>
          <div class="order-body">
            <div class="order-info">
              <h3>{{ order.cameraName }}</h3>
              <p>{{ order.startDate }} ~ {{ order.endDate }} · {{ order.rentalDays }}天</p>
              <p>{{ order.pickupMethod === 1 ? '门店自提' : '同城配送' }}</p>
            </div>
            <div class="order-amount">
              <div class="amount">¥{{ order.totalAmount }}</div>
              <div class="detail">租金 ¥{{ order.rentalFee }} + 押金 ¥{{ order.deposit }}</div>
            </div>
          </div>
          <div class="order-actions">
            <a-button v-if="order.status === 0" type="primary" size="small"
              @click="handlePay(order.id)">立即付款</a-button>
            <a-popconfirm v-if="order.status <= 1" title="确定取消订单?" @confirm="handleCancel(order.id)">
              <a-button size="small" danger>取消订单</a-button>
            </a-popconfirm>
          </div>
        </div>
      </div>
      <a-empty v-else description="暂无订单" style="padding:80px 0" />
    </a-spin>
    <div style="text-align:center;margin-top:24px">
      <a-pagination v-model:current="page" :total="total" :pageSize="size" @change="loadData" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getMyOrders, cancelOrder, payOrder } from '@/api'
import { message } from 'ant-design-vue'

const route = useRoute()
const orders = ref<any[]>([])
const loading = ref(false)
const activeTab = ref((route.query.tab as string) || '')
const page = ref(1)
const size = ref(10)
const total = ref(0)

const statusText: Record<number, string> = { 0:'待付款', 1:'已付款', 2:'使用中', 3:'待归还', 4:'已完成', 5:'已取消' }
const statusColors: Record<number, string> = { 0:'orange', 1:'blue', 2:'green', 3:'cyan', 4:'default', 5:'red' }

onMounted(() => loadData())

async function loadData() {
  loading.value = true
  try {
    const params: any = { page: page.value, size: size.value }
    if (activeTab.value) params.status = Number(activeTab.value)
    const res: any = await getMyOrders(params)
    orders.value = res?.records || []
    total.value = res?.total || 0
  } finally { loading.value = false }
}

async function handlePay(orderId: number) {
  try {
    await payOrder(orderId, 1)
    message.success('付款成功！')
    loadData()
  } catch {}
}

async function handleCancel(id: number) {
  try {
    await cancelOrder(id)
    message.success('订单已取消')
    loadData()
  } catch {}
}
</script>

<style scoped>
.order-list { display: flex; flex-direction: column; gap: 16px; }
.order-card {
  background: var(--color-card); border-radius: var(--radius); padding: 20px 24px;
  box-shadow: 0 2px 12px var(--color-shadow);
}
.order-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
.order-no { font-size: 14px; color: var(--color-text-light); font-family: monospace; }
.order-body { display: flex; justify-content: space-between; align-items: flex-start; }
.order-info h3 { font-size: 17px; margin-bottom: 4px; }
.order-info p { font-size: 14px; color: var(--color-text-secondary); margin: 2px 0; }
.order-amount { text-align: right; }
.order-amount .amount { font-size: 22px; font-weight: 700; color: var(--color-primary); }
.order-amount .detail { font-size: 13px; color: var(--color-text-light); }
.order-actions { margin-top: 12px; display: flex; gap: 8px; justify-content: flex-end; }
</style>
