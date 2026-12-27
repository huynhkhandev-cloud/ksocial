import type { HTMLAttributes } from 'react'

/** In-app card: translucent inside .app-main, solid elsewhere. */
export function Card({ className = '', ...props }: HTMLAttributes<HTMLDivElement>) {
  return <div {...props} className={`rounded-2xl border border-line bg-surface p-5 ${className}`} />
}
