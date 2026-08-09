import { useEffect, useState } from 'react'

export default function App() {
  const [health, setHealth] = useState({ state: 'loading' })

  useEffect(() => {
    fetch('/api/health')
      .then((response) => response.ok ? response.json() : Promise.reject(new Error('API unavailable')))
      .then((data) => setHealth({ state: 'ready', data }))
      .catch(() => setHealth({ state: 'error' }))
  }, [])

  return (
    <main>
      <p className="eyebrow">React · Express · PostgreSQL</p>
      <h1>全栈脚手架已运行</h1>
      {health.state === 'loading' && <p>正在检查 API…</p>}
      {health.state === 'ready' && <p className="success">API：{health.data.status}；数据库：{health.data.database}</p>}
      {health.state === 'error' && <p className="error">API 暂不可用，请检查容器日志。</p>}
    </main>
  )
}
