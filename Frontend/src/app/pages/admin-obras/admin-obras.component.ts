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
  templateUrl: './admin-obras.component.html',
  styleUrl: './admin-obras.component.css'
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

  /** Qué archivos se subirán junto con una obra NUEVA. */
  modoMultimedia: 'ninguno' | 'imagen' | 'imagen_audio' | 'todo' = 'ninguno';
  archivoImagenNueva: File | null = null;
  archivoAudioNuevo: File | null = null;
  archivoModeloNuevo: File | null = null;

  get pideImagen(): boolean {
    return this.modoMultimedia !== 'ninguno';
  }
  get pideAudio(): boolean {
    return this.modoMultimedia === 'imagen_audio' || this.modoMultimedia === 'todo';
  }
  get pideModelo(): boolean {
    return this.modoMultimedia === 'todo';
  }

  onModoMultimediaCambiado(): void {
    // Descarta los archivos que ya no corresponden al modo elegido
    if (!this.pideImagen) this.archivoImagenNueva = null;
    if (!this.pideAudio) this.archivoAudioNuevo = null;
    if (!this.pideModelo) this.archivoModeloNuevo = null;
  }

  onArchivoNuevo(event: Event, tipo: 'imagen' | 'audio' | 'modelo'): void {
    const archivo = (event.target as HTMLInputElement).files?.[0] ?? null;
    if (tipo === 'imagen') this.archivoImagenNueva = archivo;
    else if (tipo === 'audio') this.archivoAudioNuevo = archivo;
    else this.archivoModeloNuevo = archivo;
  }

  private limpiarArchivosNuevos(): void {
    this.modoMultimedia = 'ninguno';
    this.archivoImagenNueva = null;
    this.archivoAudioNuevo = null;
    this.archivoModeloNuevo = null;
  }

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
    this.limpiarArchivosNuevos();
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
    const id = this.editandoId();

    if (!id) {
      const faltan: string[] = [];
      if (this.pideImagen && !this.archivoImagenNueva) faltan.push('la imagen');
      if (this.pideAudio && !this.archivoAudioNuevo) faltan.push('la audioguía');
      if (this.pideModelo && !this.archivoModeloNuevo) faltan.push('el modelo 3D');
      if (faltan.length > 0) {
        this.errorMsg.set(`Selecciona ${faltan.join(', ')} antes de guardar.`);
        return;
      }
    }

    this.saving.set(true);
    this.errorMsg.set('');
    this.mensaje.set('');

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
          this.cargarObras();
          const pendientes = this.archivosPendientes(creada.titulo);
          this.limpiarArchivosNuevos();
          this.subirArchivosNuevos(creada, pendientes, []);
        },
        error: (err) => {
          this.saving.set(false);
          this.errorMsg.set(err.error?.message || 'Error al crear la obra.');
        }
      });
    }
  }

  private archivosPendientes(titulo: string): { etiqueta: string; tipo: string; archivo: File; descripcion: string }[] {
    const lista: { etiqueta: string; tipo: string; archivo: File; descripcion: string }[] = [];
    if (this.pideImagen && this.archivoImagenNueva) {
      lista.push({ etiqueta: 'imagen', tipo: 'imagen', archivo: this.archivoImagenNueva, descripcion: titulo });
    }
    if (this.pideAudio && this.archivoAudioNuevo) {
      lista.push({ etiqueta: 'audioguía', tipo: 'audio', archivo: this.archivoAudioNuevo, descripcion: `Audioguía de ${titulo}` });
    }
    if (this.pideModelo && this.archivoModeloNuevo) {
      lista.push({ etiqueta: 'modelo 3D', tipo: 'modelo_3d', archivo: this.archivoModeloNuevo, descripcion: `Modelo 3D de ${titulo}` });
    }
    return lista;
  }

  /** Sube uno por uno los archivos de la obra recién creada y avisa al final qué pasó. */
  private subirArchivosNuevos(
    obra: ObraResponse,
    pendientes: { etiqueta: string; tipo: string; archivo: File; descripcion: string }[],
    fallidos: string[]
  ): void {
    const siguiente = pendientes[0];

    if (!siguiente) {
      this.saving.set(false);
      this.seleccionarObra(obra); // limpia los mensajes, por eso se escriben después
      this.mensaje.set(
        fallidos.length === 0
          ? `Obra "${obra.titulo}" creada con ID #${obra.idObra}.`
          : `Obra "${obra.titulo}" creada con ID #${obra.idObra}, pero hubo problemas con algunos archivos.`
      );
      if (fallidos.length > 0) {
        this.errorMsg.set(`No se pudo subir: ${fallidos.join(' · ')}. Puedes reintentarlo abajo, en "Multimedia de la obra".`);
      }
      return;
    }

    this.mensaje.set(`Obra "${obra.titulo}" creada (#${obra.idObra}). Subiendo ${siguiente.etiqueta}...`);
    this.api.uploadObraMultimedia(obra.idObra, siguiente.tipo, siguiente.archivo, siguiente.descripcion).subscribe({
      next: () => this.subirArchivosNuevos(obra, pendientes.slice(1), fallidos),
      error: (err) => {
        fallidos.push(`${siguiente.etiqueta} (${this.mensajeErrorSubida(err)})`);
        this.subirArchivosNuevos(obra, pendientes.slice(1), fallidos);
      }
    });
  }

  /** Traduce el error HTTP a un mensaje que explique qué pasó realmente. */
  private mensajeErrorSubida(err: { status?: number; error?: { message?: string; title?: string } }): string {
    if (err.status === 0) {
      return 'No se pudo conectar con la API. Revisa que esté encendida y que CORS permita este origen.';
    }
    if (err.status === 413) {
      return 'El archivo es demasiado grande para el servidor.';
    }
    if (err.status === 401 || err.status === 403) {
      return 'No tienes permiso para subir archivos.';
    }
    return err.error?.message || err.error?.title || `No se pudo subir el archivo (error ${err.status}).`;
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
        this.errorMsg.set(this.mensajeErrorSubida(err));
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
