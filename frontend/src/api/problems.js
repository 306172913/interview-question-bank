import request from '../utils/request'

/**
 * Get problem list with filters
 */
export function getProblems(params) {
  return request.get('/problems', { params })
}

/**
 * Get problem detail (with solution summary)
 */
export function getProblemDetail(id) {
  return request.get(`/problems/${id}`)
}

/**
 * Search problems by keyword
 */
export function searchProblems(keyword, page = 1, size = 20) {
  return request.get('/search', { params: { keyword, page, size } })
}
