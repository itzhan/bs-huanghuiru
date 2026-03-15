<template>
  <div class="art-card h-105 p-4 box-border mb-5 max-sm:mb-4">
    <ArtBarChart
      class="box-border p-2"
      barWidth="50%"
      height="13.7rem"
      :showAxisLine="false"
      :data="chartData"
      :xAxisData="xAxisLabels"
    />
    <div class="ml-1">
      <h3 class="mt-5 text-lg font-medium">租赁业务概览</h3>
      <p class="mt-1 text-sm">比上月 <span class="text-success font-medium">+18%</span></p>
      <p class="mt-1 text-sm">各品类设备租赁频次统计，助力库存优化与热门设备采购决策</p>
    </div>
    <div class="flex-b mt-2">
      <div class="flex-1" v-for="(item, index) in list" :key="index">
        <p class="text-2xl text-g-900">{{ item.num }}</p>
        <p class="text-xs text-g-500">{{ item.name }}</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
  interface StatItem {
    name: string
    num: string
  }

  // 各品类设备租赁频次
  const xAxisLabels = ['单反', '微单', '拍立得', '运动相机', '中画幅', '胶片']

  // 各品类累计租赁次数
  const chartData = [6, 28, 12, 8, 3, 2]

  /**
   * 相机租赁核心运营指标
   */
  const list: StatItem[] = [
    { name: '设备总数', num: '15台' },
    { name: '在租中', num: '8台' },
    { name: '完好率', num: '93%' },
    { name: '月增长', num: '+18%' }
  ]
</script>
