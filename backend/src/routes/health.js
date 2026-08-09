import { Router } from 'express'

export function createHealthRouter(query) {
  const router = Router()

  router.get('/health', async (_request, response, next) => {
    try {
      await query('SELECT 1')
      response.json({ status: 'ok', database: 'connected' })
    } catch (error) {
      next(error)
    }
  })

  return router
}
