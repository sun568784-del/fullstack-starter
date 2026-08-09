import express from 'express'
import { createHealthRouter } from './routes/health.js'

export function createApp({ query }) {
  const app = express()
  app.disable('x-powered-by')
  app.use(express.json())
  app.use('/api', createHealthRouter(query))
  app.use((error, _request, response, _next) => {
    console.error('Unhandled API error:', error.name)
    response.status(500).json({ status: 'error', message: 'Internal server error' })
  })
  return app
}
