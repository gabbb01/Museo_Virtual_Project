import { Component, HostListener, computed, effect, inject, signal, untracked } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from './core/services/auth.service';
import { CartService } from './core/services/cart.service';
import { ThemeService } from './core/services/theme.service';
import { AmbientAudioService } from './core/services/ambient-audio.service';
import { ToastService } from './core/services/toast.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, RouterLink, RouterLinkActive, FormsModule],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  private readonly router = inject(Router);
  readonly auth = inject(AuthService);
  readonly cart = inject(CartService);
  readonly theme = inject(ThemeService);
  readonly ambientAudio = inject(AmbientAudioService);
  readonly toast = inject(ToastService);

  /** Cuando un aviso pide iniciar sesión, se abre el menú de inicio de sesión. */
  private readonly _abrirLoginPedido = effect(() => {
    if (this.toast.loginRequested() > 0) {
      untracked(() => {
        this.menuAbierto.set(false);
        this.errorLogin.set('');
        this.usuarioAbierto.set(true);
      });
    }
  });
  onVolumeInput(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.ambientAudio.setVolume(Number(input.value));
    }

  /** Menú hamburguesa (panel lateral) abierto o cerrado. */
  readonly menuAbierto = signal(false);
  /** Menú del icono de usuario abierto o cerrado. */
  readonly usuarioAbierto = signal(false);

  readonly entrando = signal(false);
  readonly mostrarContrasena = signal(false);
  readonly errorLogin = signal('');
  loginCorreo = '';
  loginContrasena = '';

  /** Modo admin: administrador, gestor de tienda o curadores. */
  readonly esPersonal = computed(() => this.auth.isAdmin() || this.auth.isCurador());

  toggleMenu(): void {
    this.usuarioAbierto.set(false);
    this.menuAbierto.update((v) => !v);
  }

  toggleUsuario(): void {
    this.menuAbierto.set(false);
    this.errorLogin.set('');
    this.usuarioAbierto.update((v) => !v);
  }

  cerrarTodo(): void {
    this.menuAbierto.set(false);
    this.usuarioAbierto.set(false);
    this.mostrarContrasena.set(false);
  }

  @HostListener('document:keydown.escape')
  onEscape(): void {
    this.cerrarTodo();
  }

  iniciarSesion(): void {
    if (!this.loginCorreo.trim() || !this.loginContrasena) {
      this.errorLogin.set('Escribe tu usuario o correo y tu contraseña.');
      return;
    }
    this.entrando.set(true);
    this.errorLogin.set('');

    this.auth.login({ correo: this.loginCorreo.trim(), contrasena: this.loginContrasena }).subscribe({
      next: () => {
        this.entrando.set(false);
        this.loginCorreo = '';
        this.loginContrasena = '';
        this.cerrarTodo();
      },
      error: (err) => {
        this.entrando.set(false);
        this.errorLogin.set(err.error?.message || 'Correo o contraseña incorrectos.');
      }
    });
  }

  cerrarSesion(): void {
    this.auth.logout();
    this.cerrarTodo();
    this.router.navigate(['/inicio']);
  }
}
