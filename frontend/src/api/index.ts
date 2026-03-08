import http from './http'

// 认证
export const login = (data: any) => http.post('/api/auth/login', data)
export const register = (data: any) => http.post('/api/auth/register', data)
export const getMe = () => http.get('/api/auth/me')

// 相机
export const getCameras = (params: any) => http.get('/api/cameras/available', { params })
export const getCameraDetail = (id: number) => http.get(`/api/cameras/${id}`)
export const getCameraImages = (id: number) => http.get(`/api/cameras/${id}/images`)
export const getCategories = () => http.get('/api/categories')
export const getBrands = () => http.get('/api/cameras/brands')

// 订单
export const createOrder = (data: any) => http.post('/api/orders', data)
export const getMyOrders = (params: any) => http.get('/api/orders', { params })
export const cancelOrder = (id: number) => http.put(`/api/orders/${id}/cancel`)

// 支付
export const payOrder = (orderId: number, method: number) =>
  http.post('/api/payments', null, { params: { orderId, paymentMethod: method } })
