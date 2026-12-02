import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { MuseoApiService } from '../../core/services/api.service';
import {
  ExposicionResponse,
  ObraEnExposicionResponse,
  ObraResponse,
  SalaVirtual
} from '../../core/models/api.models';

@Component({
  selector: 'app-curador-exposiciones',
  standalone: true,
  imports: [FormsModule],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Gestión de exposiciones</h1>
          <p class="page-subtitle">Panel del curador.</p>
        </div>
      </div>

      @if (mensaje()) {
        <div class="alert alert-success">{{ mensaje() }}</div>
      }
      @if (errorMsg()) {
        <div class="alert alert-error">{{ errorMsg() }}</div>
      }

      <div class="grid-2" style="align-items: start;">
        <div class="card">
          <h2 class="card-title">Nueva exposición</h2>
          <form (ngSubmit)="guardarExposicion()" class="stack-form">
            <div class="form-group">
              <label class="form-label">Título *</label>
              <input type="text" class="form-control" [(ngModel)]="form.titulo" name="titulo" required />
            </div>

            <div class="form-group">
              <label class="form-label">Sala virtual *</label>
              <select class="form-control" [(ngModel)]="form.idSala" name="idSala" required>
                @for (s of salas(); track s.idSala) {
                  <option [ngValue]="s.idSala">{{ s.nombre }}</option>
                }
              </select>
            </div>

            <div class="grid-2" style="gap: 12px;">
              <div class="form-group">
                <label class="form-label">Inicio *</label>
                <input type="date" class="form-control" [(ngModel)]="form.fechaInicio" name="fechaInicio" required />
              </div>
              <div class="form-group">
                <label class="form-label">Fin</label>
                <input type="date" class="form-control" [(ngModel)]="form.fechaFin" name="fechaFin" />
              </div>
            </div>

            <div class="grid-2" style="gap: 12px;">
              <div class="form-group">
                <label class="form-label">Estado</label>
                <select class="form-control" [(ngModel)]="form.estado" name="estado">
                  <option value="planificada">Planificada</option>
                  <option value="activa">Activa</option>
                  <option value="finalizada">Finalizada</option>
                </select>
              </div>
              <div class="form-group">
                <label class="form-label">Tipo</label>
                <select class="form-control" [(ngModel)]="form.esPermanente" name="esPermanente">
                  <option [ngValue]="false">Temporal</option>
                  <option [ngValue]="true">Permanente</option>
                </select>
              </div>
            </div>

            <div class="form-group">
              <label class="form-label">Descripción</label>
              <textarea class="form-control" [(ngModel)]="form.descripcion" name="descripcion"></textarea>
            </div>

            <div>
              <button type="submit" class="btn btn-primary" [disabled]="saving()">
                {{ saving() ? 'Guardando...' : 'Guardar exposición' }}
              </button>
            </div>
          </form>
        </div>

        <div class="card">
          <h2 class="card-title">Obras en la sala</h2>

          <div class="form-group" style="margin-bottom: 14px;">
            <label class="form-label">Exposición seleccionada</label>
            <select
              class="form-control"
              [ngModel]="expoSeleccionadaId()"
              (ngModelChange)="onSelectExpo($event)"
            >
              @for (e of exposiciones(); track e.idExposicion) {
                <option [ngValue]="e.idExposicion">
                  {{ e.titulo }} ({{ e.salaVirtual }} · {{ e.estado }})
                </option>
              }
            </select>
          </div>

          <div class="obras-sala-list">
            @if (obrasEnSala().length === 0) {
              <p style="color: var(--text-secondary); font-size: 13px;">No hay obras asignadas a esta exposición.</p>
            } @else {
              @for (o of obrasEnSala(); track o.idObra) {
                <div class="obra-sala-item">
                  <div>
                    <span class="obra-order">{{ o.ordenVisualizacion }}</span>
                    <strong>{{ o.titulo }}</strong>
                    <div class="obra-pos">{{ o.posicionEnSala || 'Sin ubicación' }}</div>
                  </div>
                  <button type="button" class="btn btn-danger btn-sm" (click)="quitarObra(o.idObra)">Quitar</button>
                </div>
              }
            }
          </div>

          <div class="add-obra-box">
            <h3 class="card-title" style="font-size: 15px; margin-bottom: 12px;">Agregar obra</h3>
            <div class="stack-form">
              <div class="form-group">
                <label class="form-label">Obra</label>
                <select class="form-control" [(ngModel)]="nuevaObra.idObra" name="idObra">
                  @for (ob of todasObras(); track ob.idObra) {
                    <option [ngValue]="ob.idObra">{{ ob.titulo }}</option>
                  }
                </select>
              </div>
              <div class="grid-2" style="gap: 10px;">
                <div class="form-group">
                  <label class="form-label">Orden (automático)</label>
                  <input type="number" min="1" class="form-control" [(ngModel)]="nuevaObra.ordenVisualizacion" name="orden" readonly disabled />
                </div>
                <div class="form-group">
                  <label class="form-label">Posición en sala</label>
                  <input type="text" class="form-control" [(ngModel)]="nuevaObra.posicionEnSala" name="posicion" placeholder="Ej. Pared norte" />
                </div>
              </div>
              <div>
                <button type="button" class="btn btn-outline" (click)="agregarObra()">Agregar obra</button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `,
  styles: [`
    .stack-form {
      display: flex;
      flex-direction: column;
      gap: 14px;
    }
    .obras-sala-list {
      display: flex;
      flex-direction: column;
      margin-bottom: 18px;
    }
    .obra-sala-item {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 10px 0;
      border-bottom: 1px solid var(--border-color);
    }
    .obra-order {
      color: var(--gold-text);
      font-weight: 700;
      margin-right: 8px;
    }
    .obra-pos {
      font-size: 12px;
      color: var(--text-secondary);
      margin-left: 16px;
    }
    .add-obra-box {
      padding-top: 16px;
      border-top: 1px solid var(--border-color);
    }
  `]
})
export class CuradorExposicionesComponent implements OnInit {
  private readonly api = inject(MuseoApiService);

  readonly salas = signal<SalaVirtual[]>([]);
  readonly exposiciones = signal<ExposicionResponse[]>([]);
  readonly todasObras = signal<ObraResponse[]>([]);
  readonly obrasEnSala = signal<ObraEnExposicionResponse[]>([]);
  readonly expoSeleccionadaId = signal<number>(0);

  readonly saving = signal(false);
  readonly mensaje = signal('');
  readonly errorMsg = signal('');

  form = {
    titulo: '',
    idSala: 1,
    fechaInicio: new Date().toISOString().slice(0, 10),
    fechaFin: '',
    estado: 'planificada',
    esPermanente: false,
    descripcion: ''
  };

  nuevaObra = {
    idObra: 1,
    ordenVisualizacion: 1,
    posicionEnSala: 'Pared norte'
  };

  ngOnInit(): void {
    this.api.getSalasVirtuales().subscribe({
      next: (s) => {
        this.salas.set(s);
        if (s.length > 0) this.form.idSala = s[0].idSala;
      }
    });
    this.api.getObras(true).subscribe({
      next: (o) => {
        this.todasObras.set(o);
        if (o.length > 0) this.nuevaObra.idObra = o[0].idObra;
      }
    });
    this.cargarExposiciones();
  }

  cargarExposiciones(selectId?: number): void {
    this.api.getExposiciones().subscribe({
      next: (list) => {
        this.exposiciones.set(list);
        const target = selectId ?? list[0]?.idExposicion ?? 0;
        if (target) {
          this.onSelectExpo(target);
        }
      }
    });
  }

  onSelectExpo(id: number): void {
    this.expoSeleccionadaId.set(id);
    this.api.getObrasExposicion(id).subscribe({
      next: (obras) => {
        this.obrasEnSala.set(obras);
        this.nuevaObra.ordenVisualizacion = obras.length + 1;
      }
    });
  }

  guardarExposicion(): void {
    if (!this.form.titulo.trim()) {
      this.errorMsg.set('El título de la exposición es obligatorio.');
      return;
    }
    this.saving.set(true);
    this.errorMsg.set('');
    this.mensaje.set('');

    this.api.createExposicion({
      idSala: this.form.idSala,
      titulo: this.form.titulo,
      descripcion: this.form.descripcion || null,
      fechaInicio: this.form.fechaInicio,
      fechaFin: this.form.fechaFin || null,
      esPermanente: this.form.esPermanente,
      estado: this.form.estado
    }).subscribe({
      next: (creada) => {
        this.saving.set(false);
        this.mensaje.set(`Exposición "${creada.titulo}" guardada.`);
        this.form.titulo = '';
        this.form.descripcion = '';
        this.cargarExposiciones(creada.idExposicion);
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'Error al guardar exposición.');
      }
    });
  }

  agregarObra(): void {
    const idExpo = this.expoSeleccionadaId();
    if (!idExpo) return;
    this.errorMsg.set('');
    this.mensaje.set('');
    this.api.addObraExposicion(idExpo, this.nuevaObra).subscribe({
      next: (res) => {
        this.mensaje.set(res.message || 'Obra agregada a la sala.');
        this.onSelectExpo(idExpo);
      },
      error: (err) => this.errorMsg.set(err.error?.message || 'No se pudo agregar la obra.')
    });
  }

  quitarObra(idObra: number): void {
    const idExpo = this.expoSeleccionadaId();
    if (!idExpo) return;
    this.errorMsg.set('');
    this.mensaje.set('');
    this.api.removeObraExposicion(idExpo, idObra).subscribe({
      next: () => {
        this.mensaje.set('Obra retirada de la sala.');
        this.onSelectExpo(idExpo);
      },
      error: (err) => this.errorMsg.set(err.error?.message || 'No se pudo retirar la obra.')
    });
  }
}
