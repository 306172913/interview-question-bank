import request from '../utils/request'

/** List available source projects */
export function getProjects() {
  return request.get('/source/projects')
}

/** List versions for a project */
export function getVersions(project) {
  return request.get('/source/versions', { params: { project } })
}

/** Get root packages for a project version */
export function getPackages(project, version) {
  return request.get('/source/packages', { params: { project, version } })
}

/** Get child packages & classes under a package (lazy loading) */
export function getChildren(project, version, packagePath = '') {
  return request.get('/source/children', { params: { project, version, packagePath } })
}

/** Get classes in a package */
export function getClasses(project, version, packageName) {
  return request.get('/source/classes', { params: { project, version, packageName } })
}

/** Get source code content */
export function getSourceContent(project, version, className) {
  return request.get('/source/content', { params: { project, version, className } })
}

/** Search for a class across all versions of a project */
export function searchSource(project, className) {
  return request.get('/source/search', { params: { project, className } })
}
