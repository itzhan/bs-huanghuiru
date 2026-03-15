<template>
  <div class="art-card h-128 p-5 mb-5 max-sm:mb-4">
    <div class="art-card-header">
      <div class="title">
        <h4>最新动态</h4>
        <p>今日<span class="text-success">+3</span></p>
      </div>
    </div>

    <div class="h-9/10 mt-2 overflow-hidden">
      <ElScrollbar>
        <div
          class="h-17.5 leading-17.5 border-b border-g-300 text-sm overflow-hidden last:border-b-0"
          v-for="(item, index) in list"
          :key="index"
        >
          <span class="text-g-800 font-medium">{{ item.username }}</span>
          <span class="mx-2 text-g-600">{{ item.type }}</span>
          <span class="text-theme">{{ item.target }}</span>
        </div>
      </ElScrollbar>
    </div>
  </div>
</template>

<script setup lang="ts">
  interface DynamicItem {
    username: string
    type: string
    target: string
  }

  /**
   * 相机租赁系统最新动态
   */
  const list = reactive<DynamicItem[]>([
    {
      username: '王小明',
      type: '创建了新订单',
      target: '佳能 EOS R5 (日租3天)'
    },
    {
      username: '李维修',
      type: '完成了维护检查',
      target: '索尼 A7M4 - 传感器清洁'
    },
    {
      username: '张芳',
      type: '归还了设备',
      target: '富士 X-T5 - 完好'
    },
    {
      username: '管理员',
      type: '处理了退款',
      target: '订单 ORD20260301002 ¥580.00'
    },
    {
      username: '赵静',
      type: '支付了订单',
      target: '尼康 Z8 ¥2,800.00(微信)'
    },
    {
      username: '刘伟',
      type: '预约了租赁',
      target: '徕卡 Q3 (周租1周)'
    },
    {
      username: '陈技师',
      type: '提交了维护记录',
      target: '佳能 EOS R6 II - 固件升级'
    },
    {
      username: '周明',
      type: '取消了订单',
      target: '哈苏 X2D 100C - 行程变更'
    }
  ])
</script>
