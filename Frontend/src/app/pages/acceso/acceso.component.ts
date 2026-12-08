import { Component, OnInit, AfterViewInit, NgZone, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import { Ciudad, Rol } from '../../core/models/api.models';
import { environment } from '../../../environments/environment';

declare const google: any;

@Component({
  selector: 'app-acceso',
  standalone: true,
  imports: [FormsModule],
  templateUrl: './acceso.component.html',
  styleUrl: './acceso.component.css'
})
export class AccesoComponent implements OnInit, AfterViewInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);
  private readonly router = inject(Router);
  private readonly ngZone = inject(NgZone);

  readonly modoRegistro = signal(false);
  readonly loading = signal(false);
  readonly errorMsg = signal('');
  readonly successMsg = signal('');
  readonly roles = signal<Rol[]>([]);
  readonly ciudades = signal<Ciudad[]>([]);

  loginCorreo = '';
  loginContrasena = '';

  reg = {
    pnombre: '',
    snombre: '',
    papellido: '',
    sapellido: '',
    telefono: '',
    idCiudad: null as number | null,
    correo: '',
    contrasena: '',
    idRol: 5
  };

  ngOnInit(): void {
    this.api.getRoles().subscribe({
      next: (r) => {
        this.roles.set(r);
        const visitante = r.find((x) => x.nombre.toLowerCase().includes('visitante'));
        if (visitante) this.reg.idRol = visitante.idRol;
      }
    });
    this.api.getCiudades().subscribe({ next: (c) => this.ciudades.set(c) });
  }

  usarDemo(correo: string, contrasena: string): void {
    this.loginCorreo = correo;
    this.loginContrasena = contrasena;
  }

  iniciarSesion(): void {
    if (!this.loginCorreo || !this.loginContrasena) return;
    this.loading.set(true);
    this.errorMsg.set('');

    this.auth.login({ correo: this.loginCorreo, contrasena: this.loginContrasena }).subscribe({
      next: () => {
        this.loading.set(false);
        this.router.navigate(['/inicio']);
      },
      error: (err) => {
        this.loading.set(false);
        this.errorMsg.set(err.error?.message || 'Correo o contraseña incorrectos.');
      }
    });
  }

  registrar(): void {
    if (!this.reg.pnombre || !this.reg.papellido || !this.reg.correo || !this.reg.contrasena) {
      this.errorMsg.set('Completa los campos obligatorios marcados con *.');
      return;
    }
    this.loading.set(true);
    this.errorMsg.set('');

    this.auth.registro(this.reg).subscribe({
      next: () => {
        this.loading.set(false);
        this.router.navigate(['/inicio']);
      },
      error: (err) => {
        this.loading.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo completar el registro.');
      }
    });
  }

  cerrarSesion(): void {
    this.auth.logout();
    this.successMsg.set('Sesión cerrada correctamente.');
  }

  ngAfterViewInit(): void {
    this.inicializarBotonGoogle();
  }

  toggleModo(registro: boolean): void {
    this.modoRegistro.set(registro);
    this.errorMsg.set('');
    this.successMsg.set('');
    if (!registro) {
      setTimeout(() => this.inicializarBotonGoogle(), 0);
    }
  }

  private inicializarBotonGoogle(): void {
    if (typeof google === 'undefined' || !google?.accounts?.id) {
      setTimeout(() => this.inicializarBotonGoogle(), 200);
      return;
    }

    const contenedor = document.getElementById('google-btn-container');
    if (!contenedor) return;

    contenedor.innerHTML = '';

    google.accounts.id.initialize({
      client_id: environment.googleClientId,
      callback: (response: any) => {
        this.ngZone.run(() => this.procesarGoogleLogin(response.credential));
      }
    });

    google.accounts.id.renderButton(contenedor, {
      theme: 'outline',
      size: 'large',
      text: 'continue_with',
      shape: 'rectangular',
      width: 320
    });
  }

  private procesarGoogleLogin(idToken: string): void {
    if (!idToken) return;
    this.loading.set(true);
    this.errorMsg.set('');

    this.auth.loginConGoogle(idToken).subscribe({
      next: () => {
        this.loading.set(false);
        this.router.navigate(['/inicio']);
      },
      error: (err) => {
        this.loading.set(false);
        this.errorMsg.set(err.error?.message || 'Error al iniciar sesión con Google.');
      }
    });
  }
}
