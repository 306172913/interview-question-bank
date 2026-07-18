import { ref, watch } from 'vue'

const STORAGE_KEY = 'iqb_keypoint_checks' // { [solutionId]: number[] }

/**
 * Composable for managing key point self-check state (localStorage persisted)
 * @param {number} solutionId - Current solution ID
 */
export function useKeyPointCheck(solutionId) {
  const checks = ref(loadChecks(solutionId))

  function loadChecks(id) {
    try {
      const raw = localStorage.getItem(STORAGE_KEY)
      const all = raw ? JSON.parse(raw) : {}
      return all[id] || []
    } catch {
      return []
    }
  }

  function saveChecks() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY)
      const all = raw ? JSON.parse(raw) : {}
      all[solutionId.value] = checks.value
      localStorage.setItem(STORAGE_KEY, JSON.stringify(all))
    } catch {
      // localStorage unavailable — silently fail, state is in-memory
    }
  }

  function toggle(kpId) {
    const idx = checks.value.indexOf(kpId)
    if (idx > -1) {
      checks.value.splice(idx, 1)
    } else {
      checks.value.push(kpId)
    }
    saveChecks()
  }

  function isChecked(kpId) {
    return checks.value.includes(kpId)
  }

  function resetAll() {
    checks.value = []
    saveChecks()
  }

  /**
   * Shift-range toggle: select/deselect all between lastIndex and currentIndex
   */
  let lastClickedIndex = -1
  function shiftRangeToggle(kpId, allIds, targetState) {
    const currentIndex = allIds.indexOf(kpId)
    if (lastClickedIndex < 0) {
      lastClickedIndex = currentIndex
      toggle(kpId)
      return
    }

    const start = Math.min(lastClickedIndex, currentIndex)
    const end = Math.max(lastClickedIndex, currentIndex)

    for (let i = start; i <= end; i++) {
      const id = allIds[i]
      if (targetState === true && !isChecked(id)) {
        checks.value.push(id)
      } else if (targetState === false && isChecked(id)) {
        const idx = checks.value.indexOf(id)
        if (idx > -1) checks.value.splice(idx, 1)
      }
    }
    lastClickedIndex = currentIndex
    saveChecks()
  }

  function setLastClicked(index) {
    lastClickedIndex = index
  }

  return { checks, toggle, isChecked, resetAll, shiftRangeToggle, setLastClicked }
}
