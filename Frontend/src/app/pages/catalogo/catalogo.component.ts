import { Component, OnInit, computed, effect, inject, signal, untracked } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import { ToastService } from '../../core/services/toast.service';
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
  templateUrl: './catalogo.component.html',
  styleUrl: './catalogo.component.css'
})
export class CatalogoComponent implements OnInit {
  private readonly api = inject(MuseoApiService);
  readonly auth = inject(AuthService);
  private readonly toast = inject(ToastService);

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
  readonly filtroFavoritos = signal(false);

  readonly obrasFiltradas = computed(() => {
    const q = this.filtroTexto().trim().toLowerCase();
    const cat = this.filtroCategoria();
    const tec = this.filtroTecnica();
    const mov = this.filtroMovimiento();
    const venta = this.filtroVenta();
    const soloFavoritos = this.filtroFavoritos();
    const favoritos = this.favoritos();

    return this.obras().filter((o) => {
      if (q && !o.titulo.toLowerCase().includes(q) && !(o.artista ?? '').toLowerCase().includes(q)) {
        return false;
      }
      if (cat && o.categoria !== cat) return false;
      if (tec && o.tecnica !== tec) return false;
      if (mov && o.movimiento !== mov) return false;
      if (venta === 'sale' && !o.enVenta) return false;
      if (venta === 'exhibition' && o.enVenta) return false;
      if (soloFavoritos && !favoritos.has(o.idObra)) return false;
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
  }

  /**
   * Carga los favoritos de la cuenta con sesión iniciada. Si se cierra sesión o se cambia
   * de cuenta, se limpian para que no se vean los de la cuenta anterior.
   */
  private readonly _sincronizarFavoritos = effect(() => {
    const conSesion = this.auth.isAuthenticated();
    untracked(() => {
      if (conSesion) {
        this.api.getFavoritos().subscribe({
          next: (ids) => this.favoritos.set(new Set(ids))
        });
      } else {
        this.favoritos.set(new Set());
        this.filtroFavoritos.set(false);
      }
    });
  });

  toggleFiltroFavoritos(): void {
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para ver tus obras favoritas.');
      return;
    }
    this.filtroFavoritos.update((v) => !v);
  }

  /** Si la imagen no carga, se oculta y se ve el degradado de respaldo. */
  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  toggleFavorito(idObra: number): void {
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para guardar obras en favoritos.');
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
