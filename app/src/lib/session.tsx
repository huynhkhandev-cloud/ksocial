import { useCallback, useEffect, useMemo, useState, type ReactNode } from 'react'
import type { Me } from '@ksocial/client'
import { client, SessionContext } from './session-context.ts'

export function SessionProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<Me | null>(null)
  const [loading, setLoading] = useState(true)

  const refresh = useCallback(async () => {
    try {
      setUser(await client.me())
    } catch {
      setUser(null)
    } finally {
      setLoading(false)
    }
  }, [])

  const signOut = useCallback(async () => {
    try {
      await client.logout()
    } finally {
      setUser(null)
    }
  }, [])

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    void refresh()
  }, [refresh])

  const value = useMemo(() => ({ user, loading, refresh, signOut }), [user, loading, refresh, signOut])
  return <SessionContext.Provider value={value}>{children}</SessionContext.Provider>
}
