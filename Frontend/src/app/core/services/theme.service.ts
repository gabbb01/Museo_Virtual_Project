import { Injectable, signal } from '@angular/core';

const THEME_KEY = 'lucem_theme_mode';

@Injectable({ providedIn: 'root' })
export class ThemeService {
  readonly isLight = signal<boolean>(this.loadTheme());

  constructor() {
    this.applyTheme(this.isLight());
  }

  toggle(): void {
    const next = !this.isLight();
    this.isLight.set(next);
    localStorage.setItem(THEME_KEY, next ? 'light' : 'dark');
    this.applyTheme(next);
  }

  private applyTheme(light: boolean): void {
    if (typeof document !== 'undefined') {
      document.body.classList.toggle('light-theme', light);
    }
  }

  private loadTheme(): boolean {
    return localStorage.getItem(THEME_KEY) === 'light';
  }
}
