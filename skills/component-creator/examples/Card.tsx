import clsx from 'clsx';
import styles from './Card.module.css';

// ─── Root ────────────────────────────────────────────────────────────────

export type CardProps = {
  /** Visual elevation. */
  elevation?: 'flat' | 'raised' | 'overlay';
  /** Make the whole card a focusable link/button. */
  asLink?: { href: string } | { onClick: () => void };
  children: React.ReactNode;
} & Omit<React.HTMLAttributes<HTMLElement>, 'children'>;

function CardRoot({ elevation = 'raised', asLink, className, children, ...rest }: CardProps) {
  const classes = clsx(styles.root, styles[`root--${elevation}`], className);

  if (asLink && 'href' in asLink) {
    return (
      <a className={classes} href={asLink.href} {...(rest as React.AnchorHTMLAttributes<HTMLAnchorElement>)}>
        {children}
      </a>
    );
  }
  if (asLink && 'onClick' in asLink) {
    return (
      <button type="button" className={classes} onClick={asLink.onClick} {...(rest as React.ButtonHTMLAttributes<HTMLButtonElement>)}>
        {children}
      </button>
    );
  }
  return (
    <article className={classes} {...rest}>
      {children}
    </article>
  );
}

// ─── Sub-components ──────────────────────────────────────────────────────

function Header({ className, children, ...rest }: React.HTMLAttributes<HTMLElement>) {
  return <header className={clsx(styles.header, className)} {...rest}>{children}</header>;
}

function Title({ as: As = 'h2', className, children, ...rest }: { as?: 'h2' | 'h3' | 'h4' } & React.HTMLAttributes<HTMLHeadingElement>) {
  return <As className={clsx(styles.title, className)} {...rest}>{children}</As>;
}

function Subtitle({ className, children, ...rest }: React.HTMLAttributes<HTMLParagraphElement>) {
  return <p className={clsx(styles.subtitle, className)} {...rest}>{children}</p>;
}

function Actions({ className, children, ...rest }: React.HTMLAttributes<HTMLDivElement>) {
  return <div className={clsx(styles.actions, className)} {...rest}>{children}</div>;
}

function Body({ className, children, ...rest }: React.HTMLAttributes<HTMLDivElement>) {
  return <div className={clsx(styles.body, className)} {...rest}>{children}</div>;
}

function Footer({ className, children, ...rest }: React.HTMLAttributes<HTMLElement>) {
  return <footer className={clsx(styles.footer, className)} {...rest}>{children}</footer>;
}

// ─── Public surface ──────────────────────────────────────────────────────

export const Card = Object.assign(CardRoot, {
  Header,
  Title,
  Subtitle,
  Actions,
  Body,
  Footer,
});
