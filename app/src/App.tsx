import { BrandLoader, Button, Card, PageHeader, Shell, type NavSection } from '@ksocial/design'
import { Home, MessageSquare, ShieldCheck } from 'lucide-react'
import { Navigate, Route, Routes, useLocation } from 'react-router'
import { LoginPage } from './pages/login.tsx'
import { SessionProvider } from './lib/session.tsx'
import { useSession } from './lib/session-context.ts'

const SECTIONS: NavSection[] = [
  {
    label: 'Workspace',
    items: [
      { path: '/', label: 'Home', icon: Home },
      { path: '/security', label: 'Account security', icon: ShieldCheck },
    ],
  },
]

function Home_() {
  const { user } = useSession()
  return (
    <>
      <PageHeader title={`Hello, ${user?.display_name ?? ''}`} description="Your workspace is being built. Sign-in and sessions work today; messaging, mail and meetings are planned." />
      <Card className="max-w-xl">
        <MessageSquare className="mb-3 size-6 text-accent" aria-hidden="true" />
        <p className="font-bold">Nothing here yet</p>
        <p className="mt-1 text-sm text-text-muted">Channels and conversations will appear here once the messaging module ships.</p>
      </Card>
    </>
  )
}

function Security() {
  const { user, signOut } = useSession()
  return (
    <>
      <PageHeader title="Account security" description="Sign-in methods and active sessions." />
      <Card className="max-w-xl">
        <p className="text-sm text-text-muted">Signed in as</p>
        <p className="font-bold">{user?.email}</p>
        <Button variant="secondary" size="sm" className="mt-4" onClick={() => void signOut()}>
          Sign out
        </Button>
      </Card>
    </>
  )
}

function Protected() {
  const { user, loading, signOut } = useSession()
  const location = useLocation()
  if (loading) return <BrandLoader label="KSocial" />
  if (!user) return <Navigate to={`/login?returnTo=${encodeURIComponent(location.pathname)}`} replace />
  return (
    <Shell brand="KSocial" sections={SECTIONS} user={{ name: user.display_name, detail: user.email }} onSignOut={() => void signOut()}>
      <Routes>
        <Route index element={<Home_ />} />
        <Route path="security" element={<Security />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </Shell>
  )
}

export function App() {
  return (
    <SessionProvider>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route path="/*" element={<Protected />} />
      </Routes>
    </SessionProvider>
  )
}
