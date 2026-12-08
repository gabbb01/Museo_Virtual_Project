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
  templateUrl: './curador-exposiciones.component.html',
  styleUrl: './curador-exposiciones.component.css'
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
