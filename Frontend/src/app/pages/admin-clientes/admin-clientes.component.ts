import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { Ciudad, ClienteResponse } from '../../core/models/api.models';

@Component({
  selector: 'app-admin-clientes',
  standalone: true,
  imports: [FormsModule, DatePipe],
  template: `
    <div class="page-container">
      <div class="page-header">
        <div>
          <h1 class="page-title">Gestión de clientes</h1>
          <p class="page-subtitle">Registro, edición y eliminación de clientes.</p>
        </div>
      </div>

      @if (mensaje()) {
        <div class="alert alert-success">{{ mensaje() }}</div>
      }
      @if (errorMsg()) {
        <div class="alert alert-error">{{ errorMsg() }}</div>
      }

      <div class="grid-2" style="margin-bottom: 22px; align-items: start;">
        <!-- Registrar cliente -->
        <div class="card">
          <h2 class="card-title">Registrar cliente</h2>
          <form (ngSubmit)="registrarCliente()" class="stack-form">
            <div class="form-group">
              <label class="form-label">ID del cliente</label>
              <input type="text" class="form-control" value="Se genera automáticamente" disabled />
            </div>

            <div class="grid-2" style="gap: 12px;">
              <div class="form-group">
                <label class="form-label">Primer nombre *</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.pnombre" name="pnombre" required />
              </div>
              <div class="form-group">
                <label class="form-label">Segundo nombre</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.snombre" name="snombre" />
              </div>
              <div class="form-group">
                <label class="form-label">Primer apellido *</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.papellido" name="papellido" required />
              </div>
              <div class="form-group">
                <label class="form-label">Segundo apellido</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.sapellido" name="sapellido" />
              </div>
            </div>

            <div class="form-group">
              <label class="form-label">Dirección</label>
              <input type="text" class="form-control" [(ngModel)]="nuevo.direccion" name="direccion" />
            </div>

            <div class="grid-3" style="gap: 12px;">
              <div class="form-group">
                <label class="form-label">Teléfono</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.telefono" name="telefono" />
              </div>
              <div class="form-group">
                <label class="form-label">RTN (facturación)</label>
                <input type="text" class="form-control" [(ngModel)]="nuevo.rtn" name="rtn" />
              </div>
              <div class="form-group">
                <label class="form-label">Ciudad</label>
                <select class="form-control" [(ngModel)]="nuevo.idCiudad" name="idCiudad">
                  <option [ngValue]="null">Seleccionar</option>
                  @for (c of ciudades(); track c.idCiudad) {
                    <option [ngValue]="c.idCiudad">{{ c.nombre }}</option>
                  }
                </select>
              </div>
            </div>

            <div>
              <button type="submit" class="btn btn-primary" [disabled]="saving()">Guardar cliente</button>
            </div>
          </form>
        </div>

        <!-- Eliminar cliente -->
        <div class="card">
          <h2 class="card-title">Eliminar cliente</h2>
          <div class="stack-form">
            <div class="form-group">
              <label class="form-label">ID del cliente</label>
              <input type="number" class="form-control" [(ngModel)]="buscarEliminarId" name="buscarEliminarId" placeholder="Ej. 1024" />
            </div>
            <div>
              <button type="button" class="btn btn-outline" (click)="buscarParaEliminar()">Buscar</button>
            </div>

            @if (clienteEliminar(); as ce) {
              <div class="confirm-box">
                <strong>{{ ce.nombreCompleto }}</strong>
                <p style="margin: 4px 0 12px; font-size: 12px; color: var(--text-secondary);">
                  ID {{ ce.idPersona }} · Tel. {{ ce.telefono || 'N/A' }}
                </p>
                <p style="margin: 0 0 14px; font-size: 13px;">
                  ¿Seguro que deseas eliminar este cliente? Esta acción no se puede deshacer.
                </p>
                <div class="grid-2" style="gap: 10px;">
                  <button type="button" class="btn btn-primary" (click)="confirmarEliminar()">Sí, eliminar</button>
                  <button type="button" class="btn btn-outline" (click)="clienteEliminar.set(null)">Cancelar</button>
                </div>
              </div>
            }
          </div>
        </div>
      </div>

      <!-- Editar cliente -->
      <div class="card">
        <h2 class="card-title">Editar cliente</h2>
        <div class="filter-row">
          <input
            type="text"
            class="form-control"
            placeholder="Buscar por ID o nombre"
            [ngModel]="filtroTexto()"
            (ngModelChange)="filtroTexto.set($event)"
          />
          <select class="form-control" [(ngModel)]="filtroCiudad" name="filtroCiudad">
            <option [ngValue]="null">Ciudad</option>
            @for (c of ciudades(); track c.idCiudad) {
              <option [ngValue]="c.idCiudad">{{ c.nombre }}</option>
            }
          </select>
          <select class="form-control" [(ngModel)]="filtroCompras" name="filtroCompras">
            <option [ngValue]="null">Todos</option>
            <option [ngValue]="true">Con compras</option>
            <option [ngValue]="false">Sin compras</option>
          </select>
          <button type="button" class="btn btn-outline" (click)="cargarClientes()">Filtrar</button>
        </div>

        <div class="table-wrap" style="margin-top: 14px;">
          <table class="museum-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Nombre</th>
                <th>Teléfono</th>
                <th>Alta</th>
                <th>Compras</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              @for (c of clientesFiltrados(); track c.idPersona) {
                <tr>
                  <td>{{ c.idPersona }}</td>
                  <td>{{ c.nombreCompleto }}</td>
                  <td>{{ c.telefono || '—' }}</td>
                  <td>{{ c.fechaAlta | date:'dd/MM/yyyy' }}</td>
                  <td>{{ c.totalCompras }}</td>
                  <td>
                    <button type="button" class="btn btn-outline btn-sm" (click)="seleccionarParaEditar(c)">Seleccionar</button>
                  </td>
                </tr>
              }
            </tbody>
          </table>
        </div>

        @if (editandoId()) {
          <div class="edit-box">
            <h3 class="card-title" style="font-size: 16px;">Editando: cliente {{ editandoId() }}</h3>
            <form (ngSubmit)="guardarEdicion()" class="stack-form">
              <div class="grid-4" style="gap: 12px;">
                <div class="form-group">
                  <label class="form-label">Primer nombre *</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.pnombre" name="editPnombre" required />
                </div>
                <div class="form-group">
                  <label class="form-label">Segundo nombre</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.snombre" name="editSnombre" />
                </div>
                <div class="form-group">
                  <label class="form-label">Primer apellido *</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.papellido" name="editPapellido" required />
                </div>
                <div class="form-group">
                  <label class="form-label">Segundo apellido</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.sapellido" name="editSapellido" />
                </div>
              </div>
              <div class="grid-2" style="gap: 12px;">
                <div class="form-group">
                  <label class="form-label">Dirección</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.direccion" name="editDireccion" />
                </div>
                <div class="form-group">
                  <label class="form-label">Teléfono</label>
                  <input type="text" class="form-control" [(ngModel)]="editForm.telefono" name="editTelefono" />
                </div>
              </div>
              <div class="grid-2" style="gap: 12px;">
                <button type="submit" class="btn btn-primary" [disabled]="saving()">Guardar cambios</button>
                <button type="button" class="btn btn-outline" (click)="editandoId.set(null)">Cancelar</button>
              </div>
            </form>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .stack-form {
      display: flex;
      flex-direction: column;
      gap: 14px;
    }
    .confirm-box {
      padding: 16px;
      border-radius: 10px;
      border: 1px solid var(--border-color);
      background: var(--bg-input);
    }
    .filter-row {
      display: grid;
      grid-template-columns: 1.4fr 1fr 1fr 0.7fr;
      gap: 12px;
    }
    .edit-box {
      margin-top: 20px;
      padding-top: 18px;
      border-top: 1px solid var(--border-color);
    }
    @media (max-width: 820px) {
      .filter-row { grid-template-columns: 1fr; }
    }
  `]
})
export class AdminClientesComponent implements OnInit {
  private readonly api = inject(MuseoApiService);

