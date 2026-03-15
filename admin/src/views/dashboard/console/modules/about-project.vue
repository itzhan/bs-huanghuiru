<template>
  <div class="art-card p-5 flex-b mb-5 max-sm:mb-4">
    <div>
      <h2 class="text-2xl font-medium">光影时刻 · 相机租赁管理系统</h2>
      <p class="text-g-700 mt-1">专业摄影器材租赁平台后台管理系统</p>
      <p class="text-g-700 mt-1">涵盖设备管理、订单跟踪、归还检查、设备维护、财务管理等完整业务流程</p>

      <div class="flex flex-wrap gap-3.5 max-w-150 mt-9">
        <div
          class="w-60 flex-cb h-12.5 px-3.5 border border-g-300 c-p rounded-lg text-sm bg-g-100 duration-300 hover:-translate-y-1 max-sm:w-full"
          v-for="link in linkList"
          :key="link.label"
          @click="goPage(link.path)"
        >
          <span class="text-g-700">{{ link.label }}</span>
          <ArtSvgIcon icon="ri:arrow-right-s-line" class="text-lg text-g-600" />
        </div>
      </div>
    </div>
    <img class="w-75 max-md:!hidden" src="@imgs/draw/draw1.png" alt="draw1" />
  </div>
</template>

<script setup lang="ts">
  import { useRouter } from 'vue-router'

  const router = useRouter()

  const linkList = [
    { label: '设备管理', path: '/camera/list' },
    { label: '订单管理', path: '/order/list' },
    { label: '维护记录', path: '/device/maintenance' },
    { label: '系统配置', path: '/config/list' }
  ]

  const goPage = (path: string): void => {
    router.push(path)
  }
</script>
