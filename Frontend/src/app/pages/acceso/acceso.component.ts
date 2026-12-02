import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import { Ciudad, Rol } from '../../core/models/api.models';

@Component({
  selector: 'app-acceso',
  standalone: true,
  imports: [FormsModule],
  template: `
    <div class="page-container">
      <div class="acceso-grid">
        <div class="acceso-hero">
          <span class="pill-badge">Museo virtual</span>
          <h1 class="acceso-title">Arte para recorrer desde cualquier lugar</h1>
          <p class="acceso-subtitle">
            Explora la colección, visita exposiciones y adquiere obras desde Lucem Museum.
          </p>

          @if (auth.isAuthenticated()) {
            <div class="card session-card">
              <div class="session-header">
                <div>
                  <span class="pill-badge success">Sesión JWT Activa</span>
                  <h3 class="serif" style="margin: 10px 0 4px;">{{ auth.currentUser()?.nombreCompleto }}</h3>
                  <p style="margin: 0; color: var(--text-secondary); font-size: 13px;">
                    {{ auth.currentUser()?.correo }} · Rol: <strong>{{ auth.currentUser()?.rol }}</strong>
                  </p>
                </div>
                <button class="btn btn-danger btn-sm" (click)="cerrarSesion()">Cerrar sesión</button>
              </div>
            </div>
          }
        </div>

        <div class="card auth-card">
          @if (!modoRegistro()) {
            <h2 class="card-title">Iniciar sesión</h2>

            @if (errorMsg()) {
              <div class="alert alert-error">{{ errorMsg() }}</div>
            }
            @if (successMsg()) {
              <div class="alert alert-success">{{ successMsg() }}</div>
            }

            <form (ngSubmit)="iniciarSesion()" class="auth-form">
              <div class="form-group">
                <label class="form-label">Usuario o correo electrónico</label>
                <input
                  type="text"
                  class="form-control"
                  [(ngModel)]="loginCorreo"
                  name="loginCorreo"
                  placeholder="admin o nombre@correo.com"
                  required
                />
              </div>

              <div class="form-group">
                <label class="form-label">Contraseña</label>
                <input
                  type="password"
                  class="form-control"
                  [(ngModel)]="loginContrasena"
                  name="loginContrasena"
                  placeholder="••••••••"
                  required
                />
              </div>

              <div class="auth-actions">
                <button type="submit" class="btn btn-primary" [disabled]="loading()">
                  {{ loading() ? 'Validando...' : 'Entrar' }}
                </button>
                <button type="button" class="btn btn-outline" (click)="toggleModo(true)">
                  Crear cuenta
                </button>
              </div>
            </form>

            <div class="demo-accounts">
              <span class="form-label" style="display: block; margin-bottom: 8px;">Cuentas de prueba rápidas:</span>
              <div class="demo-btns">
                <button type="button" class="btn btn-outline btn-sm" (click)="usarDemo('admin', 'admin123')">Admin (admin)</button>
                <button type="button" class="btn btn-outline btn-sm" (click)="usarDemo('admin@lucem.hn', 'Admin123!')">Admin (lucem)</button>
                <button type="button" class="btn btn-outline btn-sm" (click)="usarDemo('curador@lucem.hn', 'Curador123!')">Curador</button>
                <button type="button" class="btn btn-outline btn-sm" (click)="usarDemo('ana.reyes@correo.com', 'Visitante123!')">Visitante / Cliente</button>
              </div>
            </div>
          } @else {
            <h2 class="card-title">Crear cuenta</h2>

            @if (errorMsg()) {
              <div class="alert alert-error">{{ errorMsg() }}</div>
            }

            <form (ngSubmit)="registrar()" class="auth-form">
              <div class="grid-2" style="gap: 12px;">
                <div class="form-group">
                  <label class="form-label">Primer nombre *</label>
                  <input type="text" class="form-control" [(ngModel)]="reg.pnombre" name="pnombre" required />
                </div>
                <div class="form-group">
                  <label class="form-label">Segundo nombre</label>
                  <input type="text" class="form-control" [(ngModel)]="reg.snombre" name="snombre" />
                </div>
                <div class="form-group">
                  <label class="form-label">Primer apellido *</label>
                  <input type="text" class="form-control" [(ngModel)]="reg.papellido" name="papellido" required />
                </div>
                <div class="form-group">
                  <label class="form-label">Segundo apellido</label>
                  <input type="text" class="form-control" [(ngModel)]="reg.sapellido" name="sapellido" />
                </div>
              </div>

              <div class="grid-2" style="gap: 12px;">
                <div class="form-group">
                  <label class="form-label">Teléfono</label>
                  <input type="text" class="form-control" [(ngModel)]="reg.telefono" name="telefono" placeholder="9999-0000" />
                </div>
                <div class="form-group">
                  <label class="form-label">Ciudad</label>
                  <select class="form-control" [(ngModel)]="reg.idCiudad" name="idCiudad">
                    <option [ngValue]="null">Seleccionar ciudad</option>
                    @for (c of ciudades(); track c.idCiudad) {
                      <option [ngValue]="c.idCiudad">{{ c.nombre }}</option>
                    }
                  </select>
                </div>
              </div>

              <div class="form-group">
                <label class="form-label">Correo electrónico *</label>
                <input type="email" class="form-control" [(ngModel)]="reg.correo" name="regCorreo" placeholder="nombre@correo.com" required />
              </div>

              <div class="grid-2" style="gap: 12px;">
                <div class="form-group">
                  <label class="form-label">Contraseña *</label>
                  <input type="password" class="form-control" [(ngModel)]="reg.contrasena" name="regContrasena" required />
                </div>
                <div class="form-group">
                  <label class="form-label">Tipo de cuenta (Rol)</label>
                  <select class="form-control" [(ngModel)]="reg.idRol" name="idRol">
                    @for (r of roles(); track r.idRol) {
                      <option [ngValue]="r.idRol">{{ r.nombre }}</option>
                    }
                  </select>
                </div>
              </div>

              <div class="auth-actions">
                <button type="submit" class="btn btn-primary" [disabled]="loading()">
                  {{ loading() ? 'Registrando...' : 'Registrarme' }}
                </button>
                <button type="button" class="btn btn-outline" (click)="toggleModo(false)">
                  Ya tengo cuenta
                </button>
              </div>
            </form>
          }
        </div>
      </div>
    </div>
  `,
  styles: [`
    .acceso-grid {
      display: grid;
      grid-template-columns: 1.05fr 1fr;
      gap: 44px;
      align-items: center;
      min-height: 440px;
    }
    .acceso-title {
      font-size: 42px;
      line-height: 1.12;
      margin: 16px 0 14px;
    }
    .acceso-subtitle {
      color: var(--text-secondary);
      font-size: 15px;
      max-width: 440px;
    }
    .session-card {
      margin-top: 24px;
    }
    .session-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 16px;
    }
    .auth-form {
      display: flex;
      flex-direction: column;
      gap: 16px;
    }
    .auth-actions {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 12px;
      margin-top: 4px;
    }
    .demo-accounts {
      margin-top: 18px;
      padding-top: 14px;
      border-top: 1px solid var(--border-color);
    }
    .demo-btns {
      display: flex;
      gap: 8px;
      flex-wrap: wrap;
    }
    @media (max-width: 860px) {
      .acceso-grid { grid-template-columns: 1fr; }
      .acceso-title { font-size: 32px; }
    }
  `]
})
export class AccesoComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);
  private readonly router = inject(Router);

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

  toggleModo(registro: boolean): void {
    this.modoRegistro.set(registro);
    this.errorMsg.set('');
    this.successMsg.set('');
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
        this.router.navigate(['/catalogo']);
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
        this.router.navigate(['/catalogo']);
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
}
