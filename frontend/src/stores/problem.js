import { defineStore } from 'pinia'
import { ref, reactive, computed } from 'vue'
import { getProblems, getProblemDetail } from '../api/problems'
import { getSolutionDetail } from '../api/solutions'

export const useProblemStore = defineStore('problem', () => {
  // ── List State ──
  const list = ref([])
  const total = ref(0)
  const currentPage = ref(1)
  const pageSize = ref(20)
  const loading = ref(false)

  // ── Filters ──
  const filters = reactive({
    difficulty: null,      // 'Easy' | 'Medium' | 'Hard' | null
    tagIds: [],            // number[]
    keyword: '',
    sort: 'default'        // 'default' | 'weight' | 'newest'
  })

  // ── Detail State ──
  const currentProblem = ref(null)
  const currentSolution = ref(null)
  const detailLoading = ref(false)

  // ── Tags ──
  const tags = ref([])

  // ── Getters ──
  const hasNextPage = computed(() => currentPage.value * pageSize.value < total.value)
  const hasPrevPage = computed(() => currentPage.value > 1)

  // ── Actions ──
  async function fetchProblems() {
    loading.value = true
    try {
      const params = {
        page: currentPage.value,
        size: pageSize.value
      }
      if (filters.difficulty) params.difficulty = filters.difficulty
      if (filters.tagIds.length > 0) params.tagIds = filters.tagIds.join(',')
      if (filters.keyword) params.keyword = filters.keyword
      if (filters.sort !== 'default') params.sort = filters.sort

      const res = await getProblems(params)
      list.value = res.data.records
      total.value = res.data.total
    } catch (e) {
      list.value = []
      total.value = 0
    } finally {
      loading.value = false
    }
  }

  async function fetchProblemDetail(id) {
    detailLoading.value = true
    try {
      const res = await getProblemDetail(id)
      currentProblem.value = res.data
      return res.data
    } finally {
      detailLoading.value = false
    }
  }

  async function fetchSolutionDetail(solutionId) {
    detailLoading.value = true
    try {
      const res = await getSolutionDetail(solutionId)
      currentSolution.value = res.data
      return res.data
    } finally {
      detailLoading.value = false
    }
  }

  function setFilter(key, value) {
    filters[key] = value
    currentPage.value = 1
    fetchProblems()
  }

  function resetFilters() {
    filters.difficulty = null
    filters.tagIds = []
    filters.keyword = ''
    filters.sort = 'default'
    currentPage.value = 1
    fetchProblems()
  }

  function setPage(page) {
    currentPage.value = page
    fetchProblems()
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return {
    // List
    list,
    total,
    currentPage,
    pageSize,
    loading,
    filters,
    hasNextPage,
    hasPrevPage,
    fetchProblems,
    setFilter,
    resetFilters,
    setPage,
    // Detail
    currentProblem,
    currentSolution,
    detailLoading,
    fetchProblemDetail,
    fetchSolutionDetail,
    // Tags
    tags
  }
})
