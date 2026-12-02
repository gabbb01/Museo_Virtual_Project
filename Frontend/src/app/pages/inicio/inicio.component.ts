import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterLink, ActivatedRoute } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';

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
          <div class="hero-visual-overlay">
            <span class="pill-badge accent">Colección digital permanente</span>
            <p class="serif" style="margin: 8px 0 0; font-size: 18px;">Galerías inmersivas 3D y obras curadas</p>
          </div>
        </div>
      </section>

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
    .hero-visual-overlay {
      width: 100%;
      padding: 20px;
      background: linear-gradient(to top, rgba(11, 15, 23, 0.85), transparent);
      color: #f1f5f9;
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
  private readonly route = inject(ActivatedRoute);
  readonly permisoError = signal(false);

  ngOnInit(): void {
    this.route.queryParamMap.subscribe((params) => {
      this.permisoError.set(params.get('error') === 'sin-permiso');
    });
  }
}
