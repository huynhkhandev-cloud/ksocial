import { describe, expect, it, vi } from 'vitest'
import { ApiError, createClient } from './index.ts'

function reply(status: number, body?: unknown): Response {
  return new Response(body === undefined ? null : JSON.stringify(body), { status })
}

describe('client', () => {
  it('returns null from me() when the session is missing', async () => {
    const client = createClient(vi.fn().mockResolvedValue(reply(401, { error: { code: 'unauthorized', message: 'no' } })))
    expect(await client.me()).toBeNull()
  })

  it('surfaces the API error code on failed login', async () => {
    const client = createClient(vi.fn().mockImplementation(async () => reply(401, { error: { code: 'invalid_credentials', message: 'Wrong' } })))
    await expect(client.login({ email: 'a@b.co', password: 'x' })).rejects.toMatchObject({
      status: 401,
      code: 'invalid_credentials',
    })
    await expect(client.login({ email: 'a@b.co', password: 'x' })).rejects.toBeInstanceOf(ApiError)
  })

  it('sends register as snake_case JSON on the documented path', async () => {
    const fetcher = vi.fn().mockResolvedValue(reply(202, { status: 'check_your_email' }))
    await createClient(fetcher).register({ email: 'a@b.co', password: 'a long passphrase', displayName: 'A' })
    const [path, init] = fetcher.mock.calls[0] as [string, RequestInit]
    expect(path).toBe('/v1/auth/register')
    expect(JSON.parse(init.body as string)).toEqual({ email: 'a@b.co', password: 'a long passphrase', display_name: 'A' })
  })

  it('treats 204 as success and encodes the provider key', async () => {
    const fetcher = vi.fn().mockResolvedValue(reply(204))
    await createClient(fetcher).logout()
    const start = vi.fn().mockResolvedValue(reply(200, { authorization_url: 'https://idp/auth' }))
    expect(await createClient(start).startProvider('a/b', '/')).toBe('https://idp/auth')
    expect(start.mock.calls[0][0]).toBe('/v1/auth/providers/a%2Fb/start')
  })
})
