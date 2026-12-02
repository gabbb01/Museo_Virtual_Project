import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import {
  EntradaResponse,
  EventoResponse,
  ExposicionResponse,
  TipoEntrada
} from '../../core/models/api.models';

@Component({
  selector: 'app-eventos',
  standalone: true,
  imports: [FormsModule, DatePipe, DecimalPipe],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Eventos y entradas</h1>
          <p class="page-subtitle">Conferencias, talleres e inauguraciones en línea.</p>
        </div>
      </div>

      <div class="grid-2" style="align-items: start;">
        <div class="events-col">
          @if (loading()) {
            <p style="color: var(--text-secondary);">Cargando eventos...</p>
          } @else {
            @for (ev of eventos(); track ev.idEvento) {
              <div class="card event-card">
                <span class="pill-badge">{{ ev.estado }}</span>
                <h2 class="event-title">{{ ev.titulo }}</h2>
                <p class="event-meta">
                  {{ ev.tipoEvento }} · {{ ev.fechaHoraInicio | date:'dd MMM · h:mm a' }}
                  @if (ev.cupoMaximo) { · Cupo {{ ev.cupoMaximo }} }
                </p>
                <p class="event-desc">{{ ev.descripcion }}</p>
                @if (ev.enlaceTransmision) {
                  <p class="event-link">Enlace privado para quienes tengan entrada: <span>{{ ev.enlaceTransmision }}</span></p>
                }
              </div>
            }
          }
        </div>

        <div class="tickets-col">
          <div class="card">
            <h2 class="card-title">Comprar entrada</h2>

            @if (!auth.isAuthenticated()) {
              <div class="alert alert-info">
                Inicia sesión en <strong>Acceso</strong> para generar entradas con código QR asociadas a tu cuenta.
              </div>
            }

            @if (errorMsg()) {
              <div class="alert alert-error">{{ errorMsg() }}</div>
            }

            @if (entradaGenerada(); as ent) {
              <div class="qr-box">
                <span class="pill-badge success">Entrada generada</span>
                <div class="qr-code-visual">
                  <div class="qr-grid-pattern"></div>
                  <code>{{ ent.codigoQr }}</code>
                </div>
                <p style="margin: 6px 0 0; font-size: 13px;">
                  <strong>{{ ent.tipoEntrada }}</strong> · {{ ent.exposicion }}
                  @if (ent.evento) { · {{ ent.evento }} }
                </p>
                <p style="margin: 2px 0 0; font-size: 12px; color: var(--text-secondary);">
                  Válida para: {{ ent.fechaVisita }}
                </p>
              </div>
            }

            <form (ngSubmit)="comprarEntrada()" class="ticket-form">
              <div class="form-group">
                <label class="form-label">Tipo de entrada</label>
                <select class="form-control" [(ngModel)]="form.idTipoEntrada" name="idTipoEntrada" required>
                  @for (t of tiposEntrada(); track t.idTipoEntrada) {
                    <option [ngValue]="t.idTipoEntrada">
                      {{ t.nombre }} · L {{ t.precio | number:'1.0-2' }}
                    </option>
                  }
                </select>
              </div>

              <div class="form-group">
                <label class="form-label">Exposición</label>
                <select class="form-control" [(ngModel)]="form.idExposicion" name="idExposicion" required>
                  @for (e of exposiciones(); track e.idExposicion) {
                    <option [ngValue]="e.idExposicion">{{ e.titulo }}</option>
                  }
                </select>
              </div>

              <div class="form-group">
                <label class="form-label">Fecha de visita</label>
                <input type="date" class="form-control" [(ngModel)]="form.fechaVisita" name="fechaVisita" required />
              </div>

              <div class="form-group">
                <label class="form-label">Evento (opcional)</label>
                <select class="form-control" [(ngModel)]="form.idEvento" name="idEvento">
                  <option [ngValue]="null">Ninguno</option>
                  @for (ev of eventos(); track ev.idEvento) {
                    <option [ngValue]="ev.idEvento">{{ ev.titulo }}</option>
                  }
                </select>
              </div>

              <div>
                <button type="submit" class="btn btn-primary" [disabled]="saving() || !auth.isAuthenticated()">
                  {{ saving() ? 'Generando...' : 'Generar entrada con código QR' }}
                </button>
              </div>
            </form>
          </div>

          @if (auth.isAuthenticated() && misEntradas().length > 0) {
            <div class="card" style="margin-top: 20px;">
              <h3 class="card-title">Mis entradas</h3>
              <div class="mis-entradas-list">
                @for (item of misEntradas(); track item.idEntrada) {
                  <div class="entrada-row">
                    <div>
                      <strong>{{ item.tipoEntrada }}</strong> — {{ item.exposicion }}
                      <div style="font-size: 12px; color: var(--text-secondary);">
                        Visita: {{ item.fechaVisita }} · QR: <code>{{ item.codigoQr }}</code>
                      </div>
                    </div>
                    <span class="pill-badge" [class.success]="!item.usada">
                      {{ item.usada ? 'Usada' : 'Válida' }}
                    </span>
                  </div>
                }
              </div>
            </div>
          }
        </div>
      </div>
    </div>
  `,
  styles: [`
    .events-col {
      display: flex;
      flex-direction: column;
      gap: 16px;
    }
    .event-title {
      font-family: 'Inter', sans-serif;
      font-size: 17px;
      font-weight: 700;
      margin: 12px 0 4px;
    }
    .event-meta {
      margin: 0 0 12px;
      font-size: 13px;
      color: var(--text-secondary);
    }
    .event-desc {
      margin: 0 0 8px;
      font-size: 13px;
    }
    .event-link {
      margin: 0;
      font-size: 12px;
      color: var(--text-secondary);
    }
    .event-link span {
      color: var(--accent);
    }
    .ticket-form {
      display: flex;
      flex-direction: column;
      gap: 14px;
    }
    .qr-box {
      padding: 14px;
      border-radius: 10px;
      border: 1px solid rgba(52, 211, 153, 0.35);
      background: rgba(52, 211, 153, 0.06);
      margin-bottom: 16px;
      text-align: center;
    }
    .qr-code-visual {
      margin: 10px auto;
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 8px;
    }
    .qr-grid-pattern {
      width: 92px;
      height: 92px;
      background-color: #ffffff;
      padding: 8px;
      border-radius: 8px;
      background-image:
        linear-gradient(90deg, #0b0f17 50%, transparent 50%),
        linear-gradient(#0b0f17 50%, transparent 50%);
      background-size: 14px 14px;
      border: 6px solid #ffffff;
    }
    .mis-entradas-list {
      display: flex;
      flex-direction: column;
      gap: 10px;
    }
    .entrada-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding-bottom: 10px;
      border-bottom: 1px solid var(--border-color);
      gap: 10px;
    }
    .entrada-row:last-child {
      border-bottom: none;
      padding-bottom: 0;
    }
  `]
})
export class EventosComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);

  readonly loading = signal(true);
  readonly saving = signal(false);
  readonly errorMsg = signal('');
  readonly eventos = signal<EventoResponse[]>([]);
  readonly tiposEntrada = signal<TipoEntrada[]>([]);
  readonly exposiciones = signal<ExposicionResponse[]>([]);
  readonly misEntradas = signal<EntradaResponse[]>([]);
  readonly entradaGenerada = signal<EntradaResponse | null>(null);

  form = {
    idTipoEntrada: 1,
    idExposicion: 1,
    idEvento: null as number | null,
    fechaVisita: new Date().toLocaleDateString('en-CA')
  };

  ngOnInit(): void {
    this.api.getEventos().subscribe({
      next: (ev) => {
        this.eventos.set(ev);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
    this.api.getTiposEntrada().subscribe({
      next: (t) => {
        this.tiposEntrada.set(t);
        if (t.length > 0) this.form.idTipoEntrada = t[0].idTipoEntrada;
      }
    });
    this.api.getExposiciones().subscribe({
      next: (e) => {
        this.exposiciones.set(e);
        if (e.length > 0) this.form.idExposicion = e[0].idExposicion;
      }
    });
    if (this.auth.isAuthenticated()) {
      this.cargarMisEntradas();
    }
  }

  cargarMisEntradas(): void {
    this.api.getMisEntradas().subscribe({
      next: (data) => this.misEntradas.set(data)
    });
  }

  comprarEntrada(): void {
    const user = this.auth.currentUser();
    if (!user) return;

    this.saving.set(true);
    this.errorMsg.set('');

    this.api.crearEntrada({
      idTipoEntrada: this.form.idTipoEntrada,
      idUsuario: user.idPersona,
      idExposicion: this.form.idExposicion,
      idEvento: this.form.idEvento,
      fechaVisita: this.form.fechaVisita
    }).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.entradaGenerada.set(res);
        this.cargarMisEntradas();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo generar la entrada.');
      }
    });
  }
}
