<template>
  <div class="art-card h-128 p-5 mb-5 max-sm:mb-4">
    <div class="art-card-header">
      <div class="title">
        <h4>待办事项</h4>
        <p>待处理<span class="text-danger">4</span></p>
      </div>
    </div>

    <div class="h-[calc(100%-40px)] overflow-auto">
      <ElScrollbar>
        <div
          class="flex-cb h-17.5 border-b border-g-300 text-sm last:border-b-0"
          v-for="(item, index) in list"
          :key="index"
        >
          <div>
            <p class="text-sm">{{ item.username }}</p>
            <p class="text-g-500 mt-1">{{ item.date }}</p>
          </div>
          <ElCheckbox v-model="item.complate" />
        </div>
      </ElScrollbar>
    </div>
  </div>
</template>

<script setup lang="ts">
  interface TodoItem {
    username: string
    date: string
    complate: boolean
  }

  /**
   * 相机租赁系统待办事项
   */
  const list = reactive<TodoItem[]>([
    {
      username: '检查到期归还：佳能 EOS R6 II（王小明）',
      date: '今日 09:00',
      complate: true
    },
    {
      username: '处理退款审批：订单 ORD20260312005',
      date: '今日 10:30',
      complate: true
    },
    {
      username: '安排取机：索尼 A7R V → 张芳（同城配送）',
      date: '今日 14:00',
      complate: false
    },
    {
      username: '设备维护：富士 GFX100 II 传感器清洁',
      date: '今日 15:00',
      complate: false
    },
    {
      username: '核对月度财务报表',
      date: '今日 16:00',
      complate: false
    },
    {
      username: '回复用户咨询：镜头租赁套装',
      date: '今日 17:00',
      complate: false
    }
  ])
</script>
