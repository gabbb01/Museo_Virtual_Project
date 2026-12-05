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

      <div class="card selector-card" [class.has-selection]="editandoId()">
        <label class="form-label" for="selectorObra">Obra a editar</label>
        <select
          id="selectorObra"
          class="form-control"
          [ngModel]="editandoId()"
          (ngModelChange)="onSeleccionarObra($event)"
        >
          <option [ngValue]="null">— Selecciona una obra para editarla —</option>
          @for (o of obras(); track o.idObra) {
            <option [ngValue]="o.idObra">
              #{{ o.idObra }} · {{ o.titulo }}{{ o.activa ? '' : ' (inactiva)' }}
            </option>
          }
        </select>
        <p class="selector-hint">
          {{ obras().length }} obras registradas. Al elegir una, sus datos se cargan abajo para editarlos.
        </p>
      </div>

      <div class="card" [class.editing]="editandoId()">
        <h2 class="card-title">
          {{ editandoId() ? 'Editando obra #' + editandoId() : 'Registrar nueva obra' }}
        </h2>
        @if (editandoId()) {
          <p class="editing-banner">
            <span class="pill-badge accent">Obra seleccionada</span>
            <strong>{{ form.titulo }}</strong>
            <span class="pill-badge" [class.success]="editandoActiva()" [class.danger]="!editandoActiva()">
              {{ editandoActiva() ? 'Activa' : 'Inactiva' }}
            </span>
          </p>
        }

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
  `,
  styles: [`
    .selector-card {
      margin-bottom: 22px;
      transition: border-color 0.16s ease, box-shadow 0.16s ease;
    }
    .selector-card.has-selection {
      border-color: var(--accent);
    }
    .selector-card.has-selection select {
      border-color: var(--accent);
      color: var(--accent);
      font-weight: 600;
    }
    .selector-hint {
      margin: 8px 0 0;
      font-size: 12px;
      color: var(--text-secondary);
    }
    .card.editing {
      border-color: var(--accent);
    }
    .editing-banner {
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 10px;
      margin: 0 0 16px;
      padding: 10px 12px;
      border-radius: 10px;
      background: var(--bg-subtle);
      color: var(--text-primary);
    }
  `]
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

  onSeleccionarObra(id: number | null): void {
    if (id === null || id === undefined) {
      this.nuevaObra();
      return;
    }
    const obra = this.obras().find((o) => o.idObra === id);
    if (obra) {
      this.seleccionarObra(obra);
    }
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
