declare namespace Api {
  /** 通用类型 */
  namespace Common {
    /** 分页参数 */
    interface PaginationParams {
      current: number
      size: number
      total: number
    }
    type CommonSearchParams = Pick<PaginationParams, 'current' | 'size'>
    interface PaginatedResponse<T = any> {
      records: T[]
      current: number
      size: number
      total: number
    }
    type EnableStatus = '1' | '2'
  }

  /** 认证类型 */
  namespace Auth {
    interface LoginParams {
      username: string
      password: string
    }
    interface LoginResponse {
      token: string
      userId: number
      username: string
      realName: string
      role: string
      avatar: string
    }
    interface UserInfo {
      buttons: string[]
      roles: string[]
      userId: number
      userName: string
      email: string
      avatar?: string
      realName?: string
      phone?: string
      role?: string
    }
  }

  /** 系统管理类型 */
  namespace SystemManage {
    type UserList = Api.Common.PaginatedResponse<UserListItem>
    interface UserListItem {
      id: number
      username: string
      realName: string
      phone: string
      email: string
      role: string
      status: number
      avatar: string
      createdAt: string
    }
    type UserSearchParams = Partial<
      Pick<UserListItem, 'id' | 'username' | 'role' | 'status'> & Api.Common.CommonSearchParams
    >
  }
}