  readonly clientes = signal<ClienteResponse[]>([]);
  readonly ciudades = signal<Ciudad[]>([]);
  readonly clienteEliminar = signal<ClienteResponse | null>(null);
  readonly editandoId = signal<number | null>(null);
  readonly saving = signal(false);
  readonly mensaje = signal('');
  readonly errorMsg = signal('');
  readonly filtroTexto = signal('');

  filtroCiudad: number | null = null;
  filtroCompras: boolean | null = null;
  buscarEliminarId: number | null = null;

  nuevo = {
    pnombre: '',
    snombre: '',
    papellido: '',
    sapellido: '',
    direccion: '',
    telefono: '',
    rtn: '',
    idCiudad: null as number | null
  };

  editForm = {
    pnombre: '',
    snombre: '',
    papellido: '',
    sapellido: '',
    direccion: '',
    telefono: '',
    rtn: '',
    idCiudad: null as number | null
  };

  readonly clientesFiltrados = computed(() => {
    const q = this.filtroTexto().trim().toLowerCase();
    if (!q) return this.clientes();
    return this.clientes().filter(
      (c) => c.nombreCompleto.toLowerCase().includes(q) || String(c.idPersona).includes(q)
    );
  });

  ngOnInit(): void {
    this.cargarClientes();
    this.api.getCiudades().subscribe({ next: (c) => this.ciudades.set(c) });
  }

