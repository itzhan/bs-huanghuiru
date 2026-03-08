<template>
  <div class="auth-page">
    <div class="auth-card">
      <h2>注册光影租赁</h2>
      <p class="sub">加入我们，开启你的摄影旅程</p>
      <a-form layout="vertical" @finish="handleRegister">
        <a-form-item label="用户名" :rules="[{required:true,message:'请输入用户名'}]">
          <a-input v-model:value="form.username" size="large" placeholder="3-20位字符" />
        </a-form-item>
        <a-form-item label="密码" :rules="[{required:true,message:'请输入密码'}]">
          <a-input-password v-model:value="form.password" size="large" placeholder="6-20位密码" />
        </a-form-item>
        <a-form-item label="真实姓名">
          <a-input v-model:value="form.realName" size="large" placeholder="选填" />
        </a-form-item>
        <a-form-item label="手机号">
          <a-input v-model:value="form.phone" size="large" placeholder="选填" />
        </a-form-item>
        <a-form-item label="邮箱">
          <a-input v-model:value="form.email" size="large" placeholder="选填" />
        </a-form-item>
        <a-button type="primary" html-type="submit" block size="large" :loading="loading">注 册</a-button>
      </a-form>
      <p class="link">已有账号？<router-link to="/login">去登录</router-link></p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { register } from '@/api'
import { message } from 'ant-design-vue'

const router = useRouter()
const loading = ref(false)
const form = reactive({ username: '', password: '', realName: '', phone: '', email: '' })

async function handleRegister() {
  loading.value = true
  try {
    await register(form)
    message.success('注册成功！请登录')
    router.push('/login')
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
