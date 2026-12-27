import type { ReactNode } from 'react'

export function PageHeader({ title, description, actions }: { title: string; description?: string; actions?: ReactNode }) {
  return (
    <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
      <div className="min-w-0">
        <h1 className="text-4xl font-extrabold tracking-tighter text-balance md:text-5xl">{title}</h1>
        {description ? <p className="mt-2 max-w-2xl text-pretty text-text-muted">{description}</p> : null}
      </div>
      {actions}
    </div>
  )
}
