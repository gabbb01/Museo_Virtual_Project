import { Injectable, inject, signal } from '@angular/core';
import { Router } from '@angular/router';

export type ToastType = 'success' | 'error' | 'info' | 'warning';

export interface ToastAction {
  label: string;
  /** Si se indica, el botón navega a esta ruta. */
  route?: string;
  /** Si es true, el botón abre el menú de inicio de sesión del encabezado. */
  login?: boolean;
}

export interface Toast {
  id: number;
  type: ToastType;
  title?: string;
  message: string;
  action?: ToastAction;
  /** Milisegundos antes de desaparecer solo. */
  duration: number;
}

type ToastOptions = Partial<Pick<Toast, 'title' | 'action' | 'duration'>>;

/** Notificaciones emergentes del sitio (reemplazan a los alert() del navegador). */
@Injectable({ providedIn: 'root' })
export class ToastService {
  private readonly router = inject(Router);
  private nextId = 1;
  private readonly timers = new Map<number, ReturnType<typeof setTimeout>>();
  private readonly _toasts = signal<Toast[]>([]);

  readonly toasts = this._toasts.asReadonly();

  /** Cada vez que sube, el encabezado abre el menú de inicio de sesión. */
  readonly loginRequested = signal(0);

  success(message: string, options: ToastOptions = {}): void {
    this.show('success', message, options);
  }

  error(message: string, options: ToastOptions = {}): void {
    this.show('error', message, { duration: 7000, ...options });
  }

  info(message: string, options: ToastOptions = {}): void {
    this.show('info', message, options);
  }

  warning(message: string, options: ToastOptions = {}): void {
    this.show('warning', message, options);
  }

  /** Aviso estándar para acciones que requieren una cuenta, con botón para iniciar sesión. */
  requireLogin(message: string): void {
    this.show('warning', message, {
      title: 'Inicia sesión primero',
      action: { label: 'Iniciar sesión', login: true },
      duration: 7000
    });
  }

  dismiss(id: number): void {
    const timer = this.timers.get(id);
    if (timer) {
      clearTimeout(timer);
      this.timers.delete(id);
    }
    this._toasts.update((list) => list.filter((t) => t.id !== id));
  }

  runAction(toast: Toast): void {
    if (toast.action?.login) {
      this.loginRequested.update((n) => n + 1);
    } else if (toast.action?.route) {
      this.router.navigateByUrl(toast.action.route);
    }
    this.dismiss(toast.id);
  }

  private show(type: ToastType, message: string, options: ToastOptions): void {
    // Si ya hay un aviso idéntico en pantalla, se reemplaza para no apilar repetidos.
    const repetido = this._toasts().find((t) => t.type === type && t.message === message);
    if (repetido) this.dismiss(repetido.id);

    const toast: Toast = {
      id: this.nextId++,
      type,
      message,
      title: options.title,
      action: options.action,
      duration: options.duration ?? 5000
    };

    // Máximo 3 a la vez: se descarta el más antiguo
    const actuales = this._toasts();
    if (actuales.length >= 3) this.dismiss(actuales[0].id);

    this._toasts.update((list) => [...list, toast]);
    this.timers.set(toast.id, setTimeout(() => this.dismiss(toast.id), toast.duration));
  }
}
