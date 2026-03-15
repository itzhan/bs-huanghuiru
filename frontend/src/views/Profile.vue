<template>
  <div class="container" style="padding-top:32px;padding-bottom:64px">
    <h2 class="section-title" style="text-align:left">个人中心</h2>
    <div class="profile-grid">
      <div class="profile-card">
        <div class="avatar">{{ (userStore.userInfo?.realName || userStore.userInfo?.userName || '?')[0] }}</div>
        <h3>{{ userStore.userInfo?.realName || userStore.userInfo?.userName || '游客' }}</h3>
        <a-tag>{{ roleText }}</a-tag>
        <div class="info-list" v-if="userStore.userInfo">
          <div class="info-item"><span>用户名</span><b>{{ userStore.userInfo.userName }}</b></div>
          <div class="info-item"><span>邮箱</span><b>{{ userStore.userInfo.email || '-' }}</b></div>
          <div class="info-item"><span>手机</span><b>{{ userStore.userInfo.phone || '-' }}</b></div>
        </div>
        <a-button type="primary" block style="margin-top:24px" @click="userStore.logout(); $router.push('/')">
          退出登录
        </a-button>
      </div>
      <div class="stats-section">
        <h3 style="margin-bottom:16px">快捷操作</h3>
        <div class="quick-actions">
          <div class="quick-card" @click="$router.push('/cameras')">
            <div class="q-icon"><Camera :size="28" :stroke-width="1.5" /></div>
            <span>浏览器材</span>
          </div>
          <div class="quick-card" @click="$router.push('/my-orders')">
            <div class="q-icon"><ClipboardList :size="28" :stroke-width="1.5" /></div>
            <span>我的订单</span>
          </div>
          <div class="quick-card" @click="$router.push({ path: '/my-orders', query: { tab: '0' } })">
            <div class="q-icon"><CreditCard :size="28" :stroke-width="1.5" /></div>
            <span>待付款</span>
          </div>
          <div class="quick-card" @click="$router.push({ path: '/my-orders', query: { tab: '2' } })">
            <div class="q-icon"><Aperture :size="28" :stroke-width="1.5" /></div>
            <span>使用中</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useUserStore } from '@/store/user'
import { Camera, ClipboardList, CreditCard, Aperture } from 'lucide-vue-next'

const userStore = useUserStore()
const roleText = computed(() => {
  const map: Record<string, string> = { ADMIN: '管理员', MAINTAINER: '维护员', USER: '普通用户' }
  return map[userStore.userInfo?.role] || '用户'
})
</script>

<style scoped>
.profile-grid { display: grid; grid-template-columns: 320px 1fr; gap: 32px; }
.profile-card {
  background: var(--color-card); border-radius: var(--radius); padding: 32px;
  box-shadow: 0 2px 16px var(--color-shadow); text-align: center;
}
.avatar {
  width: 80px; height: 80px; border-radius: 50%; background: var(--color-primary);
  color: #fff; font-size: 32px; font-weight: 700; display: flex; align-items: center;
  justify-content: center; margin: 0 auto 16px;
}
.profile-card h3 { font-size: 20px; margin-bottom: 8px; }
.info-list { margin-top: 20px; text-align: left; }
.info-item {
  display: flex; justify-content: space-between; padding: 10px 0;
  border-bottom: 1px solid var(--color-border); font-size: 14px;
}
.info-item span { color: var(--color-text-secondary); }

.quick-actions { display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; }
.quick-card {
  background: var(--color-card); border-radius: var(--radius); padding: 28px 20px;
  text-align: center; cursor: pointer; transition: var(--transition);
  box-shadow: 0 2px 12px var(--color-shadow);
}
.quick-card:hover { transform: translateY(-3px); box-shadow: 0 8px 24px rgba(139,109,75,0.14); }
.q-icon { margin-bottom: 8px; display: flex; justify-content: center; color: var(--color-primary); }
.quick-card span { font-size: 15px; font-weight: 500; }

@media (max-width: 768px) { .profile-grid { grid-template-columns: 1fr; } }
</style>
