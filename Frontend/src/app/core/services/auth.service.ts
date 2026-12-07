import { Injectable, computed, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { Observable, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  LoginRequest,
  LoginResponse,
  PerfilUsuarioResponse,
  RegistroRequest,
  RegistroResponse
} from '../models/api.models';

const TOKEN_KEY = 'lucem_jwt_token';
const USER_KEY = 'lucem_user_session';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);
  private readonly router = inject(Router);
  private readonly baseUrl = `${environment.apiUrl}/auth`;

  private readonly _currentUser = signal<LoginResponse | null>(this.loadStoredSession());

  readonly currentUser = this._currentUser.asReadonly();
  readonly isAuthenticated = computed(() => {
    const user = this._currentUser();
    if (!user?.token) return false;
    return !this.isTokenExpired(user.expiracion);
  });
  readonly userRole = computed(() => this._currentUser()?.rol ?? '');
  readonly isAdmin = computed(() => {
    const role = this.userRole().toLowerCase();
    return role === 'administrador' || role === 'gestor de tienda';
  });
  readonly isCurador = computed(() => {
    const role = this.userRole().toLowerCase();
    return role === 'administrador' || role === 'curador jefe' || role === 'curador asociado';
  });

  login(request: LoginRequest): Observable<LoginResponse> {
    return this.http.post<LoginResponse>(`${this.baseUrl}/login`, request).pipe(
      tap((res) => this.saveSession(res))
    );
  }

  registro(request: RegistroRequest): Observable<RegistroResponse> {
    return this.http.post<RegistroResponse>(`${this.baseUrl}/registro`, request).pipe(
      tap((res) => {
        const session: LoginResponse = {
          idPersona: res.idPersona,
          nombreCompleto: res.nombreCompleto,
          correo: res.correo,
          rol: res.rol,
          fechaRegistro: new Date().toISOString(),
          token: res.token,
          expiracion: res.expiracion
        };
        this.saveSession(session);
      })
    );
  }

  getPerfil(): Observable<PerfilUsuarioResponse> {
    return this.http.get<PerfilUsuarioResponse>(`${this.baseUrl}/me`);
  }

  getToken(): string | null {
    const token = localStorage.getItem(TOKEN_KEY);
    const user = this._currentUser();
    if (!token || (user && this.isTokenExpired(user.expiracion))) {
      return null;
    }
    return token;
  }

  hasAnyRole(roles: string[]): boolean {
    if (!this.isAuthenticated()) return false;
    const current = this.userRole().toLowerCase();
    return roles.some((r) => r.toLowerCase() === current);
  }

  logout(redirectToLogin = false): void {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    this._currentUser.set(null);
    if (redirectToLogin) {
      this.router.navigate(['/acceso']);
    }
  }

  private saveSession(session: LoginResponse): void {
    localStorage.setItem(TOKEN_KEY, session.token);
    localStorage.setItem(USER_KEY, JSON.stringify(session));
    this._currentUser.set(session);
  }

  private loadStoredSession(): LoginResponse | null {
    try {
      const raw = localStorage.getItem(USER_KEY);
      if (!raw) return null;
      const parsed = JSON.parse(raw) as LoginResponse;
      if (this.isTokenExpired(parsed.expiracion)) {
        localStorage.removeItem(TOKEN_KEY);
        localStorage.removeItem(USER_KEY);
        return null;
      }
      return parsed;
    } catch {
      return null;
    }
  }

  private isTokenExpired(expiracion?: string): boolean {
    if (!expiracion) return true;
    const expTime = new Date(expiracion).getTime();
    return Number.isNaN(expTime) || Date.now() >= expTime;
  }

  loginConGoogle(idToken: string): Observable<LoginResponse> {
  return this.http.post<LoginResponse>(`${this.baseUrl}/google`, { idToken }).pipe(
    tap((res) => this.saveSession(res)));
  }
}
