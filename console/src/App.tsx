import { BrandLoader, Card, PageHeader, Shell, type NavSection } from '@ksocial/design'
import { Building2, KeyRound, LayoutDashboard, ScrollText } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Navigate, Route, Routes, useLocation } from 'react-router'
import { LoginPage } from './pages/login.tsx'
import { SessionProvider } from './lib/session.tsx'
import { useSession } from './lib/session-context.ts'

const SECTIONS: NavSection[] = [
  { label: 'Console', items: [{ path: '/', label: 'Overview', icon: LayoutDashboard }] },
  {
    label: 'Planned',
    items: [
      { path: '/organizations', label: 'Organizations', icon: Building2 },
      { path: '/identity', label: 'Identity providers', icon: KeyRound },
      { path: '/audit', label: 'Audit log', icon: ScrollText },
    ],
  },
]

function Overview() {
  const [health, setHealth] = useState<string>('checking')
  useEffect(() => {
    fetch('/healthz')
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error(String(r.status)))))
      .then((body: { status: string; version: string }) => setHealth(`${body.status} · v${body.version}`))
      .catch(() => setHealth('unreachable'))
  }, [])
  return (
    <>
      <PageHeader title="Overview" description="Operational view of the KSocial API." />
      <Card className="max-w-xl">
        <p className="text-sm text-text-muted">API status</p>
        <p className="font-bold" role="status">{health}</p>
      </Card>
    </>
  )
}

function Planned({ title }: { title: string }) {
  return (
    <>
      <PageHeader title={title} description="Planned. See docs/17-roadmap for scope and order." />
      <Card className="max-w-xl text-sm text-text-muted">Not built yet.</Card>
    </>
  )
}

function Protected() {
  const { user, loading, signOut } = useSession()
  const location = useLocation()
  if (loading) return <BrandLoader label="KSocial Console" />
  if (!user) return <Navigate to={`/login?returnTo=${encodeURIComponent(location.pathname)}`} replace />
  return (
    <Shell brand="Console" sections={SECTIONS} user={{ name: user.display_name, detail: user.email }} onSignOut={() => void signOut()}>
      <Routes>
        <Route index element={<Overview />} />
        <Route path="organizations" element={<Planned title="Organizations" />} />
        <Route path="identity" element={<Planned title="Identity providers" />} />
        <Route path="audit" element={<Planned title="Audit log" />} />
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
