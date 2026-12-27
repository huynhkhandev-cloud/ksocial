import { LogOut, Menu, PanelLeft, X, type LucideIcon } from 'lucide-react'
import { LayoutGroup, motion, useReducedMotion } from 'motion/react'
import { useState, type ReactNode } from 'react'
import { NavLink, Outlet } from 'react-router'
import { ThemeSwitch } from './theme-switch'
import { Wallpaper } from './wallpaper'

export interface NavItem {
  path: string
  label: string
  icon: LucideIcon
}

export interface NavSection {
  label: string
  items: NavItem[]
}

export interface ShellUser {
  name: string
  detail: string
}

const RAIL_KEY = 'ksocial.sidebar.collapsed'

function readRail(): boolean {
  try {
    return window.localStorage.getItem(RAIL_KEY) === 'true'
  } catch {
    return false
  }
}

function Sidebar({
  brand,
  sections,
  user,
  collapsed,
  onToggle,
  onNavigate,
}: {
  brand: string
  sections: NavSection[]
  user?: ShellUser
  collapsed: boolean
  onToggle: () => void
  onNavigate: () => void
}) {
  const reduce = useReducedMotion()
  return (
    <div className="side-panel app-glass flex h-full flex-col">
      <div className="side-head flex items-center gap-2.5 px-4 pt-4 pb-3">
        <div className="side-brand flex min-w-0 flex-1 items-center gap-2.5">
          <img src="/favicon.svg" alt="" width={34} height={34} className="rounded-full" />
          <span className="side-text leading-tight">
            <span className="block text-lg font-extrabold tracking-tight">{brand}</span>
            <span className="side-muted block text-[11px] font-semibold">by Kworks</span>
          </span>
        </div>
        <button
          type="button"
          onClick={onToggle}
          aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          className="side-toggle side-hover relative hidden size-10 shrink-0 place-items-center rounded-xl lg:grid"
        >
          <img src="/favicon.svg" alt="" width={32} height={32} className="side-toggle-logo rounded-full" />
          <PanelLeft className="side-toggle-icon size-5" strokeWidth={1.7} aria-hidden="true" />
        </button>
      </div>

      <nav aria-label="Main" className="min-h-0 flex-1 overflow-y-auto px-3 py-2">
        <LayoutGroup>
          {sections.map((section) => (
            <div key={section.label} className="side-section">
              <p className="side-text side-faint px-3 pb-2 text-[11px] font-bold tracking-wide">{section.label}</p>
              <ul className="grid gap-1">
                {section.items.map(({ path, label, icon: Icon }) => (
                  <li key={path}>
                    <NavLink
                      to={path}
                      end={path === '/'}
                      onClick={onNavigate}
                      title={collapsed ? label : undefined}
                      className={({ isActive }) =>
                        `side-link relative isolate flex h-11 items-center gap-3 rounded-2xl px-3 text-sm ${
                          isActive ? 'is-active font-bold' : 'side-hover font-medium'
                        }`
                      }
                    >
                      {({ isActive }) => (
                        <>
                          {isActive ? (
                            <motion.span
                              layoutId="side-active"
                              transition={reduce ? { duration: 0 } : { type: 'spring', stiffness: 420, damping: 36 }}
                              className="side-active absolute inset-0 -z-10 rounded-2xl"
                            />
                          ) : null}
                          <Icon aria-hidden="true" className="size-5 shrink-0" strokeWidth={isActive ? 2.1 : 1.7} />
                          <span className="side-text truncate">{label}</span>
                        </>
                      )}
                    </NavLink>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </LayoutGroup>
      </nav>

      {user ? (
        <div className="side-user m-3 flex items-center gap-3 rounded-xl p-2">
          <span className="grid size-9 shrink-0 place-items-center rounded-full bg-[var(--cta,#d63a00)] text-sm font-extrabold text-white">
            {user.name.slice(0, 1).toUpperCase()}
          </span>
          <span className="side-text min-w-0 leading-tight">
            <span className="block truncate text-[13px] font-bold">{user.name}</span>
            <span className="side-muted block truncate text-[11px]">{user.detail}</span>
          </span>
        </div>
      ) : null}
    </div>
  )
}

/** Signed-in frame: wallpaper, floating glass sidebar, glass header and the page outlet. */
export function Shell({
  brand,
  sections,
  user,
  onSignOut,
  headerSlot,
  children,
}: {
  brand: string
  sections: NavSection[]
  user?: ShellUser
  onSignOut?: () => void
  headerSlot?: ReactNode
  children?: ReactNode
}) {
  const [menuOpen, setMenuOpen] = useState(false)
  const [rail, setRail] = useState(readRail)
  const toggleRail = () => {
    try {
      window.localStorage.setItem(RAIL_KEY, String(!rail))
    } catch {
      // The rail state lasts for this visit only.
    }
    setRail(!rail)
  }
  const closeMenu = () => setMenuOpen(false)
  const iconButton = 'grid size-10 shrink-0 place-items-center rounded-full border border-line bg-surface hover:bg-surface-muted'

  return (
    <div className="app-shell glass-scope flex min-h-dvh">
      <Wallpaper />
      <aside
        data-collapsed={rail}
        className={`side-frame fixed inset-y-0 left-0 z-20 shrink-0 p-3 lg:sticky lg:top-0 lg:block lg:h-dvh ${menuOpen ? 'block' : 'hidden'}`}
      >
        <Sidebar brand={brand} sections={sections} user={user} collapsed={rail} onToggle={toggleRail} onNavigate={closeMenu} />
      </aside>
      {menuOpen ? (
        <button type="button" aria-label="Close menu" onClick={closeMenu} className="fixed inset-0 z-10 bg-black/40 lg:hidden" />
      ) : null}
      <div className="relative flex min-w-0 flex-1 flex-col">
        <header className="app-glass sticky top-2 z-[9] mx-2 mt-2 flex h-16 items-center justify-between gap-2 rounded-[24px] px-2 sm:top-3 sm:mx-3 sm:mt-3 sm:h-[76px] sm:px-4 lg:ml-0">
          <button
            type="button"
            aria-label={menuOpen ? 'Close navigation' : 'Open navigation'}
            aria-expanded={menuOpen}
            onClick={() => setMenuOpen(!menuOpen)}
            className={`${iconButton} lg:hidden`}
          >
            {menuOpen ? <X className="size-4" /> : <Menu className="size-4" />}
          </button>
          <div className="flex min-w-0 flex-1 items-center justify-end gap-2 sm:gap-3">
            {headerSlot}
            <ThemeSwitch />
            {onSignOut ? (
              <button type="button" onClick={onSignOut} aria-label="Sign out" className={iconButton}>
                <LogOut className="size-4" aria-hidden="true" />
              </button>
            ) : null}
          </div>
        </header>
        <main className="app-main w-full min-w-0 px-4 py-8 sm:px-7 lg:pl-4">{children ?? <Outlet />}</main>
      </div>
    </div>
  )
}
