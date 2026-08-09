import test from 'node:test'
import assert from 'node:assert/strict'
import request from 'supertest'
import { createApp } from '../src/app.js'

test('GET /api/health reports a connected database', async () => {
  const app = createApp({ query: async () => ({ rows: [{ '?column?': 1 }] }) })
  const response = await request(app).get('/api/health')

  assert.equal(response.status, 200)
  assert.deepEqual(response.body, { status: 'ok', database: 'connected' })
})

test('GET /api/health does not expose database errors', async () => {
  const app = createApp({ query: async () => { throw new Error('connection password') } })
  const response = await request(app).get('/api/health')

  assert.equal(response.status, 500)
  assert.deepEqual(response.body, { status: 'error', message: 'Internal server error' })
})
