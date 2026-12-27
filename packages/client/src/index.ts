/** Typed client for the KSocial API (docs/05-identity-and-access/authentication-api.md). */

export interface ProviderInfo {
  key: string
  display_name: string
  kind: string
}

export interface Me {
  id: string
  email: string
  display_name: string
}

export class ApiError extends Error {
  readonly status: number
  readonly code: string

  constructor(status: number, code: string, message: string) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
  }
}

type Fetch = typeof fetch

async function request<T>(fetcher: Fetch, path: string, init: RequestInit = {}): Promise<T> {
  const response = await fetcher(path, {
    ...init,
    credentials: 'same-origin',
    headers: { 'Content-Type': 'application/json', ...init.headers },
  })
  if (response.status === 204) return undefined as T
  const text = await response.text()
  const body: unknown = text ? JSON.parse(text) : {}
  if (!response.ok) {
    const error = (body as { error?: { code?: string; message?: string } }).error
    throw new ApiError(response.status, error?.code ?? 'unknown', error?.message ?? 'Request failed')
  }
  return body as T
}

export interface Client {
  providers(): Promise<ProviderInfo[]>
  register(input: { email: string; password: string; displayName: string }): Promise<void>
  login(input: { email: string; password: string }): Promise<void>
  logout(): Promise<void>
  me(): Promise<Me | null>
  startProvider(key: string, returnTo: string): Promise<string>
}

/** Cookies stay HttpOnly and same-origin; the browser never sees a token. */
export function createClient(fetcher: Fetch = (...args) => fetch(...args)): Client {
  const json = (value: unknown) => JSON.stringify(value)
  return {
    async providers() {
      const body = await request<{ providers: ProviderInfo[] }>(fetcher, '/v1/auth/providers')
      return body.providers
    },
    async register({ email, password, displayName }) {
      await request(fetcher, '/v1/auth/register', {
        method: 'POST',
        body: json({ email, password, display_name: displayName }),
      })
    },
    async login(input) {
      await request(fetcher, '/v1/auth/login', { method: 'POST', body: json(input) })
    },
    async logout() {
      await request(fetcher, '/v1/auth/logout', { method: 'POST' })
    },
    async me() {
      try {
        return await request<Me>(fetcher, '/v1/me')
      } catch (error) {
        if (error instanceof ApiError && error.status === 401) return null
        throw error
      }
    },
    async startProvider(key, returnTo) {
      const body = await request<{ authorization_url: string }>(
        fetcher,
        `/v1/auth/providers/${encodeURIComponent(key)}/start`,
        { method: 'POST', body: json({ return_to: returnTo }) },
      )
      return body.authorization_url
    },
  }
}
