<template>
  <div class="art-card p-5 h-128 overflow-hidden mb-5 max-sm:mb-4">
    <div class="art-card-header">
      <div class="title">
        <h4>近期订单</h4>
        <p>本月增长<span class="text-success">+20%</span></p>
      </div>
      <ElRadioGroup v-model="radio2">
        <ElRadioButton value="本月" label="本月"></ElRadioButton>
        <ElRadioButton value="上月" label="上月"></ElRadioButton>
        <ElRadioButton value="今年" label="今年"></ElRadioButton>
      </ElRadioGroup>
    </div>
    <ArtTable
      class="w-full"
      :data="tableData"
      style="width: 100%"
      size="large"
      :border="false"
      :stripe="false"
      :header-cell-style="{ background: 'transparent' }"
    >
      <template #default>
        <ElTableColumn label="用户" prop="username" width="140px">
          <template #default="scope">
            <div style="display: flex; align-items: center">
              <div class="size-9 rounded-lg flex-cc text-white font-medium text-sm" :style="{ background: scope.row.color }">
                {{ scope.row.username[0] }}
              </div>
              <span class="ml-2">{{ scope.row.username }}</span>
            </div>
          </template>
        </ElTableColumn>
        <ElTableColumn label="相机" prop="camera" />
        <ElTableColumn label="状态" prop="status">
          <template #default="scope">
            <ElTag :type="scope.row.statusType" size="small">{{ scope.row.status }}</ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn label="金额" width="120">
          <template #default="scope">
            <span class="font-medium">¥{{ scope.row.amount }}</span>
          </template>
        </ElTableColumn>
      </template>
    </ArtTable>
  </div>
</template>

<script setup lang="ts">
  interface OrderTableItem {
    username: string
    camera: string
    status: string
    statusType: string
    amount: string
    color: string
  }

  const radio2 = ref('本月')

  /**
   * 近期订单列表
   */
  const tableData = reactive<OrderTableItem[]>([
    {
      username: '王小明',
      camera: '佳能 EOS R5',
      status: '租赁中',
      statusType: 'success',
      amount: '1,600',
      color: 'var(--art-primary)'
    },
    {
      username: '张芳',
      camera: '富士 X-T5',
      status: '已归还',
      statusType: 'info',
      amount: '580',
      color: 'var(--art-secondary)'
    },
    {
      username: '赵静',
      camera: '尼康 Z8',
      status: '待取机',
      statusType: 'warning',
      amount: '2,800',
      color: 'var(--art-warning)'
    },
    {
      username: '刘伟',
      camera: '徕卡 Q3',
      status: '待支付',
      statusType: 'danger',
      amount: '3,500',
      color: 'var(--art-info)'
    },
    {
      username: '陈露',
      camera: '索尼 A7M4',
      status: '已完成',
      statusType: '',
      amount: '450',
      color: 'var(--art-error)'
    },
    {
      username: '周明',
      camera: '哈苏 X2D',
      status: '已取消',
      statusType: 'info',
      amount: '6,800',
      color: 'var(--art-success)'
    }
  ])
</script>

<style lang="scss" scoped>
  .art-card {
    :deep(.el-radio-button__original-radio:checked + .el-radio-button__inner) {
      color: var(--el-color-primary) !important;
      background: transparent !important;
    }
  }
</style>
