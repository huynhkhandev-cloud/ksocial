import { render, screen, waitFor } from '@testing-library/react'
import { describe, expect, it, vi, afterEach } from 'vitest'
import { MemoryRouter } from 'react-router'
import { App } from './App.tsx'

afterEach(() => vi.unstubAllGlobals())

function stubApi(meStatus: number) {
  vi.stubGlobal(
    'fetch',
    vi.fn(async (path: string) => {
      if (path === '/v1/me') {
        return meStatus === 200
          ? new Response(JSON.stringify({ id: '1', email: 'a@example.com', display_name: 'Ada' }), { status: 200 })
          : new Response(JSON.stringify({ error: { code: 'unauthorized', message: 'no' } }), { status: 401 })
      }
      if (path === '/v1/auth/providers') return new Response(JSON.stringify({ providers: [{ key: 'google', display_name: 'Google', kind: 'oidc' }] }))
      return new Response(JSON.stringify({ status: 'ok', version: '0.1.0' }))
    }),
  )
  vi.stubGlobal('matchMedia', (q: string) => ({ matches: false, media: q, addEventListener() {}, removeEventListener() {} }))
}

describe('App', () => {
  it('sends signed-out visitors to the sign-in form with providers', async () => {
    stubApi(401)
    render(
      <MemoryRouter initialEntries={['/']}>
        <App />
      </MemoryRouter>,
    )
    expect(await screen.findByRole('heading', { name: 'Sign in' })).toBeInTheDocument()
    expect(await screen.findByRole('button', { name: /Continue with Google/ })).toBeInTheDocument()
  })

  it('shows the signed-in user in the shell', async () => {
    stubApi(200)
    render(
      <MemoryRouter initialEntries={['/']}>
        <App />
      </MemoryRouter>,
    )
    await waitFor(() => expect(screen.getAllByText('Ada').length).toBeGreaterThan(0))
  })
})
