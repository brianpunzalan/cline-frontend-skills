import { forwardRef } from 'react';
import clsx from 'clsx';
import styles from './Button.module.css';

type CommonProps = {
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger';
  size?: 'sm' | 'md' | 'lg';
  isLoading?: boolean;
  iconStart?: React.ReactNode;
  iconEnd?: React.ReactNode;
  children: React.ReactNode;
};

type ButtonAsButton = CommonProps & {
  as?: 'button';
  href?: never;
} & Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, keyof CommonProps>;

type ButtonAsLink = CommonProps & {
  as: 'a';
  href: string;
} & Omit<React.AnchorHTMLAttributes<HTMLAnchorElement>, keyof CommonProps>;

export type ButtonProps = ButtonAsButton | ButtonAsLink;

/**
 * Button — primary call-to-action element.
 *
 * Renders as `<button>` by default; pass `as="a"` and `href` for navigation.
 *
 * @example
 * <Button variant="primary" onClick={onSave}>Save</Button>
 * <Button as="a" href="/orders" variant="secondary">View orders</Button>
 */
export const Button = forwardRef<HTMLButtonElement | HTMLAnchorElement, ButtonProps>(
  function Button(props, ref) {
    const {
      variant = 'primary',
      size = 'md',
      isLoading = false,
      iconStart,
      iconEnd,
      className,
      children,
      ...rest
    } = props;

    const classes = clsx(
      styles.root,
      styles[`root--${variant}`],
      styles[`root--${size}`],
      isLoading && styles['root--loading'],
      className,
    );

    if (props.as === 'a') {
      const { as: _, ...anchorRest } = rest as Omit<ButtonAsLink, keyof CommonProps>;
      return (
        <a
          ref={ref as React.Ref<HTMLAnchorElement>}
          className={classes}
          aria-busy={isLoading || undefined}
          {...anchorRest}
        >
          {iconStart && <span className={styles.icon} aria-hidden>{iconStart}</span>}
          <span className={styles.label}>{children}</span>
          {iconEnd && <span className={styles.icon} aria-hidden>{iconEnd}</span>}
        </a>
      );
    }

    const { as: _, disabled, ...buttonRest } = rest as Omit<ButtonAsButton, keyof CommonProps>;
    return (
      <button
        ref={ref as React.Ref<HTMLButtonElement>}
        type={buttonRest.type ?? 'button'}
        className={classes}
        disabled={disabled || isLoading}
        aria-busy={isLoading || undefined}
        {...buttonRest}
      >
        {iconStart && <span className={styles.icon} aria-hidden>{iconStart}</span>}
        <span className={styles.label}>{children}</span>
        {iconEnd && <span className={styles.icon} aria-hidden>{iconEnd}</span>}
        {isLoading && <span className={styles.spinner} aria-hidden />}
      </button>
    );
  },
);