  cargarClientes(): void {
    this.api.getClientes(this.filtroCiudad, this.filtroCompras).subscribe({
      next: (data) => this.clientes.set(data)
    });
  }

  registrarCliente(): void {
    if (!this.nuevo.pnombre.trim() || !this.nuevo.papellido.trim()) {
      this.errorMsg.set('Primer nombre y primer apellido son obligatorios.');
      return;
    }
    this.saving.set(true);
    this.errorMsg.set('');
    this.mensaje.set('');

    this.api.createCliente(this.nuevo).subscribe({
      next: (creado) => {
        this.saving.set(false);
        this.mensaje.set(`Cliente "${creado.nombreCompleto}" registrado con ID #${creado.idPersona}.`);
        this.nuevo = { pnombre: '', snombre: '', papellido: '', sapellido: '', direccion: '', telefono: '', rtn: '', idCiudad: null };
        this.cargarClientes();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'Error al registrar cliente.');
      }
    });
  }

  buscarParaEliminar(): void {
    if (!this.buscarEliminarId) return;
    this.errorMsg.set('');
    this.api.getClienteById(this.buscarEliminarId).subscribe({
      next: (c) => this.clienteEliminar.set(c),
      error: () => {
        this.clienteEliminar.set(null);
        this.errorMsg.set(`No se encontró cliente con ID ${this.buscarEliminarId}.`);
      }
    });
  }

  confirmarEliminar(): void {
    const ce = this.clienteEliminar();
    if (!ce) return;
    this.api.deleteCliente(ce.idPersona).subscribe({
      next: () => {
        this.mensaje.set(`Cliente #${ce.idPersona} eliminado.`);
        this.clienteEliminar.set(null);
        this.buscarEliminarId = null;
        this.cargarClientes();
      },
      error: (err) => {
        this.errorMsg.set(err.error?.message || 'No se pudo eliminar (puede tener órdenes asociadas).');
      }
    });
  }

  seleccionarParaEditar(c: ClienteResponse): void {
    const parts = c.nombreCompleto.split(' ').filter(Boolean);
    this.editandoId.set(c.idPersona);
    this.editForm = {
      pnombre: parts[0] ?? '',
      snombre: parts.length >= 4 ? parts[1] : '',
      papellido: parts.length >= 4 ? parts[2] : (parts[1] ?? ''),
      sapellido: parts.length >= 4 ? parts[3] : (parts[2] ?? ''),
      direccion: c.direccion ?? '',
      telefono: c.telefono ?? '',
      rtn: c.rtn ?? '',
      idCiudad: c.idCiudad ?? null
    };
  }

  guardarEdicion(): void {
    const id = this.editandoId();
    if (!id) return;
    this.saving.set(true);
    this.api.updateCliente(id, this.editForm).subscribe({
      next: () => {
        this.saving.set(false);
        this.mensaje.set(`Cliente #${id} actualizado.`);
        this.editandoId.set(null);
        this.cargarClientes();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo actualizar el cliente.');
      }
    });
  }
}
