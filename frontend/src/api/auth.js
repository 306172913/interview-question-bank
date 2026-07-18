import request from '../utils/request'

/**
 * Login with username and password
 */
export function login(username, password) {
  return request.post('/auth/login', { username, password })
}

/**
 * Refresh JWT token
 */
export function refreshToken(refreshToken) {
  return request.post('/auth/refresh', { refreshToken })
}
