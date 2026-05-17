import { createContext, useCallback, useContext, useEffect, useLayoutEffect, useState } from 'react';

export type ThemeName = 'light' | 'dark';

type ThemeContextValue = {
  theme: ThemeName;
  setTheme: (theme: ThemeName | 'system') => void;
};

const ThemeContext = createContext<ThemeContextValue | null>(null);

const STORAGE_KEY = 'yourco.theme';

function getInitialTheme(): ThemeName {
  if (typeof window === 'undefined') return 'light';
  const stored = localStorage.getItem(STORAGE_KEY);
  if (stored === 'light' || stored === 'dark') return stored;
  return matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
}

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setThemeState] = useState<ThemeName>(getInitialTheme);

  // Sync data-theme to <html> synchronously to avoid flash
  useLayoutEffect(() => {
    document.documentElement.setAttribute('data-theme', theme);
  }, [theme]);

  // Track OS preference for users who haven't explicitly chosen
  useEffect(() => {
    const mq = matchMedia('(prefers-color-scheme: dark)');
    const onChange = (e: MediaQueryListEvent) => {
      if (!localStorage.getItem(STORAGE_KEY)) {
        setThemeState(e.matches ? 'dark' : 'light');
      }
    };
    mq.addEventListener('change', onChange);
    return () => mq.removeEventListener('change', onChange);
  }, []);

  const setTheme = useCallback((next: ThemeName | 'system') => {
    if (next === 'system') {
      localStorage.removeItem(STORAGE_KEY);
      setThemeState(matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
      return;
    }
    localStorage.setItem(STORAGE_KEY, next);
    setThemeState(next);
  }, []);

  return (
    <ThemeContext.Provider value={{ theme, setTheme }}>
      {children}
    </ThemeContext.Provider>
  );
}

export function useTheme(): ThemeContextValue {
  const ctx = useContext(ThemeContext);
  if (!ctx) throw new Error('useTheme must be used within <ThemeProvider>');
  return ctx;
}

/*
 * For SSR / static generation, drop this <script> in the document <head>
 * BEFORE any stylesheet:
 *
 * <script>
 *   (function () {
 *     try {
 *       var t = localStorage.getItem('yourco.theme');
 *       if (!t) t = matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
 *       document.documentElement.setAttribute('data-theme', t);
 *     } catch (_) {}
 *   })();
 * </script>
 *
 * This avoids the flash-of-incorrect-theme during hydration.
 */
