import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { MuseoApiService } from '../../core/services/api.service';
import {
  CategoriaObra,
  EstadoConservacion,
  Moneda,
  MovimientoArtistico,
  ObraMultimediaResponse,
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

      @if (editandoId()) {
        <div class="card" style="margin-top: 22px; border-color: var(--accent);">
          <h2 class="card-title">Multimedia de la obra (Audioguía / Modelo 3D / Imagen)</h2>
          <p class="selector-hint" style="margin-bottom: 14px;">
            Guarda la ruta local en <code>Frontend/public/</code> (ej. <code>/audios/historia.mp3</code> o <code>/models/escultura.glb</code>).
          </p>

          <form (ngSubmit)="guardarMultimedia()" class="grid-3">
            <div class="form-group">
              <label class="form-label">Tipo de recurso *</label>
              <select class="form-control" [(ngModel)]="mediaForm.tipo" name="mediaTipo" required>
                <option value="audio">Audio (Historia de la obra)</option>
                <option value="modelo_3d">Modelo 3D (.glb / .gltf)</option>
                <option value="imagen">Imagen principal</option>
              </select>
            </div>

            <div class="form-group">
              <label class="form-label">Seleccionar archivo desde tu PC *</label>
              <input
                type="file"
                class="form-control"
                [accept]="mediaForm.tipo === 'audio' ? 'audio/*' : (mediaForm.tipo === 'modelo_3d' ? '.glb,.gltf' : 'image/*')"
                (change)="onArchivoSeleccionado($event)"
              />
            </div>

            <div class="form-group">
              <label class="form-label">Descripción / Título</label>
              <input
                type="text"
                class="form-control"
                [(ngModel)]="mediaForm.descripcion"
                name="mediaDesc"
                placeholder="Contexto histórico de la obra"
              />
            </div>

            <div style="grid-column: 1 / -1;">
              <button type="submit" class="btn btn-primary" [disabled]="savingMedia() || !archivoSeleccionado">
                {{ savingMedia() ? 'Subiendo archivo...' : 'Subir y vincular a la obra' }}
              </button>
            </div>
          </form>

          @if (multimediaActual().length > 0) {
            <div class="media-list">
              @for (m of multimediaActual(); track m.idMultimedia) {
                <div class="media-item">
                  <span class="pill-badge accent">{{ m.tipo }}</span>
                  <code>{{ m.url }}</code>
                  <span style="color: var(--text-secondary); font-size: 12px;">{{ m.descripcion }}</span>
                </div>
              }
            </div>
          }
        </div>
      }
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
    .media-list {
      margin-top: 16px;
      display: flex;
      flex-direction: column;
      gap: 8px;
      border-top: 1px solid var(--border-color);
      padding-top: 14px;
    }
    .media-item {
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 10px;
      padding: 8px 12px;
      border-radius: 8px;
      background: var(--bg-subtle);
      font-size: 13px;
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
  readonly multimediaActual = signal<ObraMultimediaResponse[]>([]);

  readonly editandoId = signal<number | null>(null);
  readonly editandoActiva = signal(true);
  readonly saving = signal(false);
  readonly savingMedia = signal(false);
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

  mediaForm = {
    tipo: 'audio',
    url: '',
    descripcion: ''
  };

  archivoSeleccionado: File | null = null;

  onArchivoSeleccionado(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.archivoSeleccionado = input.files?.[0] ?? null;
  }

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
    this.multimediaActual.set([]);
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
    this.mediaForm = { tipo: 'audio', url: '', descripcion: '' };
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
    this.cargarMultimediaObra(o.idObra);
  }

  cargarMultimediaObra(idObra: number): void {
    this.api.getObraMultimedia(idObra).subscribe({
      next: (m) => this.multimediaActual.set(m)
    });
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
          this.seleccionarObra(creada);
        },
        error: (err) => {
          this.saving.set(false);
          this.errorMsg.set(err.error?.message || 'Error al crear la obra.');
        }
      });
    }
  }

 guardarMultimedia(): void {
    const id = this.editandoId();
    if (!id || !this.archivoSeleccionado) {
      this.errorMsg.set('Selecciona un archivo primero.');
      return;
    }

    this.savingMedia.set(true);
    this.errorMsg.set('');
    this.mensaje.set('');

    this.api.uploadObraMultimedia(
      id,
      this.mediaForm.tipo,
      this.archivoSeleccionado,
      this.mediaForm.descripcion
    ).subscribe({
      next: () => {
        this.savingMedia.set(false);
        this.mensaje.set(`Archivo "${this.archivoSeleccionado?.name}" subido y vinculado a la obra #${id}.`);
        this.archivoSeleccionado = null;
        this.mediaForm.descripcion = '';
        this.cargarMultimediaObra(id);
      },
      error: (err) => {
        this.savingMedia.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo subir el archivo.');
      }
    });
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