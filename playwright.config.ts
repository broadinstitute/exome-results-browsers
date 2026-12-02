import { defineConfig } from '@playwright/test'
import BROWSERS from './src/browsers/browsers'

const BASE_PORT = 8101

const browserPorts = BROWSERS.map((browser, i) => ({ browser, port: BASE_PORT + i }))

const parseE2eBrowsers = (): string[] => {
  if (!process.env.E2E_BROWSERS) {
    return BROWSERS
  }
  const e2eBrowsers = process.env.E2E_BROWSERS.split(',')
  const unrecognizedBrowsers = e2eBrowsers.filter((browser) => !BROWSERS.includes(browser))
  if (unrecognizedBrowsers.length > 0) {
    const unrecognizedBrowserList = unrecognizedBrowsers.join(', ')
    const recognizedBrowsers = BROWSERS.join(', ')
    throw new Error(
      `Unrecognized E2E_BROWSERS ${unrecognizedBrowserList}. Choose from ${recognizedBrowsers}`
    )
  }
  return e2eBrowsers
}

const e2eBrowsers = parseE2eBrowsers()
const testedBrowserPorts = browserPorts.filter(({ browser }) => e2eBrowsers.includes(browser))

export default defineConfig({
  testDir: './e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  reporter: 'list',

  webServer: testedBrowserPorts.map(({ browser, port }) => ({
    command: 'node_modules/.bin/ts-node src/server/server.ts',
    url: `http://localhost:${port}/ready`,
    reuseExistingServer: !process.env.CI,
    env: {
      ...process.env,
      NODE_ENV: 'development',
      BROWSER: browser,
      RESULTS_DATA_DIRECTORY: process.env.E2E_RESULTS_DATA_DIRECTORY ?? 'data/smoke',
      PORT: String(port),
    },
  })),

  projects: testedBrowserPorts.map(({ browser, port }) => ({
    name: browser,
    use: { baseURL: `http://localhost:${port}` },
  })),
})
