<template>
  <ElRow :gutter="20" class="flex">
    <ElCol v-for="(item, index) in dataList" :key="index" :sm="12" :md="6" :lg="6">
      <div class="art-card relative flex flex-col justify-center h-35 px-5 mb-5 max-sm:mb-4">
        <span class="text-g-700 text-sm">{{ item.des }}</span>
        <ArtCountTo class="text-[26px] font-medium mt-2" :target="item.num" :duration="1300" />
        <div class="flex-c mt-1">
          <span class="text-xs text-g-600">较上周</span>
          <span
            class="ml-1 text-xs font-semibold"
            :class="[item.change.indexOf('+') === -1 ? 'text-danger' : 'text-success']"
          >
            {{ item.change }}
          </span>
        </div>
        <div
          class="absolute top-0 bottom-0 right-5 m-auto size-12.5 rounded-xl flex-cc bg-theme/10"
        >
          <ArtSvgIcon :icon="item.icon" class="text-xl text-theme" />
        </div>
      </div>
    </ElCol>
  </ElRow>
</template>

<script setup lang="ts">
  interface CardDataItem {
    des: string
    icon: string
    startVal: number
    duration: number
    num: number
    change: string
  }

  /**
   * 相机租赁系统核心数据指标
   */
  const dataList = reactive<CardDataItem[]>([
    {
      des: '总订单数',
      icon: 'ri:file-list-3-line',
      startVal: 0,
      duration: 1000,
      num: 20,
      change: '+15%'
    },
    {
      des: '在租设备数',
      icon: 'ri:camera-line',
      startVal: 0,
      duration: 1000,
      num: 8,
      change: '+25%'
    },
    {
      des: '注册用户数',
      icon: 'ri:group-line',
      startVal: 0,
      duration: 1000,
      num: 13,
      change: '+38%'
    },
    {
      des: '本月营收(元)',
      icon: 'ri:money-cny-circle-line',
      startVal: 0,
      duration: 1000,
      num: 52680,
      change: '+18%'
    }
  ])
</script>
