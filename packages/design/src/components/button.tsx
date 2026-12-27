import type { ButtonHTMLAttributes } from 'react'

type Variant = 'primary' | 'secondary' | 'ghost' | 'danger'
type Size = 'sm' | 'md'

// Primary uses --cta (the accent darkened to carry white text), never --accent.
const VARIANTS: Record<Variant, string> = {
  primary:
    'bg-[var(--cta,#d63a00)] text-white shadow-[inset_0_1px_0_rgb(255_255_255/0.35),0_10px_24px_-10px_#d63a00] hover:-translate-y-0.5 active:scale-[0.97]',
  secondary: 'border border-line bg-surface text-text hover:border-accent hover:bg-surface-muted',
  ghost: 'border border-transparent bg-transparent text-text-muted hover:bg-surface-muted hover:text-text',
  danger:
    'border border-red-600/40 bg-red-600/10 text-red-700 hover:bg-red-600 hover:text-white dark:text-red-300',
}

const SIZES: Record<Size, string> = {
  sm: 'h-9 px-3.5 text-xs',
  md: 'h-11 px-5 text-sm',
}

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant
  size?: Size
  loading?: boolean
}

export function Button({
  variant = 'primary',
  size = 'md',
  loading = false,
  disabled,
  className = '',
  type = 'button',
  children,
  ...props
}: ButtonProps) {
  return (
    <button
      type={type}
      disabled={disabled || loading}
      aria-busy={loading || undefined}
      className={`inline-flex items-center justify-center gap-2 rounded-full font-bold transition duration-150 disabled:cursor-not-allowed disabled:opacity-50 ${VARIANTS[variant]} ${SIZES[size]} ${className}`}
      {...props}
    >
      {children}
    </button>
  )
}
