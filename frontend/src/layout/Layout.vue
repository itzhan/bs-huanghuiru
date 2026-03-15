<template>
  <div>
    <!-- Navbar -->
    <nav class="navbar" :class="{ transparent: isHome && !scrolled }">
      <router-link to="/" class="brand">
        <Camera :size="22" :stroke-width="2" style="display:inline-block;vertical-align:middle;margin-right:6px;margin-top:-2px" />
        光影租赁
      </router-link>
      <div class="nav-links">
        <router-link to="/">首页</router-link>
        <router-link to="/cameras">相机列表</router-link>
        <template v-if="userStore.isLoggedIn">
          <router-link to="/my-orders">我的订单</router-link>
          <router-link to="/profile">个人中心</router-link>
          <a @click="handleLogout" style="cursor:pointer">退出</a>
        </template>
        <template v-else>
          <router-link to="/login">登录</router-link>
          <router-link to="/register">注册</router-link>
        </template>
      </div>
    </nav>

    <!-- Main Content -->
    <main :style="{ paddingTop: isHome ? 0 : '64px' }">
      <router-view />
    </main>

    <!-- Footer -->
    <footer class="footer">
      <div class="container">
        <h4>光影租赁 - 专业摄影器材租赁平台</h4>
        <p>
          <MapPin :size="14" :stroke-width="2" style="display:inline-block;vertical-align:middle;margin-right:4px;margin-top:-2px" />
          北京市海淀区中关村大街1号摄影器材城3层
        </p>
        <p>
          <Phone :size="14" :stroke-width="2" style="display:inline-block;vertical-align:middle;margin-right:4px;margin-top:-2px" />
          010-88886666 | 营业时间：09:00-18:00
        </p>
        <div class="copyright">© 2026 光影租赁 All Rights Reserved</div>
      </div>
    </footer>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '@/store/user'
import { Camera, MapPin, Phone } from 'lucide-vue-next'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const scrolled = ref(false)
const isHome = computed(() => route.path === '/')

function onScroll() { scrolled.value = window.scrollY > 60 }
onMounted(() => {
  window.addEventListener('scroll', onScroll)
  if (userStore.isLoggedIn) userStore.fetchUser()
})
onUnmounted(() => window.removeEventListener('scroll', onScroll))

function handleLogout() {
  userStore.logout()
  router.push('/')
}
</script>
