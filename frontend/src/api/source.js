import request from '../utils/request'

/**
 * Get package tree for a JDK version
 */
export function getPackages(version) {
  return request.get('/source/packages', { params: { version } })
}

/**
 * Get classes in a package
 */
export function getClasses(version, packageName) {
  return request.get('/source/classes', { params: { version, packageName } })
}

/**
 * Get source code content
 */
export function getSourceContent(version, className) {
  return request.get('/source/content', { params: { version, className } })
}

/**
 * Get child packages & classes under a package (lazy loading)
 * @param version e.g. "jdk-21"
 * @param packagePath e.g. "java.util" (empty string = root)
 */
export function getChildren(version, packagePath = '') {
  return request.get('/source/children', { params: { version, packagePath } })
}

/**
 * Search for a class across versions
 */
export function searchSource(className) {
  return request.get('/source/search', { params: { className } })
}
