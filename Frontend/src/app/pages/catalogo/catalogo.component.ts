import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import {
  CatalogoObraResponse,
  CategoriaObra,
  MovimientoArtistico,
  Tecnica
} from '../../core/models/api.models';

@Component({
  selector: 'app-catalogo',
  standalone: true,
  imports: [FormsModule, RouterLink, DecimalPipe],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Catálogo de obras</h1>
          <p class="page-subtitle">Busca por categoría, técnica, movimiento, artista o precio.</p>
        </div>
      </div>

      <div class="card filter-bar">
        <input
          type="text"
          class="form-control"
          placeholder="Buscar por título o artista"
          [ngModel]="filtroTexto()"
          (ngModelChange)="filtroTexto.set($event)"
        />
        <select class="form-control" [ngModel]="filtroCategoria()" (ngModelChange)="filtroCategoria.set($event)">
          <option value="">Categoría</option>
          @for (c of categorias(); track c.idCategoria) {
            <option [value]="c.nombre">{{ c.nombre }}</option>
          }
        </select>
        <select class="form-control" [ngModel]="filtroTecnica()" (ngModelChange)="filtroTecnica.set($event)">
          <option value="">Técnica</option>
          @for (t of tecnicas(); track t.idTecnica) {
            <option [value]="t.nombre">{{ t.nombre }}</option>
          }
        </select>
        <select class="form-control" [ngModel]="filtroMovimiento()" (ngModelChange)="filtroMovimiento.set($event)">
          <option value="">Movimiento</option>
          @for (m of movimientos(); track m.idMovimiento) {
            <option [value]="m.nombre">{{ m.nombre }}</option>
          }
        </select>
        <select class="form-control" [ngModel]="filtroVenta()" (ngModelChange)="filtroVenta.set($event)">
          <option value="all">Todas</option>
          <option value="sale">En venta</option>
          <option value="exhibition">En exhibición</option>
        </select>
      </div>

      @if (loading()) {
        <p style="color: var(--text-secondary);">Cargando catálogo de obras...</p>
      } @else if (obrasFiltradas().length === 0) {
        <div class="card">
          <p style="margin: 0; color: var(--text-secondary);">No se encontraron obras con los filtros seleccionados.</p>
        </div>
      } @else {
        <div class="grid-4">
          @for (obra of obrasFiltradas(); track obra.idObra) {
            <div class="card art-card">
              <a [routerLink]="['/obras', obra.idObra]" [class]="'art-thumb art-gradient-' + (obra.idObra % 6)">
                @if (obra.imagenUrl) {
                  <img
                    [src]="obra.imagenUrl"
                    [alt]="obra.titulo"
                    loading="lazy"
                    referrerpolicy="no-referrer"
                    (error)="ocultarImagen($event)"
                  />
                }
              </a>
              <div class="art-body">
                <a [routerLink]="['/obras', obra.idObra]" class="art-title">{{ obra.titulo }}</a>
                <p class="art-meta">
                  {{ obra.artista || 'Autor anónimo' }} · {{ obra.anioCreacion || 'S/F' }} · {{ obra.tecnica }}
                </p>
                <div class="art-footer">
                  @if (obra.enVenta && obra.precio) {
                    <span class="art-price">{{ obra.moneda === 'USD' ? '$' : 'L' }} {{ obra.precio | number:'1.0-2' }}</span>
                  } @else {
                    <span class="pill-badge">En exhibición</span>
                  }
                  <button
                    type="button"
                    class="btn btn-outline btn-sm"
                    [class.fav-active]="favoritos().has(obra.idObra)"
                    (click)="toggleFavorito(obra.idObra)"
                  >
                    {{ favoritos().has(obra.idObra) ? '★ Favorito' : 'Favorito' }}
                  </button>
                </div>
              </div>
            </div>
          }
        </div>
      }
    </div>
  `,
  styles: [`
    .filter-bar {
      display: grid;
      grid-template-columns: 1.4fr 1fr 1fr 1fr 0.9fr;
      gap: 12px;
      padding: 14px;
      margin-bottom: 22px;
    }
    .art-card {
      padding: 12px;
      display: flex;
      flex-direction: column;
      gap: 12px;
      transition: transform 0.16s ease, border-color 0.16s ease;
    }
    .art-card:hover {
      transform: translateY(-2px);
      border-color: var(--accent);
    }
    .art-thumb {
      display: block;
      height: 150px;
      border-radius: 10px;
      border: 1px solid rgba(255,255,255,0.06);
      overflow: hidden;
    }
    .art-thumb img {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    .art-body {
      display: flex;
      flex-direction: column;
      gap: 6px;
      flex: 1;
    }
    .art-title {
      font-weight: 700;
      font-size: 14px;
      color: var(--text-primary);
    }
    .art-title:hover {
      color: var(--accent);
    }
    .art-meta {
      margin: 0;
      font-size: 12px;
      color: var(--text-secondary);
      line-height: 1.35;
    }
    .art-footer {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-top: auto;
      padding-top: 8px;
      gap: 8px;
    }
    .art-price {
      color: var(--accent);
      font-weight: 700;
      font-size: 14px;
    }
    .fav-active {
      border-color: var(--gold-border);
      color: var(--gold-text);
      background: var(--gold-bg);
    }
    @media (max-width: 960px) {
      .filter-bar { grid-template-columns: 1fr 1fr; }
    }
    @media (max-width: 560px) {
      .filter-bar { grid-template-columns: 1fr; }
    }
  `]
})
export class CatalogoComponent implements OnInit {
  private readonly api = inject(MuseoApiService);
  private readonly auth = inject(AuthService);

  readonly loading = signal(true);
  readonly obras = signal<CatalogoObraResponse[]>([]);
  readonly categorias = signal<CategoriaObra[]>([]);
  readonly tecnicas = signal<Tecnica[]>([]);
  readonly movimientos = signal<MovimientoArtistico[]>([]);
  readonly favoritos = signal<Set<number>>(new Set());

  readonly filtroTexto = signal('');
  readonly filtroCategoria = signal('');
  readonly filtroTecnica = signal('');
  readonly filtroMovimiento = signal('');
  readonly filtroVenta = signal('all');

  readonly obrasFiltradas = computed(() => {
    const q = this.filtroTexto().trim().toLowerCase();
    const cat = this.filtroCategoria();
    const tec = this.filtroTecnica();
    const mov = this.filtroMovimiento();
    const venta = this.filtroVenta();

    return this.obras().filter((o) => {
      if (q && !o.titulo.toLowerCase().includes(q) && !(o.artista ?? '').toLowerCase().includes(q)) {
        return false;
      }
      if (cat && o.categoria !== cat) return false;
      if (tec && o.tecnica !== tec) return false;
      if (mov && o.movimiento !== mov) return false;
      if (venta === 'sale' && !o.enVenta) return false;
      if (venta === 'exhibition' && o.enVenta) return false;
      return true;
    });
  });

  ngOnInit(): void {
    this.api.getCatalogoObras().subscribe({
      next: (data) => {
        this.obras.set(data);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
    this.api.getCategorias().subscribe({ next: (d) => this.categorias.set(d) });
    this.api.getTecnicas().subscribe({ next: (d) => this.tecnicas.set(d) });
    this.api.getMovimientos().subscribe({ next: (d) => this.movimientos.set(d) });

    if (this.auth.isAuthenticated()) {
      this.api.getFavoritos().subscribe({
        next: (ids) => this.favoritos.set(new Set(ids))
      });
    }
  }

  /** Si la imagen no carga, se oculta y se ve el degradado de respaldo. */
  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  toggleFavorito(idObra: number): void {
    if (!this.auth.isAuthenticated()) {
      alert('Inicia sesión en Acceso para guardar obras en favoritos.');
      return;
    }
    this.api.toggleFavorito(idObra).subscribe({
      next: (res) => {
        const nextSet = new Set(this.favoritos());
        if (res.esFavorito) nextSet.add(idObra);
        else nextSet.delete(idObra);
        this.favoritos.set(nextSet);
      }
    });
  }
}
