import request from '../utils/request'

// ── Problems CRUD ──

export function getAdminProblems(params) {
  return request.get('/admin/problems', { params })
}

export function getAdminProblem(id) {
  return request.get(`/admin/problems/${id}`)
}

export function createProblem(data) {
  return request.post('/admin/problems', data)
}

export function updateProblem(id, data) {
  return request.put(`/admin/problems/${id}`, data)
}

export function deleteProblem(id) {
  return request.delete(`/admin/problems/${id}`)
}

// ── Solutions CRUD ──

export function getAdminSolutions(problemId) {
  return request.get(`/admin/problems/${problemId}/solutions`)
}

export function createSolution(problemId, data) {
  return request.post(`/admin/problems/${problemId}/solutions`, data)
}

export function updateSolution(id, data) {
  return request.put(`/admin/solutions/${id}`, data)
}

export function deleteSolution(id) {
  return request.delete(`/admin/solutions/${id}`)
}

// ── Key Points CRUD ──

export function getKeyPoints(solutionId) {
  return request.get(`/admin/solutions/${solutionId}/key-points`)
}

export function createKeyPoint(solutionId, data) {
  return request.post(`/admin/solutions/${solutionId}/key-points`, data)
}

export function updateKeyPoint(solutionId, kpId, data) {
  return request.put(`/admin/solutions/${solutionId}/key-points/${kpId}`, data)
}

export function deleteKeyPoint(solutionId, kpId) {
  return request.delete(`/admin/solutions/${solutionId}/key-points/${kpId}`)
}

export function sortKeyPoints(solutionId, items) {
  return request.put(`/admin/solutions/${solutionId}/key-points/sort`, { items })
}

// ── Follow-ups CRUD ──

export function getFollowUps(solutionId) {
  return request.get(`/admin/solutions/${solutionId}/follow-ups`)
}

export function createFollowUp(solutionId, data) {
  return request.post(`/admin/solutions/${solutionId}/follow-ups`, data)
}

export function updateFollowUp(solutionId, fuId, data) {
  return request.put(`/admin/solutions/${solutionId}/follow-ups/${fuId}`, data)
}

export function deleteFollowUp(solutionId, fuId) {
  return request.delete(`/admin/solutions/${solutionId}/follow-ups/${fuId}`)
}

export function sortFollowUps(solutionId, items) {
  return request.put(`/admin/solutions/${solutionId}/follow-ups/sort`, { items })
}

// ── Extended Knowledge CRUD ──

export function getExtendedKnowledge(solutionId) {
  return request.get(`/admin/solutions/${solutionId}/extended-knowledge`)
}

export function createExtendedKnowledge(solutionId, data) {
  return request.post(`/admin/solutions/${solutionId}/extended-knowledge`, data)
}

export function updateExtendedKnowledge(solutionId, ekId, data) {
  return request.put(`/admin/solutions/${solutionId}/extended-knowledge/${ekId}`, data)
}

export function deleteExtendedKnowledge(solutionId, ekId) {
  return request.delete(`/admin/solutions/${solutionId}/extended-knowledge/${ekId}`)
}

export function sortExtendedKnowledge(solutionId, items) {
  return request.put(`/admin/solutions/${solutionId}/extended-knowledge/sort`, { items })
}

// ── Tags Management ──

export function getAdminTags(params) {
  return request.get('/admin/tags', { params })
}

export function createTag(data) {
  return request.post('/admin/tags', data)
}

export function updateTag(id, data) {
  return request.put(`/admin/tags/${id}`, data)
}

export function deleteTag(id) {
  return request.delete(`/admin/tags/${id}`)
}

export function mergeTags(sourceId, targetId) {
  return request.post('/admin/tags/merge', { sourceId, targetId })
}

// ── Import ──

export function parseImport(data) {
  return request.post('/admin/import/parse', data)
}

export function confirmImport(data) {
  return request.post('/admin/import/confirm', data)
}

// ── Dashboard ──

export function getDashboardStats() {
  return request.get('/admin/dashboard')
}
