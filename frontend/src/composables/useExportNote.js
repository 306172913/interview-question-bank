/**
 * Composable for exporting study notes as Markdown files
 */
export function useExportNote() {
  /**
   * Flatten follow-up tree to array
   */
  function flattenFollowUps(followUps, depth = 0) {
    let result = []
    if (!followUps) return result
    for (const fu of followUps) {
      result.push({ ...fu, _depth: depth })
      if (fu.children && fu.children.length > 0) {
        result = result.concat(flattenFollowUps(fu.children, depth + 1))
      }
    }
    return result
  }

  /**
   * Export study note as .md file
   */
  function exportMarkdown(problemTitle, solutionContent, keyPoints, followUps, extendedKnowledge) {
    let md = `# [面试题库] ${problemTitle} - 学习笔记\n\n`
    md += `> 导出时间: ${new Date().toLocaleString()}\n\n`
    md += '---\n\n'

    // Key Points
    if (keyPoints && keyPoints.length > 0) {
      md += '## 🎯 回答重点\n\n'
      keyPoints.forEach((kp) => {
        const checked = kp._checked ? 'x' : ' '
        md += `- [${checked}] **${kp.weight}** ${kp.title}`
        if (kp.brief) md += ` — *${kp.brief}*`
        md += '\n'
      })
      md += '\n---\n\n'
    }

    // Solution Content
    if (solutionContent) {
      md += `## 📝 题解正文\n\n${solutionContent}\n\n`
      md += '---\n\n'
    }

    // Follow-ups
    if (followUps && followUps.length > 0) {
      md += '## 💬 面试官追问\n\n'
      const flat = flattenFollowUps(followUps)
      flat.forEach((fu) => {
        const indent = '  '.repeat(fu._depth || 0)
        md += `${indent}### Q: ${fu.question} (${fu.difficulty})\n\n`
        if (fu.triggerContext) md += `${indent}> 触发条件：${fu.triggerContext}\n\n`
        if (fu.referenceAnswer) md += `${fu.referenceAnswer}\n\n`
      })
      md += '---\n\n'
    }

    // Extended Knowledge
    if (extendedKnowledge && extendedKnowledge.length > 0) {
      md += '## 📚 拓展知识\n\n'
      const typeNames = {
        RELATED_PROBLEM: '关联题目',
        RELATED_CONCEPT: '关联概念',
        JDK_SOURCE: 'JDK 源码',
        EXTERNAL_LINK: '外部文章',
        REAL_WORLD: '应用场景'
      }
      extendedKnowledge.forEach((ek) => {
        md += `- **[${typeNames[ek.typeCode] || ek.typeCode}]** ${ek.title}`
        if (ek.description) md += `: ${ek.description}`
        md += '\n'
      })
      md += '\n'
    }

    // Download
    const blob = new Blob([md], { type: 'text/markdown;charset=utf-8' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `[面试题库] ${problemTitle} - 学习笔记.md`
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    URL.revokeObjectURL(url)
  }

  return { exportMarkdown }
}
