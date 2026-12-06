import { Component, OnInit, inject, signal } from '@angular/core';
import { DatePipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { MuseoApiService } from '../../core/services/api.service';
import {
  ExposicionResponse,
  ObraEnExposicionResponse,
  RecorridoVirtualResponse
} from '../../core/models/api.models';

@Component({
  selector: 'app-exposiciones',
  standalone: true,
  imports: [DatePipe, RouterLink],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Exposiciones y recorridos</h1>
          <p class="page-subtitle">Entra a una sala virtual o sigue un recorrido guiado.</p>
        </div>
      </div>

      @if (loading()) {
        <p style="color: var(--text-secondary);">Cargando exposiciones...</p>
      } @else if (exposiciones().length === 0) {
        <div class="card">No hay exposiciones registradas.</div>
      } @else {
        <div class="expo-selector">
          @for (expo of exposiciones(); track expo.idExposicion) {
            <button
              type="button"
              class="btn btn-sm"
              [class.btn-primary]="seleccionada()?.idExposicion === expo.idExposicion"
              [class.btn-outline]="seleccionada()?.idExposicion !== expo.idExposicion"
              (click)="seleccionarExpo(expo)"
            >
              {{ expo.titulo }}
            </button>
          }
        </div>

        @if (seleccionada(); as expo) {
          <div class="grid-2" style="align-items: start;">
            <div class="card">
              <div class="expo-banner art-gradient-4">
                @if (expo.imagenUrl) {
                  <img
                    [src]="expo.imagenUrl"
                    [alt]="expo.titulo"
                    referrerpolicy="no-referrer"
                    (error)="ocultarImagen($event)"
                  />
                }
              </div>
              <div class="expo-info-head">
                <div>
                  <h2 class="card-title" style="margin-bottom: 4px;">{{ expo.titulo }}</h2>
                  <p class="expo-meta">
                    {{ expo.salaVirtual }} · {{ expo.fechaInicio | date:'dd MMM' }} – {{ expo.fechaFin ? (expo.fechaFin | date:'dd MMM') : 'Permanente' }}
                    @if (expo.curador) { · Curador: {{ expo.curador }} }
                  </p>
                </div>
                <span class="pill-badge">{{ expo.estado }}</span>
              </div>

              <div class="grid-2" style="gap: 10px; margin-top: 16px;">
                <button type="button" class="btn btn-primary" (click)="salaAbierta.set(!salaAbierta())">
                  {{ salaAbierta() ? 'Cerrar sala' : 'Entrar a la sala' }}
                </button>
                <button type="button" class="btn btn-outline" (click)="cargarRecorridos(expo.idExposicion)">
                  Ver recorridos
                </button>
              </div>

              @if (salaAbierta()) {
                <div class="sala-box">
                  <p style="margin: 0 0 10px; font-size: 13px; color: var(--text-secondary);">
                    Obras exhibidas en {{ expo.salaVirtual }} ({{ obrasSala().length }}):
                  </p>
                  @for (o of obrasSala(); track o.idObra) {
                    <div class="sala-obra-row">
                      <span><strong>{{ o.ordenVisualizacion }}.</strong> <a [routerLink]="['/obras', o.idObra]">{{ o.titulo }}</a></span>
                      <span class="pill-badge accent">{{ o.posicionEnSala || 'Galería' }}</span>
                    </div>
                  }
                </div>
              }
            </div>

            <div class="card">
              @if (recorridos().length === 0) {
                <h2 class="card-title">Recorrido guiado</h2>
                <p style="color: var(--text-secondary);">Esta exposición aún no tiene recorridos configurados.</p>
              } @else {
                @for (rec of recorridos(); track rec.idRecorrido) {
                  <div class="recorrido-block">
                    <h2 class="card-title" style="margin-bottom: 4px;">Recorrido: {{ rec.nombre }}</h2>
                    <p style="color: var(--text-secondary); font-size: 13px; margin: 0 0 16px;">
                      {{ rec.duracionEstimadaMin || 45 }} min · {{ rec.paradas.length }} paradas
                    </p>

                    <div class="paradas-list">
                      @for (p of rec.paradas; track p.idParada; let idx = $index) {
                        <div class="parada-item" [class.parada-activa]="paradaActiva() === idx">
                          <div class="parada-title">
                            <span class="parada-num">{{ p.orden }}</span>
                            <span>{{ p.obraTitulo }}</span>
                          </div>
                          @if (paradaActiva() === idx || idx === 0) {
                            <p class="parada-narracion">{{ p.narracion || 'Narración de la parada' }}</p>
                          }
                        </div>
                      }
                    </div>

                    <div style="margin-top: 16px; display: flex; gap: 10px;">
                      <button type="button" class="btn btn-primary" (click)="avanzarParada(rec.paradas.length)">
                        {{ paradaActiva() === null ? 'Iniciar recorrido' : 'Siguiente parada' }}
                      </button>
                      @if (paradaActiva() !== null) {
                        <button type="button" class="btn btn-outline" (click)="paradaActiva.set(null)">Reiniciar</button>
                      }
                    </div>
                  </div>
                }
              }
            </div>
          </div>
        }
      }
    </div>
  `,
  styles: [`
    .expo-selector {
      display: flex;
      gap: 8px;
      flex-wrap: wrap;
      margin-bottom: 20px;
    }
    .expo-banner {
      height: 230px;
      border-radius: 10px;
      margin-bottom: 16px;
      overflow: hidden;
    }
    .expo-banner img {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .expo-info-head {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 12px;
    }
    .expo-meta {
      margin: 0;
      color: var(--text-secondary);
      font-size: 13px;
    }
    .sala-box {
      margin-top: 16px;
      padding-top: 14px;
      border-top: 1px solid var(--border-color);
    }
    .sala-obra-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 8px 0;
      border-bottom: 1px solid var(--border-color);
      font-size: 13px;
    }
    .sala-obra-row:last-child {
      border-bottom: none;
    }
    .paradas-list {
      display: flex;
      flex-direction: column;
    }
    .parada-item {
      padding: 12px 0;
      border-bottom: 1px solid var(--border-color);
    }
    .parada-item:last-child {
      border-bottom: none;
    }
    .parada-activa {
      background: rgba(155, 184, 245, 0.06);
      padding: 12px;
      border-radius: 8px;
    }
    .parada-title {
      display: flex;
      align-items: center;
      gap: 10px;
      font-weight: 600;
    }
    .parada-num {
      color: var(--gold-text);
      font-weight: 700;
    }
    .parada-narracion {
      margin: 6px 0 0 20px;
      color: var(--text-secondary);
      font-size: 13px;
    }
  `]
})
export class ExposicionesComponent implements OnInit {
  private readonly api = inject(MuseoApiService);

  readonly loading = signal(true);
  readonly exposiciones = signal<ExposicionResponse[]>([]);
  readonly seleccionada = signal<ExposicionResponse | null>(null);
  readonly obrasSala = signal<ObraEnExposicionResponse[]>([]);
  readonly recorridos = signal<RecorridoVirtualResponse[]>([]);
  readonly salaAbierta = signal(false);
  readonly paradaActiva = signal<number | null>(null);

  ngOnInit(): void {
    this.api.getExposiciones().subscribe({
      next: (data) => {
        this.exposiciones.set(data);
        this.loading.set(false);
        if (data.length > 0) {
          this.seleccionarExpo(data[0]);
        }
      },
      error: () => this.loading.set(false)
    });
  }

  /** Si la imagen no carga, se oculta y se ve el degradado de respaldo. */
  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  seleccionarExpo(expo: ExposicionResponse): void {
    this.seleccionada.set(expo);
    this.salaAbierta.set(false);
    this.paradaActiva.set(null);
    this.api.getObrasExposicion(expo.idExposicion).subscribe({
      next: (obras) => this.obrasSala.set(obras)
    });
    this.cargarRecorridos(expo.idExposicion);
  }

  cargarRecorridos(idExposicion: number): void {
    this.api.getRecorridosExposicion(idExposicion).subscribe({
      next: (rec) => this.recorridos.set(rec)
    });
  }

  avanzarParada(total: number): void {
    if (total === 0) return;
    const current = this.paradaActiva();
    if (current === null) {
      this.paradaActiva.set(0);
    } else {
      this.paradaActiva.set((current + 1) % total);
    }
  }
}
