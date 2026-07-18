import MarkdownIt from 'markdown-it'
import hljs from 'highlight.js'
import DOMPurify from 'dompurify'

/**
 * Create and configure a MarkdownIt instance
 * with code highlighting and XSS protection
 */
const md = new MarkdownIt({
  html: false,        // Disable HTML tags in source (XSS prevention)
  xhtmlOut: false,
  breaks: true,       // Convert '\n' in paragraphs into <br>
  linkify: true,      // Auto-convert URL-like text to links
  typographer: true,
  highlight: function (str, lang) {
    if (lang && hljs.getLanguage(lang)) {
      try {
        return '<pre class="hljs"><code>' +
          hljs.highlight(str, { language: lang, ignoreIllegals: true }).value +
          '</code></pre>'
      } catch (__) {}
    }
    // Auto-detect language if not specified
    try {
      return '<pre class="hljs"><code>' +
        hljs.highlightAuto(str).value +
        '</code></pre>'
    } catch (__) {}
    // Fallback: escape HTML
    return '<pre class="hljs"><code>' + md.utils.escapeHtml(str) + '</code></pre>'
  }
})

/**
 * Render markdown string to safe HTML
 * Uses DOMPurify for XSS protection
 * @param {string} content - Markdown content
 * @returns {string} Sanitized HTML
 */
export function renderMarkdown(content) {
  if (!content) return ''
  try {
    const html = md.render(content)
    return DOMPurify.sanitize(html, {
      ALLOWED_TAGS: ['h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'p', 'br', 'strong', 'em', 'code',
        'pre', 'a', 'ul', 'ol', 'li', 'blockquote', 'table', 'thead', 'tbody',
        'tr', 'th', 'td', 'img', 'hr', 'del', 's', 'span', 'div', 'input',
        'sup', 'sub', 'details', 'summary'],
      ALLOWED_ATTR: ['href', 'src', 'alt', 'title', 'class', 'id', 'checked', 'type', 'disabled', 'target', 'rel']
    })
  } catch (e) {
    console.error('Markdown render error:', e)
    return content
  }
}

/**
 * Render inline markdown (single line, no block elements)
 */
export function renderInlineMarkdown(content) {
  if (!content) return ''
  try {
    const html = md.renderInline(content)
    return DOMPurify.sanitize(html)
  } catch (e) {
    console.error('Inline markdown render error:', e)
    return content
  }
}

/**
 * Strip markdown formatting to get plain text
 * @param {string} content - Markdown content
 * @returns {string} Plain text
 */
export function stripMarkdown(content) {
  if (!content) return ''
  return content
    .replace(/#{1,6}\s/g, '')
    .replace(/\*\*(.*?)\*\*/g, '$1')
    .replace(/\*(.*?)\*/g, '$1')
    .replace(/`{1,3}(.*?)`{1,3}/g, '$1')
    .replace(/\[([^\]]+)\]\([^)]+\)/g, '$1')
    .replace(/!\[([^\]]*)\]\([^)]+\)/g, '$1')
    .replace(/>\s/g, '')
    .replace(/[-*+]\s/g, '')
    .replace(/\n{2,}/g, '\n')
    .trim()
}
