import { AppRouteRecord } from '@/types/router'

// 仅保留用户管理作为独立顶级菜单
export const userRoutes: AppRouteRecord = {
  name: 'UserManage',
  path: '/user',
  component: '/index/index',
  meta: {
    title: '用户管理',
    icon: 'ri:user-line',
    roles: ['R_ADMIN']
  },
  children: [
    {
      path: 'list',
      name: 'UserList',
      component: '/user/list',
      meta: {
        title: '用户列表',
        icon: 'ri:team-line',
        keepAlive: true,
        roles: ['R_ADMIN']
      }
    }
  ]
}

// 异常页面路由（隐藏菜单，仅供路由跳转使用）
export const exceptionRoutes: AppRouteRecord = {
  path: '/exception',
  name: 'Exception',
  component: '/index/index',
  meta: {
    title: '异常页面',
    icon: 'ri:error-warning-line',
    isHide: true
  },
  children: [
    {
      path: '403',
      name: 'Exception403',
      component: '/exception/403',
      meta: {
        title: '403',
        keepAlive: true,
        isHideTab: true,
        isFullPage: true
      }
    },
    {
      path: '404',
      name: 'Exception404',
      component: '/exception/404',
      meta: {
        title: '404',
        keepAlive: true,
        isHideTab: true,
        isFullPage: true
      }
    },
    {
      path: '500',
      name: 'Exception500',
      component: '/exception/500',
      meta: {
        title: '500',
        keepAlive: true,
        isHideTab: true,
        isFullPage: true
      }
    }
  ]
}
