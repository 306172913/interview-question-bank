import request from '../utils/request'

/**
 * Get full solution detail with key points, follow-ups, and extended knowledge
 */
export function getSolutionDetail(id) {
  return request.get(`/solutions/${id}`)
}
