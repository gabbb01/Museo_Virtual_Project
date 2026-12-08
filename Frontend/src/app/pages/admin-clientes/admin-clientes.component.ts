import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { Ciudad, ClienteResponse } from '../../core/models/api.models';

@Component({
  selector: 'app-admin-clientes',
  standalone: true,
  imports: [FormsModule, DatePipe],
  templateUrl: './admin-clientes.component.html',
  styleUrl: './admin-clientes.component.css'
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
