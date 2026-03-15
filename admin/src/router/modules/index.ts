import { AppRouteRecord } from '@/types/router'
import { dashboardRoutes } from './dashboard'
import { userRoutes, exceptionRoutes } from './system'
import { cameraRoutes, orderRoutes, deviceRoutes, financeRoutes } from './business'

/**
 * 导出所有模块化路由 - 相机租赁管理系统
 */
export const routeModules: AppRouteRecord[] = [
  dashboardRoutes,
  cameraRoutes,
  orderRoutes,
  deviceRoutes,
  financeRoutes,
  userRoutes,
  exceptionRoutes
]
