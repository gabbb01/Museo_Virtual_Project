import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterLink, ActivatedRoute } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import { CatalogoObraResponse } from '../../core/models/api.models';

@Component({
  selector: 'app-inicio',
  standalone: true,
  imports: [RouterLink],
  template: `
    <div class="page-container">
      @if (permisoError()) {
        <div class="alert alert-error">
          No tienes permisos para acceder a esa sección con tu rol actual ({{ auth.userRole() || 'Visitante' }}).
        </div>
      }

      <section class="hero-grid">
        <div class="hero-copy">
          <span class="pill-badge">Museo virtual para todos</span>
          <h1 class="hero-title">Lucem Museum</h1>
          <p class="hero-text">
            Un museo en línea para descubrir arte, visitar exposiciones y adquirir obras desde cualquier lugar.
          </p>
          <div class="hero-actions">
            <a routerLink="/catalogo" class="btn btn-primary">Explorar la colección</a>
            <a routerLink="/exposiciones" class="btn btn-outline">Ver exposiciones</a>
          </div>
        </div>
        <div class="hero-visual art-gradient-5">
          @if (obraPrincipal()?.imagenUrl) {
            <img
              class="hero-img"
              [src]="obraPrincipal()!.imagenUrl"
              [alt]="obraPrincipal()!.titulo"
              referrerpolicy="no-referrer"
              (error)="ocultarImagen($event)"
            />
          }
          <div class="hero-visual-overlay">
            <span class="pill-badge accent">Colección digital permanente</span>
            <p class="serif" style="margin: 8px 0 0; font-size: 18px;">
              {{ obraPrincipal() ? obraPrincipal()!.titulo + ' — ' + (obraPrincipal()!.artista || 'Colección Lucem') : 'Galerías inmersivas 3D y obras curadas' }}
            </p>
          </div>
        </div>
      </section>

      @if (destacadas().length > 0) {
        <section class="featured-obras-section">
          <div class="section-row">
            <h2 class="section-heading" style="margin: 0;">Obras destacadas</h2>
            <a routerLink="/catalogo" class="btn btn-outline btn-sm">Ver catálogo completo</a>
          </div>
          <div class="grid-4">
            @for (obra of destacadas(); track obra.idObra) {
              <a [routerLink]="['/obras', obra.idObra]" class="card preview-card">
                <div [class]="'preview-thumb art-gradient-' + (obra.idObra % 6)">
                  @if (obra.imagenUrl) {
                    <img
                      [src]="obra.imagenUrl"
                      [alt]="obra.titulo"
                      loading="lazy"
                      referrerpolicy="no-referrer"
                      (error)="ocultarImagen($event)"
                    />
                  }
                </div>
                <div class="preview-body">
                  <strong>{{ obra.titulo }}</strong>
                  <span>{{ obra.artista || 'Autor anónimo' }} · {{ obra.anioCreacion || 'S/F' }}</span>
                </div>
              </a>
            }
          </div>
        </section>
      }

      <section class="features-section">
        <h2 class="section-heading">Qué puedes hacer</h2>
        <div class="grid-4">
          <a routerLink="/catalogo" class="card feature-card">
            <h3>Explorar la colección</h3>
            <p>Busca obras por categoría, técnica, movimiento, artista o precio.</p>
          </a>
          <a routerLink="/exposiciones" class="card feature-card">
            <h3>Visitar exposiciones</h3>
            <p>Entra a salas virtuales y sigue recorridos guiados.</p>
          </a>
          <a routerLink="/eventos" class="card feature-card">
            <h3>Asistir a eventos</h3>
            <p>Talleres, conferencias e inauguraciones en línea.</p>
          </a>
          <a routerLink="/carrito" class="card feature-card">
            <h3>Comprar obras</h3>
            <p>Adquiere obras a la venta y recíbelas en tu dirección.</p>
          </a>
        </div>
      </section>
    </div>
  `,
  styles: [`
    .hero-grid {
      display: grid;
      grid-template-columns: 1.05fr 1fr;
      gap: 36px;
      align-items: center;
      margin-bottom: 52px;
      padding-top: 12px;
    }
    .hero-title {
      font-size: 46px;
      line-height: 1.1;
      margin: 16px 0 14px;
    }
    .hero-text {
      color: var(--text-secondary);
      font-size: 15px;
      max-width: 460px;
      margin: 0 0 24px;
    }
    .hero-actions {
      display: flex;
      gap: 12px;
      flex-wrap: wrap;
    }
    .hero-visual {
      height: 300px;
      border-radius: 16px;
      border: 1px solid var(--border-color);
      box-shadow: var(--shadow-card);
      position: relative;
      overflow: hidden;
      display: flex;
      align-items: flex-end;
    }
    .hero-img {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .hero-visual-overlay {
      position: relative;
      z-index: 1;
      width: 100%;
      padding: 20px;
      background: linear-gradient(to top, rgba(11, 15, 23, 0.88), transparent);
      color: #f1f5f9;
    }
    .featured-obras-section {
      margin-bottom: 44px;
    }
    .section-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      margin-bottom: 18px;
    }
    .preview-card {
      padding: 12px;
      display: flex;
      flex-direction: column;
      gap: 10px;
      transition: transform 0.16s ease, border-color 0.16s ease;
    }
    .preview-card:hover {
      transform: translateY(-2px);
      border-color: var(--accent);
    }
    .preview-thumb {
      height: 145px;
      border-radius: 10px;
      overflow: hidden;
      border: 1px solid rgba(255,255,255,0.06);
    }
    .preview-thumb img {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .preview-body {
      display: flex;
      flex-direction: column;
      gap: 4px;
    }
    .preview-body strong {
      font-size: 14px;
      color: var(--text-primary);
    }
    .preview-body span {
      font-size: 12px;
      color: var(--text-secondary);
    }
    .section-heading {
      font-size: 24px;
      margin-bottom: 18px;
    }
    .feature-card {
      transition: transform 0.16s ease, border-color 0.16s ease;
    }
    .feature-card:hover {
      transform: translateY(-2px);
      border-color: var(--accent);
    }
    .feature-card h3 {
      font-family: 'Inter', sans-serif;
      font-size: 15px;
      font-weight: 700;
      margin-bottom: 8px;
    }
    .feature-card p {
      color: var(--text-secondary);
      font-size: 13px;
      margin: 0;
    }
    @media (max-width: 860px) {
      .hero-grid { grid-template-columns: 1fr; }
      .hero-title { font-size: 36px; }
    }
  `]
})
export class InicioComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);
  private readonly route = inject(ActivatedRoute);
  readonly permisoError = signal(false);
  readonly obraPrincipal = signal<CatalogoObraResponse | null>(null);
  readonly destacadas = signal<CatalogoObraResponse[]>([]);

  ngOnInit(): void {
    this.route.queryParamMap.subscribe((params) => {
      this.permisoError.set(params.get('error') === 'sin-permiso');
    });

    this.api.getCatalogoObras().subscribe({
      next: (obras) => {
        const conImagen = obras.filter((o) => !!o.imagenUrl);
        const lista = conImagen.length > 0 ? conImagen : obras;
        const estrella = lista.find((o) => o.titulo.toLowerCase().includes('noche estrellada')) ?? lista[0] ?? null;
        this.obraPrincipal.set(estrella);
        this.destacadas.set(lista.filter((o) => o.idObra !== estrella?.idObra).slice(0, 4));
      }
    });
  }

  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }
}
