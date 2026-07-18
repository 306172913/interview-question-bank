import request from '../utils/request'

/**
 * Get all tags (for filter bar)
 */
export function getTags() {
  return request.get('/tags')
}
