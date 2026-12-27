import { ApiError, type ProviderInfo } from '@ksocial/client'
import { SignInForm } from '@ksocial/design'
import { useEffect, useState } from 'react'
import { Navigate, useSearchParams } from 'react-router'
import { client, useSession } from '../lib/session-context.ts'

const MESSAGES: Record<string, string> = {
  invalid_credentials: 'Email or password is incorrect.',
  weak_password: 'Choose a longer password (at least 12 characters).',
  invalid_email: 'Enter a valid email address.',
  not_found: 'That sign-in method is not available.',
}

export function LoginPage() {
  const { user, refresh } = useSession()
  const [params] = useSearchParams()
  const [providers, setProviders] = useState<ProviderInfo[]>([])
  const [pending, setPending] = useState(false)
  const [error, setError] = useState<string>()
  const [notice, setNotice] = useState<string>()
  const returnTo = params.get('returnTo') ?? '/'

  useEffect(() => {
    client.providers().then(setProviders, () => setProviders([]))
  }, [])

  if (user) return <Navigate to={returnTo.startsWith('/') && !returnTo.startsWith('//') ? returnTo : '/'} replace />

  const fail = (cause: unknown) =>
    setError(cause instanceof ApiError ? (MESSAGES[cause.code] ?? cause.message) : 'Something went wrong. Try again.')

  return (
    <SignInForm
      product="KSocial Console"
      tagline="Administration for your organization."
      providers={providers.map((p) => ({ key: p.key, displayName: p.display_name }))}
      allowRegister
      pending={pending}
      error={error}
      notice={notice}
      onProvider={async (key) => {
        setPending(true)
        setError(undefined)
        try {
          window.location.assign(await client.startProvider(key, returnTo))
        } catch (cause) {
          fail(cause)
          setPending(false)
        }
      }}
      onSubmit={async (mode, values) => {
        setPending(true)
        setError(undefined)
        setNotice(undefined)
        try {
          if (mode === 'register') {
            await client.register(values)
            setNotice('If this address can be registered, you will get an email with the next step.')
          } else {
            await client.login(values)
            await refresh()
          }
        } catch (cause) {
          fail(cause)
        } finally {
          setPending(false)
        }
      }}
    />
  )
}
