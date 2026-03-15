import { AppRouteRecord } from '@/types/router'

export const cameraRoutes: AppRouteRecord = {
  name: 'CameraManage',
  path: '/camera',
  component: '/index/index',
  meta: {
    title: '相机管理',
    icon: 'ri:camera-line',
    roles: ['R_ADMIN']
  },
  children: [
    {
      path: 'list',
      name: 'CameraList',
      component: '/camera/list',
      meta: { title: '相机列表', icon: 'ri:camera-2-line' }
    },
    {
      path: 'category',
      name: 'CameraCategory',
      component: '/camera/category',
      meta: { title: '分类管理', icon: 'ri:folder-line' }
    }
  ]
}

export const orderRoutes: AppRouteRecord = {
  name: 'OrderManage',
  path: '/order',
  component: '/index/index',
  meta: {
    title: '订单管理',
    icon: 'ri:file-list-3-line',
    roles: ['R_ADMIN', 'R_MAINTAINER']
  },
  children: [
    {
      path: 'list',
      name: 'OrderList',
      component: '/order/list',
      meta: { title: '订单列表', icon: 'ri:bill-line' }
    }
  ]
}

export const deviceRoutes: AppRouteRecord = {
  name: 'DeviceManage',
  path: '/device',
  component: '/index/index',
  meta: {
    title: '设备管理',
    icon: 'ri:tools-line',
    roles: ['R_ADMIN', 'R_MAINTAINER']
  },
  children: [
    {
      path: 'return',
      name: 'ReturnManage',
      component: '/device/return-list',
      meta: { title: '归还管理', icon: 'ri:arrow-go-back-line' }
    },
    {
      path: 'maintenance',
      name: 'MaintenanceManage',
      component: '/device/maintenance-list',
      meta: { title: '维护记录', icon: 'ri:settings-3-line' }
    }
  ]
}

export const financeRoutes: AppRouteRecord = {
  name: 'FinanceManage',
  path: '/finance',
  component: '/index/index',
  meta: {
    title: '财务管理',
    icon: 'ri:money-cny-circle-line',
    roles: ['R_ADMIN']
  },
  children: [
    {
      path: 'payment',
      name: 'PaymentList',
      component: '/finance/payment-list',
      meta: { title: '支付记录', icon: 'ri:bank-card-line' }
    }
  ]
}
