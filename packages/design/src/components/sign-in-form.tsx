import { useId, useState, type FormEvent } from 'react'
import { Wallpaper } from './wallpaper'
import { Button } from './button'
import { FormField, Input } from './form-controls'
import { ThemeSwitch } from './theme-switch'

export interface SignInProvider {
  key: string
  displayName: string
}

export interface SignInSubmit {
  email: string
  password: string
  displayName: string
}

export interface SignInFormProps {
  product: string
  tagline: string
  providers: SignInProvider[]
  allowRegister: boolean
  pending: boolean
  error?: string
  notice?: string
  onSubmit: (mode: 'login' | 'register', values: SignInSubmit) => void
  onProvider: (key: string) => void
}

/** Public/auth surface: wallpaper, one glass card. Presentational; the app owns the API calls. */
export function SignInForm({ product, tagline, providers, allowRegister, pending, error, notice, onSubmit, onProvider }: SignInFormProps) {
  const [mode, setMode] = useState<'login' | 'register'>('login')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [displayName, setDisplayName] = useState('')
  const ids = { email: useId(), password: useId(), name: useId() }
  const registering = mode === 'register'

  const submit = (event: FormEvent) => {
    event.preventDefault()
    onSubmit(mode, { email, password, displayName })
  }

  return (
    <div className="glass-scope relative grid min-h-dvh place-items-center px-4 py-10">
      <Wallpaper />
      <div className="absolute top-4 right-4 z-10">
        <ThemeSwitch />
      </div>
      <main className="lg relative z-[1] w-full max-w-md rounded-[32px] p-7 sm:p-9">
        <div className="mb-7 flex items-center gap-3">
          <img src="/favicon.svg" alt="" width={44} height={44} className="rounded-2xl" />
          <div className="leading-tight">
            <p className="text-xl font-extrabold tracking-tight">{product}</p>
            <p className="text-xs font-semibold text-text-muted">by Kworks</p>
          </div>
        </div>
        <h1 className="text-3xl font-extrabold tracking-tighter text-balance">
          {registering ? 'Create your account' : 'Sign in'}
        </h1>
        <p className="mt-2 mb-6 text-pretty text-sm text-text-muted">{tagline}</p>

        {providers.length > 0 ? (
          <div className="mb-5 grid gap-2.5">
            {providers.map((provider) => (
              <Button key={provider.key} variant="secondary" disabled={pending} onClick={() => onProvider(provider.key)}>
                Continue with {provider.displayName}
              </Button>
            ))}
            <p className="text-center text-xs font-semibold text-text-muted">or use your email</p>
          </div>
        ) : null}

        <form onSubmit={submit} className="grid gap-4" noValidate>
          {registering ? (
            <FormField id={ids.name} label="Name">
              <Input id={ids.name} autoComplete="name" value={displayName} onChange={(e) => setDisplayName(e.target.value)} required />
            </FormField>
          ) : null}
          <FormField id={ids.email} label="Email">
            <Input id={ids.email} type="email" autoComplete="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
          </FormField>
          <FormField
            id={ids.password}
            label="Password"
            hint={registering ? 'At least 12 characters. A passphrase works well.' : undefined}
          >
            <Input
              id={ids.password}
              type="password"
              autoComplete={registering ? 'new-password' : 'current-password'}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </FormField>
          {error ? (
            <p role="alert" className="text-sm text-red-600 dark:text-red-400">
              {error}
            </p>
          ) : null}
          {notice ? (
            <p role="status" className="text-sm text-text-muted">
              {notice}
            </p>
          ) : null}
          <Button type="submit" loading={pending} className="w-full">
            {registering ? 'Create account' : 'Sign in'}
          </Button>
        </form>

        {allowRegister ? (
          <p className="mt-6 text-center text-sm text-text-muted">
            {registering ? 'Already have an account?' : 'New to ' + product + '?'}{' '}
            <button
              type="button"
              className="font-bold text-text underline decoration-accent underline-offset-4"
              onClick={() => setMode(registering ? 'login' : 'register')}
            >
              {registering ? 'Sign in' : 'Create an account'}
            </button>
          </p>
        ) : null}
      </main>
    </div>
  )
}
