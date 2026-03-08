import request from '@/utils/http'

// ========== 相机管理 ==========
export function getCameraList(params: any) {
  return request.get({ url: '/api/cameras', params })
}
export function getCameraDetail(id: number) {
  return request.get({ url: `/api/cameras/${id}` })
}
export function createCamera(data: any) {
  return request.post({ url: '/api/cameras', params: data })
}
export function updateCamera(id: number, data: any) {
  return request.put({ url: `/api/cameras/${id}`, params: data })
}
export function deleteCamera(id: number) {
  return request.del({ url: `/api/cameras/${id}` })
}
export function getCameraBrands() {
  return request.get({ url: '/api/cameras/brands' })
}

// ========== 分类管理 ==========
export function getCategoryList(params?: any) {
  return request.get({ url: '/api/categories', params })
}
export function createCategory(data: any) {
  return request.post({ url: '/api/categories', params: data })
}
export function updateCategory(id: number, data: any) {
  return request.put({ url: `/api/categories/${id}`, params: data })
}
export function deleteCategory(id: number) {
  return request.del({ url: `/api/categories/${id}` })
}

// ========== 订单管理 ==========
export function getOrderList(params: any) {
  return request.get({ url: '/api/orders', params })
}
export function getOrderDetail(id: number) {
  return request.get({ url: `/api/orders/${id}` })
}
export function updateOrderStatus(id: number, status: number) {
  return request.put({ url: `/api/orders/${id}/status`, params: { status } })
}
export function cancelOrder(id: number) {
  return request.put({ url: `/api/orders/${id}/cancel` })
}

// ========== 归还管理 ==========
export function getReturnList(params: any) {
  return request.get({ url: '/api/returns', params })
}
export function createReturn(data: any) {
  return request.post({ url: '/api/returns', params: data })
}
export function getReturnByOrder(orderId: number) {
  return request.get({ url: `/api/returns/order/${orderId}` })
}

// ========== 维护管理 ==========
export function getMaintenanceList(params: any) {
  return request.get({ url: '/api/maintenance', params })
}
export function createMaintenance(data: any) {
  return request.post({ url: '/api/maintenance', params: data })
}
export function updateMaintenance(id: number, data: any) {
  return request.put({ url: `/api/maintenance/${id}`, params: data })
}
export function deleteMaintenance(id: number) {
  return request.del({ url: `/api/maintenance/${id}` })
}

// ========== 支付管理 ==========
export function getPaymentList(params: any) {
  return request.get({ url: '/api/payments', params })
}
export function refundPayment(id: number) {
  return request.put({ url: `/api/payments/${id}/refund` })
}

// ========== 用户管理 ==========
export function getUserList(params: any) {
  return request.get({ url: '/api/users', params })
}
export function updateUser(id: number, data: any) {
  return request.put({ url: `/api/users/${id}`, params: data })
}
export function deleteUser(id: number) {
  return request.del({ url: `/api/users/${id}` })
}
export function updateUserStatus(id: number, status: number) {
  return request.put({ url: `/api/users/${id}/status`, params: { status } })
}

// ========== 统计 ==========
export function getStatsOverview() {
  return request.get({ url: '/api/stats/overview' })
}
export function getRentalTrend() {
  return request.get({ url: '/api/stats/rental-trend' })
}
export function getPopularCameras() {
  return request.get({ url: '/api/stats/popular-cameras' })
}

// ========== 系统配置 ==========
export function getConfigList() {
  return request.get({ url: '/api/configs' })
}
export function updateConfig(id: number, data: any) {
  return request.put({ url: `/api/configs/${id}`, params: data })
}
