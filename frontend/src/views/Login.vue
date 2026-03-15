<template>
  <div class="auth-page">
    <div class="auth-card">
      <h2>登录光影租赁</h2>
      <p class="sub">欢迎回来，继续你的摄影之旅</p>
      <a-form ref="formRef" :model="form" layout="vertical">
        <a-form-item label="用户名" name="username" :rules="[{required:true,message:'请输入用户名'}]">
          <a-input v-model:value="form.username" size="large" placeholder="请输入用户名" />
        </a-form-item>
        <a-form-item label="密码" name="password" :rules="[{required:true,message:'请输入密码'}]">
          <a-input-password v-model:value="form.password" size="large" placeholder="请输入密码" />
        </a-form-item>
        <a-button type="primary" block size="large" :loading="loading" @click="handleLogin">登 录</a-button>
      </a-form>
      <p class="link">还没有账号？<router-link to="/register">立即注册</router-link></p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { login } from '@/api'
import { useUserStore } from '@/store/user'
import { message } from 'ant-design-vue'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const loading = ref(false)
const form = reactive({ username: '', password: '' })
const formRef = ref()

async function handleLogin() {
  try {
    await formRef.value.validate()
  } catch {
    return
  }
  loading.value = true
  try {
    const res: any = await login(form)
    userStore.setToken(res.token)
    await userStore.fetchUser()
    message.success('登录成功！')
    const redirect = route.query.redirect as string
    router.push(redirect || '/')
  } finally { loading.value = false }
}
</script>

<style scoped>
.auth-page {
  min-height: 100vh; display: flex; align-items: center; justify-content: center;
  background: linear-gradient(135deg, #f5ece4 0%, #e8d5c4 50%, #d4a574 100%);
}
.auth-card {
  background: var(--color-card); padding: 48px 40px; border-radius: 16px; width: 420px;
  box-shadow: 0 20px 60px rgba(139,109,75,0.15);
}
.auth-card h2 { font-size: 28px; text-align: center; margin-bottom: 8px; }
.auth-card .sub { text-align: center; color: var(--color-text-secondary); margin-bottom: 32px; }
.link { text-align: center; margin-top: 20px; color: var(--color-text-secondary); }
</style>
