import { createApp } from './app.js'
import { createPool } from './config/database.js'
import { config } from './config/env.js'

const pool = createPool(config.databaseUrl)
const app = createApp({ query: (text) => pool.query(text) })

const server = app.listen(config.port, () => {
  console.log(`API listening on port ${config.port}`)
})

async function stop() {
  server.close()
  await pool.end()
}

process.on('SIGTERM', stop)
process.on('SIGINT', stop)
