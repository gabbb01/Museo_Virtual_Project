import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { MuseoApiService } from '../../core/services/api.service';
import {
  CategoriaObra,
  EstadoConservacion,
  Moneda,
  MovimientoArtistico,
  ObraResponse,
  Tecnica
} from '../../core/models/api.models';

@Component({
  selector: 'app-admin-obras',
  standalone: true,
  imports: [FormsModule],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Gestión de obras</h1>
          <p class="page-subtitle">Panel de administrador.</p>
        </div>
        <button type="button" class="btn btn-primary" (click)="nuevaObra()">Nueva obra</button>
      </div>

      @if (mensaje()) {
        <div class="alert alert-success">{{ mensaje() }}</div>
      }
      @if (errorMsg()) {
        <div class="alert alert-error">{{ errorMsg() }}</div>
      }

      <div class="card" style="margin-bottom: 22px;">
        <div class="table-wrap">
          <table class="museum-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Título</th>
                <th>Categoría</th>
                <th>Estado</th>
                <th>Venta</th>
                <th>Activa</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              @for (o of obras(); track o.idObra) {
                <tr>
                  <td>{{ o.idObra }}</td>
                  <td><strong>{{ o.titulo }}</strong></td>
                  <td>{{ o.categoria }}</td>
                  <td>{{ o.estadoConservacion }}</td>
                  <td>{{ o.enVenta ? 'Sí' : 'No' }}</td>
                  <td>
                    <span class="pill-badge" [class.success]="o.activa" [class.danger]="!o.activa">
                      {{ o.activa ? 'Activa' : 'Inactiva' }}
                    </span>
                  </td>
                  <td>
                    <button type="button" class="btn btn-outline btn-sm" (click)="seleccionarObra(o)">Editar</button>
                  </td>
                </tr>
              }
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <h2 class="card-title">
          {{ editandoId() ? 'Editar obra #' + editandoId() : 'Registrar / editar obra' }}
        </h2>

        <form (ngSubmit)="guardar()" class="obra-form">
          <div class="grid-3">
            <div class="form-group">
              <label class="form-label">Título *</label>
              <input type="text" class="form-control" [(ngModel)]="form.titulo" name="titulo" required />
            </div>
            <div class="form-group">
              <label class="form-label">Año</label>
              <input type="number" class="form-control" [(ngModel)]="form.anioCreacion" name="anioCreacion" />
            </div>
            <div class="form-group">
              <label class="form-label">Categoría *</label>
              <select class="form-control" [(ngModel)]="form.idCategoria" name="idCategoria" required>
                @for (c of categorias(); track c.idCategoria) {
                  <option [ngValue]="c.idCategoria">{{ c.nombre }}</option>
                }
              </select>
            </div>

            <div class="form-group">
              <label class="form-label">Técnica *</label>
              <select class="form-control" [(ngModel)]="form.idTecnica" name="idTecnica" required>
                @for (t of tecnicas(); track t.idTecnica) {
                  <option [ngValue]="t.idTecnica">{{ t.nombre }}</option>
                }
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Movimiento</label>
              <select class="form-control" [(ngModel)]="form.idMovimiento" name="idMovimiento">
                <option [ngValue]="null">Ninguno</option>
                @for (m of movimientos(); track m.idMovimiento) {
                  <option [ngValue]="m.idMovimiento">{{ m.nombre }}</option>
                }
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Estado de conservación *</label>
              <select class="form-control" [(ngModel)]="form.idEstadoConservacion" name="idEstadoConservacion" required>
                @for (e of estados(); track e.idEstadoConservacion) {
                  <option [ngValue]="e.idEstadoConservacion">{{ e.nombre }}</option>
                }
              </select>
            </div>

            <div class="form-group">
              <label class="form-label">Alto (cm)</label>
              <input type="number" step="0.01" class="form-control" [(ngModel)]="form.altoCm" name="altoCm" />
            </div>
            <div class="form-group">
              <label class="form-label">Ancho (cm)</label>
              <input type="number" step="0.01" class="form-control" [(ngModel)]="form.anchoCm" name="anchoCm" />
            </div>
            <div class="form-group">
              <label class="form-label">Precio</label>
              <input type="number" step="0.01" class="form-control" [(ngModel)]="form.precio" name="precio" />
            </div>

            <div class="form-group">
              <label class="form-label">Moneda</label>
              <select class="form-control" [(ngModel)]="form.idMoneda" name="idMoneda">
                @for (mon of monedas(); track mon.idMoneda) {
                  <option [ngValue]="mon.idMoneda">{{ mon.codigo }} — {{ mon.nombre }}</option>
                }
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">¿En venta?</label>
              <select class="form-control" [(ngModel)]="form.enVenta" name="enVenta">
                <option [ngValue]="true">Sí, a la venta</option>
                <option [ngValue]="false">No (solo exhibición)</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Descripción</label>
              <input type="text" class="form-control" [(ngModel)]="form.descripcion" name="descripcion" />
            </div>
          </div>

          <div class="grid-2" style="margin-top: 18px; gap: 12px;">
            <button type="submit" class="btn btn-primary" [disabled]="saving()">
              {{ saving() ? 'Guardando...' : 'Guardar' }}
            </button>
            <button
              type="button"
              class="btn btn-outline"
              [disabled]="!editandoId()"
              (click)="toggleActiva()"
            >
              {{ editandoActiva() ? 'Desactivar' : 'Activar' }}
            </button>
          </div>
        </form>
      </div>
    </div>
  `
})
export class AdminObrasComponent implements OnInit {
  private readonly api = inject(MuseoApiService);

  readonly obras = signal<ObraResponse[]>([]);
  readonly categorias = signal<CategoriaObra[]>([]);
  readonly tecnicas = signal<Tecnica[]>([]);
  readonly movimientos = signal<MovimientoArtistico[]>([]);
  readonly estados = signal<EstadoConservacion[]>([]);
  readonly monedas = signal<Moneda[]>([]);

  readonly editandoId = signal<number | null>(null);
  readonly editandoActiva = signal(true);
  readonly saving = signal(false);
  readonly mensaje = signal('');
  readonly errorMsg = signal('');

  form = {
    titulo: '',
    anioCreacion: null as number | null,
    idCategoria: 1,
    idTecnica: 1,
    idMovimiento: null as number | null,
    idEstadoConservacion: 1,
    idMoneda: 1 as number | null,
    altoCm: null as number | null,
    anchoCm: null as number | null,
    precio: null as number | null,
    enVenta: true,
    descripcion: ''
  };

  ngOnInit(): void {
    this.cargarObras();
    this.api.getCategorias().subscribe({ next: (d) => this.categorias.set(d) });
    this.api.getTecnicas().subscribe({ next: (d) => this.tecnicas.set(d) });
    this.api.getMovimientos().subscribe({ next: (d) => this.movimientos.set(d) });
    this.api.getEstadosConservacion().subscribe({ next: (d) => this.estados.set(d) });
    this.api.getMonedas().subscribe({ next: (d) => this.monedas.set(d) });
  }

  cargarObras(): void {
    this.api.getObras().subscribe({ next: (d) => this.obras.set(d) });
  }

  nuevaObra(): void {
    this.editandoId.set(null);
    this.editandoActiva.set(true);
    this.mensaje.set('');
    this.errorMsg.set('');
    this.form = {
      titulo: '',
      anioCreacion: null,
      idCategoria: this.categorias()[0]?.idCategoria ?? 1,
      idTecnica: this.tecnicas()[0]?.idTecnica ?? 1,
      idMovimiento: null,
      idEstadoConservacion: this.estados()[0]?.idEstadoConservacion ?? 1,
      idMoneda: this.monedas()[0]?.idMoneda ?? 1,
      altoCm: null,
      anchoCm: null,
      precio: null,
      enVenta: true,
      descripcion: ''
    };
  }

  seleccionarObra(o: ObraResponse): void {
    this.editandoId.set(o.idObra);
    this.editandoActiva.set(o.activa);
    this.mensaje.set('');
    this.errorMsg.set('');
    this.form = {
      titulo: o.titulo,
      anioCreacion: o.anioCreacion ?? null,
      idCategoria: o.idCategoria,
      idTecnica: o.idTecnica,
      idMovimiento: o.idMovimiento ?? null,
      idEstadoConservacion: o.idEstadoConservacion,
      idMoneda: o.idMoneda ?? 1,
      altoCm: o.altoCm ?? null,
      anchoCm: o.anchoCm ?? null,
      precio: o.precio ?? null,
      enVenta: o.enVenta,
      descripcion: o.descripcion ?? ''
    };
  }

  guardar(): void {
    if (!this.form.titulo.trim()) {
      this.errorMsg.set('El título es obligatorio.');
      return;
    }
    this.saving.set(true);
    this.errorMsg.set('');
    this.mensaje.set('');

    const id = this.editandoId();
    if (id) {
      this.api.updateObra(id, this.form).subscribe({
        next: () => {
          this.saving.set(false);
          this.mensaje.set(`Obra #${id} actualizada correctamente.`);
          this.cargarObras();
        },
        error: (err) => {
          this.saving.set(false);
          this.errorMsg.set(err.error?.message || 'Error al actualizar la obra.');
        }
      });
    } else {
      this.api.createObra({
        ...this.form,
        fechaIngreso: new Date().toISOString().slice(0, 10)
      }).subscribe({
        next: (creada) => {
          this.saving.set(false);
          this.mensaje.set(`Obra "${creada.titulo}" creada con ID #${creada.idObra}.`);
          this.cargarObras();
          this.nuevaObra();
        },
        error: (err) => {
          this.saving.set(false);
          this.errorMsg.set(err.error?.message || 'Error al crear la obra.');
        }
      });
    }
  }

  toggleActiva(): void {
    const id = this.editandoId();
    if (!id) return;
    const nuevoEstado = !this.editandoActiva();
    this.api.setObraActiva(id, nuevoEstado).subscribe({
      next: (o) => {
        this.editandoActiva.set(o.activa);
        this.mensaje.set(`Obra #${id} ${o.activa ? 'activada' : 'desactivada'}.`);
        this.cargarObras();
      }
    });
  }
}
