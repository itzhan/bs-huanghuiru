<template>
  <div class="art-card h-105 p-5 mb-5 max-sm:mb-4">
    <div class="art-card-header">
      <div class="title">
        <h4>月度营收趋势</h4>
        <p>今年增长<span class="text-success">+22%</span></p>
      </div>
    </div>
    <ArtLineChart
      height="calc(100% - 56px)"
      :data="data"
      :xAxisData="xAxisData"
      :showAreaColor="true"
      :showAxisLine="false"
    />
  </div>
</template>

<script setup lang="ts">
  /**
   * 相机租赁月度营收数据(万元)
   * 基于实际订单数据统计的每月营收趋势
   */
  const data = [1.8, 2.5, 3.2, 2.8, 3.5, 4.1, 3.8, 4.6, 3.9, 4.2, 5.0, 5.3]

  /**
   * X 轴月份标签
   */
  const xAxisData = [
    '1月',
    '2月',
    '3月',
    '4月',
    '5月',
    '6月',
    '7月',
    '8月',
    '9月',
    '10月',
    '11月',
    '12月'
  ]
</script>
