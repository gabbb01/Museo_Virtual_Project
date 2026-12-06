import { CUSTOM_ELEMENTS_SCHEMA, Component, DestroyRef, OnInit, computed, effect, inject, signal, untracked } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import { CartService } from '../../core/services/cart.service';
import { AmbientAudioService } from '../../core/services/ambient-audio.service';
import { ToastService } from '../../core/services/toast.service';
import {
  ObraMultimediaResponse,
  ObraResponse,
  ValoracionResponse
} from '../../core/models/api.models';

@Component({
  selector: 'app-detalle-obra',
  standalone: true,
  imports: [FormsModule, RouterLink, DecimalPipe],
  schemas: [CUSTOM_ELEMENTS_SCHEMA], // permite usar la etiqueta <model-viewer>
  template: `
    <div class="page-container">
      @if (loading()) {
        <p style="color: var(--text-secondary);">Cargando detalle de obra...</p>
      } @else if (!obra()) {
        <div class="card">
          <p>Obra no encontrada.</p>
          <a routerLink="/catalogo" class="btn btn-outline">Volver al catálogo</a>
        </div>
      } @else {
        <div class="detail-grid">
          <div class="card viewer-card">
            <div [class]="'viewer-stage art-gradient-' + (obra()!.idObra % 6)">
              @if (activeTab() === 'modelo_3d' && modeloObra()) {
                <model-viewer
                  class="viewer-3d"
                  [attr.src]="modeloObra()!.url"
                  [attr.alt]="'Modelo 3D de ' + obra()!.titulo"
                  camera-controls
                  auto-rotate
                  shadow-intensity="1"
                  touch-action="pan-y"
                  (load)="estado3d.set('listo')"
                  (error)="estado3d.set('error')"
                ></model-viewer>
              } @else if (imagenPrincipal(); as img) {
                <img
                  class="viewer-img"
                  [src]="img.url"
                  [alt]="obra()!.titulo"
                  referrerpolicy="no-referrer"
                  (error)="ocultarImagen($event)"
                />
              }
              <div class="viewer-badge">
                <span class="pill-badge accent">{{ tabLabel() }}</span>
                @if (activeTab() === 'audio' && audioObra()) {
                  <p style="margin: 8px 0 0; font-size: 12px; color: #e2e8f0;">
                    {{ audioObra()!.descripcion || 'Audioguía histórica de la obra' }}
                  </p>
                } @else if (mediaActual()) {
                  <p style="margin: 8px 0 0; font-size: 12px; color: #e2e8f0;">
                    {{ mediaActual()!.descripcion || mediaActual()!.url }}
                  </p>
                } @else {
                  <p style="margin: 8px 0 0; font-size: 12px; color: #e2e8f0;">
                    Vista {{ tabLabel() }} de "{{ obra()!.titulo }}"
                  </p>
                }
                @if (activeTab() === 'modelo_3d' && modeloObra()) {
                  @if (estado3d() === 'error') {
                    <p style="margin: 6px 0 0; font-size: 12px; color: #fca5a5;">
                      No se pudo cargar el modelo. Revisa la ruta del archivo o su compresión (abre la consola con F12).
                    </p>
                  } @else if (estado3d() === 'cargando') {
                    <p style="margin: 6px 0 0; font-size: 12px; color: #cbd5e1;">Cargando modelo 3D...</p>
                  } @else {
                    <p style="margin: 6px 0 0; font-size: 12px; color: #cbd5e1;">Arrastra para girar · rueda para acercar</p>
                  }
                }
              </div>
            </div>

            @if (activeTab() === 'audio') {
              <div class="audio-panel">
                @if (audioObra(); as audio) {
                  <p class="audio-title">🎧 {{ audio.descripcion || 'Historia de "' + obra()!.titulo + '"' }}</p>
                  <audio
                    controls
                    autoplay
                    [src]="audio.url"
                    class="audio-player"
                    (play)="guiaIniciada()"
                    (pause)="guiaDetenida()"
                    (ended)="guiaDetenida()"
                  >
                    Tu navegador no soporta la reproducción de audio.
                  </audio>
                } @else {
                  <p style="margin: 0; font-size: 13px; color: var(--text-secondary);">
                    Esta obra aún no tiene una audioguía registrada.
                  </p>
                }
              </div>
            }

            <div class="viewer-tabs">
              <button
                type="button"
                class="btn"
                [class.btn-primary]="activeTab() === 'imagen'"
                [class.btn-outline]="activeTab() !== 'imagen'"
                (click)="activeTab.set('imagen')"
              >
                Imagen
              </button>
              <button
                type="button"
                class="btn"
                [class.btn-primary]="activeTab() === 'audio'"
                [class.btn-outline]="activeTab() !== 'audio'"
                (click)="activeTab.set('audio')"
              >
                {{ activeTab() === 'audio' ? 'Reproduciendo' : 'Reproducir' }}
              </button>
              <button
                type="button"
                class="btn"
                [class.btn-primary]="activeTab() === 'modelo_3d'"
                [class.btn-outline]="activeTab() !== 'modelo_3d'"
                (click)="activeTab.set('modelo_3d')"
              >
                Modelo 3D
              </button>
            </div>
          </div>

          <div class="detail-info">
            <span class="pill-badge">
              {{ obra()!.categoria }}@if (obra()!.movimiento) { · {{ obra()!.movimiento }} }
            </span>

            <h1 class="detail-title">{{ obra()!.titulo }}</h1>
            <p class="detail-meta">
              {{ obra()!.artista || 'Autor de colección' }} · {{ obra()!.anioCreacion || 'S/F' }} · {{ obra()!.tecnica }}
            </p>

            <p class="detail-desc">
              {{ obra()!.descripcion || 'Obra registrada en el catálogo oficial de Lucem Museum.' }}
            </p>

            <div class="card specs-card">
              <div class="spec-row">
                <span class="spec-label">Medidas</span>
                <span class="spec-val">
                  @if (obra()!.altoCm && obra()!.anchoCm) {
                    {{ obra()!.altoCm }} × {{ obra()!.anchoCm }} cm
                  } @else {
                    No especificadas
                  }
                </span>
              </div>
              <div class="spec-row">
                <span class="spec-label">Conservación</span>
                <span class="pill-badge">{{ obra()!.estadoConservacion }}</span>
              </div>
              <div class="spec-row">
                <span class="spec-label">Precio</span>
                @if (obra()!.enVenta && obra()!.precio) {
                  <span class="price-val">
                    {{ obra()!.moneda === 'USD' ? '$' : 'L' }} {{ obra()!.precio | number:'1.0-2' }}
                  </span>
                } @else {
                  <span class="pill-badge accent">Solo exhibición</span>
                }
              </div>
            </div>

            <div class="detail-actions">
              <button
                type="button"
                class="btn btn-primary"
                [disabled]="!obra()!.enVenta || !obra()!.precio"
                (click)="agregarAlCarrito()"
              >
                Agregar al carrito
              </button>
              <button type="button" class="btn btn-outline" (click)="toggleFavorito()">
                {{ esFavorito() ? '★ En favoritos' : 'Marcar favorito' }}
              </button>
            </div>

            @if (feedback()) {
              <div class="alert alert-success" style="margin-top: 12px;">{{ feedback() }}</div>
            }
            @if (errorMsg()) {
              <div class="alert alert-error" style="margin-top: 12px;">{{ errorMsg() }}</div>
            }

            <div class="reviews-section">
              <h3 class="card-title">Valoraciones</h3>

              @if (valoraciones().length === 0) {
                <p style="color: var(--text-secondary); font-size: 13px;">Aún no hay valoraciones para esta obra.</p>
              } @else {
                <div class="reviews-list">
                  @for (v of valoraciones(); track v.idValoracion) {
                    <div class="card review-item">
                      <div class="review-head">
                        <span class="stars">{{ '★'.repeat(v.puntuacion) }}{{ '☆'.repeat(5 - v.puntuacion) }}</span>
                        <strong>{{ v.usuarioNombre }}</strong>
                      </div>
                      <p class="review-comment">{{ v.comentario }}</p>
                    </div>
                  }
                </div>
              }

              <form (ngSubmit)="publicarValoracion()" class="review-form">
                <div class="form-group">
                  <label class="form-label">Puntuación (1 a 5)</label>
                  <select class="form-control" [(ngModel)]="puntuacion" name="puntuacion" style="max-width: 160px;">
                    <option [ngValue]="5">★★★★★ (5)</option>
                    <option [ngValue]="4">★★★★☆ (4)</option>
                    <option [ngValue]="3">★★★☆☆ (3)</option>
                    <option [ngValue]="2">★★☆☆☆ (2)</option>
                    <option [ngValue]="1">★☆☆☆☆ (1)</option>
                  </select>
                </div>
                <div class="form-group">
                  <label class="form-label">Tu comentario</label>
                  <textarea class="form-control" [(ngModel)]="comentario" name="comentario" placeholder="Comparte tu opinión sobre la obra..."></textarea>
                </div>
                <div>
                  <button type="submit" class="btn btn-primary" [disabled]="savingReview()">
                    {{ savingReview() ? 'Publicando...' : 'Publicar valoración' }}
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      }
    </div>
  `,
  styles: [`
    .detail-grid {
      display: grid;
      grid-template-columns: 0.95fr 1.15fr;
      gap: 32px;
      align-items: start;
    }
    .viewer-card {
      padding: 14px;
    }
    .viewer-stage {
      position: relative;
      height: 430px;
      border-radius: 12px;
      display: flex;
      align-items: flex-end;
      overflow: hidden;
    }
    .viewer-img {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      object-fit: contain;
      background: #0b0f17;
    }
    .viewer-3d {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      background: radial-gradient(circle at 50% 40%, #1b2435, #0b0f17);
      --poster-color: transparent;
    }
    .viewer-badge {
      position: relative;
      z-index: 1;
      pointer-events: none; /* deja girar el modelo 3D por debajo del texto */
      width: 100%;
      padding: 18px;
      background: linear-gradient(to top, rgba(11, 15, 23, 0.85), transparent);
    }
    .audio-panel {
      margin-top: 12px;
      padding: 12px 14px;
      border-radius: 10px;
      background: var(--bg-subtle);
      border: 1px solid var(--border-color);
    }
    .audio-title {
      margin: 0 0 8px;
      font-size: 13px;
      font-weight: 600;
      color: var(--accent);
    }
    .audio-player {
      width: 100%;
      height: 36px;
    }
    .viewer-tabs {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 10px;
      margin-top: 12px;
    }
    .detail-title {
      font-size: 32px;
      margin: 12px 0 4px;
    }
    .detail-meta {
      color: var(--text-secondary);
      margin: 0 0 14px;
      font-size: 13px;
    }
    .detail-desc {
      margin: 0 0 18px;
      color: var(--text-primary);
    }
    .specs-card {
      padding: 16px 18px;
      display: flex;
      flex-direction: column;
      gap: 12px;
      margin-bottom: 16px;
    }
    .spec-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .spec-label {
      color: var(--text-secondary);
      font-size: 13px;
    }
    .spec-val {
      font-weight: 600;
    }
    .price-val {
      font-size: 18px;
      font-weight: 700;
      color: var(--accent);
    }
    .detail-actions {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 12px;
      margin-bottom: 24px;
    }
    .reviews-section {
      border-top: 1px solid var(--border-color);
      padding-top: 18px;
    }
    .reviews-list {
      display: flex;
      flex-direction: column;
      gap: 10px;
      margin-bottom: 16px;
    }
    .review-item {
      padding: 12px 14px;
    }
    .review-head {
      display: flex;
      align-items: center;
      gap: 8px;
      margin-bottom: 4px;
    }
    .stars {
      color: var(--gold-text);
      letter-spacing: 1px;
    }
    .review-comment {
      margin: 0;
      color: var(--text-secondary);
      font-size: 13px;
    }
    .review-form {
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    @media (max-width: 860px) {
      .detail-grid { grid-template-columns: 1fr; }
      .viewer-stage { height: 320px; }
    }
  `]
})
export class DetalleObraComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly api = inject(MuseoApiService);
  private readonly auth = inject(AuthService);
  private readonly cart = inject(CartService);
  private readonly ambientAudio = inject(AmbientAudioService);
  private readonly toast = inject(ToastService);

  // Si se sale de la pestaña de audio o de la página mientras suena la audioguía,
  // el audio ambiental continúa.
  private readonly _alCambiarPestana = effect(() => {
    if (this.activeTab() !== 'audio') {
      untracked(() => void this.ambientAudio.resumeAfterGuide());
    }
  });
  private readonly _alSalir = inject(DestroyRef).onDestroy(() => void this.ambientAudio.resumeAfterGuide());

  /** La audioguía empezó a sonar: se pausa el audio ambiental general. */
  guiaIniciada(): void {
    this.ambientAudio.suspendForGuide();
  }

  /** La audioguía se pausó o terminó: el audio ambiental continúa. */
  guiaDetenida(): void {
    void this.ambientAudio.resumeAfterGuide();
  }

  readonly loading = signal(true);
  readonly obra = signal<ObraResponse | null>(null);
  readonly multimedia = signal<ObraMultimediaResponse[]>([]);
  readonly valoraciones = signal<ValoracionResponse[]>([]);
  readonly esFavorito = signal(false);
  readonly activeTab = signal<'imagen' | 'audio' | 'modelo_3d'>('imagen');
  readonly feedback = signal('');
  readonly errorMsg = signal('');
  readonly savingReview = signal(false);

  readonly imagenPrincipal = computed(() =>
    this.multimedia().find((m) => m.tipo === 'imagen')
  );

  readonly audioObra = computed(() =>
    this.multimedia().find((m) => m.tipo === 'audio')
  );

  readonly estado3d = signal<'cargando' | 'listo' | 'error'>('cargando');

  readonly modeloObra = computed(() =>
    this.multimedia().find((m) => m.tipo === 'modelo_3d')
  );

  puntuacion = 5;
  comentario = '';

  ngOnInit(): void {
    this.route.paramMap.subscribe((params) => {
      const id = Number(params.get('id')) || 1;
      this.activeTab.set('imagen');
      this.cargarObra(id);
    });
  }

  tabLabel(): string {
    switch (this.activeTab()) {
      case 'audio': return 'Audioguía';
      case 'modelo_3d': return 'Modelo 3D';
      default: return 'Imagen';
    }
  }

  mediaActual(): ObraMultimediaResponse | undefined {
    return this.multimedia().find((m) => m.tipo === this.activeTab());
  }

  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  cargarObra(id: number): void {
    this.loading.set(true);
    this.feedback.set('');
    this.api.getObraById(id).subscribe({
      next: (o) => {
        this.obra.set(o);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
    this.api.getObraMultimedia(id).subscribe({ next: (m) => this.multimedia.set(m) });
    this.api.getValoraciones(id).subscribe({ next: (v) => this.valoraciones.set(v) });
    if (this.auth.isAuthenticated()) {
      this.api.getFavoritos().subscribe({
        next: (ids) => this.esFavorito.set(ids.includes(id))
      });
    }
  }

  agregarAlCarrito(): void {
    const o = this.obra();
    if (!o || !o.enVenta || !o.precio) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión antes de agregar obras al carrito.');
      return;
    }
    this.cart.addItem({
      idObra: o.idObra,
      titulo: o.titulo,
      artista: o.artista,
      precio: o.precio,
      moneda: o.moneda || 'HNL'
    });
    this.toast.success(`"${o.titulo}" se agregó a tu carrito.`, {
      action: { label: 'Ver carrito', route: '/carrito' }
    });
  }

  toggleFavorito(): void {
    const o = this.obra();
    if (!o) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para marcar obras como favoritas.');
      return;
    }
    this.api.toggleFavorito(o.idObra).subscribe({
      next: (res) => this.esFavorito.set(res.esFavorito)
    });
  }

  publicarValoracion(): void {
    const o = this.obra();
    if (!o) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para publicar una valoración.');
      return;
    }
    this.savingReview.set(true);
    this.errorMsg.set('');
    this.feedback.set('');
    this.api.publicarValoracion(o.idObra, { puntuacion: this.puntuacion, comentario: this.comentario }).subscribe({
      next: () => {
        this.savingReview.set(false);
        this.comentario = '';
        this.feedback.set('Valoración registrada correctamente.');
        this.api.getValoraciones(o.idObra).subscribe({ next: (v) => this.valoraciones.set(v) });
      },
      error: (err) => {
        this.savingReview.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo registrar la valoración.');
      }
    });
  }
}