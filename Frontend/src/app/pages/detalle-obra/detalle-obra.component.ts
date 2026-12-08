import { CUSTOM_ELEMENTS_SCHEMA, Component, DestroyRef, OnInit, computed, effect, inject, signal, untracked } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import { CartService } from '../../core/services/cart.service';
import { AmbientAudioService } from '../../core/services/ambient-audio.service';
import { ToastService } from '../../core/services/toast.service';
import {
  ObraMultimediaResponse,
  ObraResponse,
  ValoracionResponse
} from '../../core/models/api.models';

@Component({
  selector: 'app-detalle-obra',
  standalone: true,
  imports: [FormsModule, RouterLink, DecimalPipe],
  schemas: [CUSTOM_ELEMENTS_SCHEMA], // permite usar la etiqueta <model-viewer>
  templateUrl: './detalle-obra.component.html',
  styleUrl: './detalle-obra.component.css'
})
export class DetalleObraComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly api = inject(MuseoApiService);
  private readonly auth = inject(AuthService);
  private readonly cart = inject(CartService);
  private readonly ambientAudio = inject(AmbientAudioService);
  private readonly toast = inject(ToastService);

  // Si se sale de la pestaña de audio o de la página mientras suena la audioguía,
  // el audio ambiental continúa.
  private readonly _alCambiarPestana = effect(() => {
    if (this.activeTab() !== 'audio') {
      untracked(() => void this.ambientAudio.resumeAfterGuide());
    }
  });
  private readonly _alSalir = inject(DestroyRef).onDestroy(() => void this.ambientAudio.resumeAfterGuide());

  /** La audioguía empezó a sonar: se pausa el audio ambiental general. */
  guiaIniciada(): void {
    this.ambientAudio.suspendForGuide();
  }

  /** La audioguía se pausó o terminó: el audio ambiental continúa. */
  guiaDetenida(): void {
    void this.ambientAudio.resumeAfterGuide();
  }

  readonly loading = signal(true);
  readonly obra = signal<ObraResponse | null>(null);
  readonly multimedia = signal<ObraMultimediaResponse[]>([]);
  readonly valoraciones = signal<ValoracionResponse[]>([]);
  readonly esFavorito = signal(false);
  readonly activeTab = signal<'imagen' | 'audio' | 'modelo_3d'>('imagen');
  readonly feedback = signal('');
  readonly errorMsg = signal('');
  readonly savingReview = signal(false);

  readonly imagenPrincipal = computed(() =>
    this.multimedia().find((m) => m.tipo === 'imagen')
  );

  readonly audioObra = computed(() =>
    this.multimedia().find((m) => m.tipo === 'audio')
  );

  readonly estado3d = signal<'cargando' | 'listo' | 'error'>('cargando');

  /**
   * Si una obra tiene varios modelos 3D registrados, prioriza rutas reales locales/subidas
   * (/models/ o /uploads/) sobre URLs externas ficticias y toma la más reciente.
   */
  readonly modeloObra = computed(() => {
    const modelos = this.multimedia()
      .filter((m) => m.tipo === 'modelo_3d' && !m.url.includes('cdn.lucem.hn'));
    if (modelos.length === 0) return undefined;
    return modelos.sort((a, b) => b.idMultimedia - a.idMultimedia)[0];
  });

  abrirModelo3d(): void {
    this.estado3d.set('cargando');
    this.activeTab.set('modelo_3d');
  }

  puntuacion = 5;
  comentario = '';

  ngOnInit(): void {
    this.route.paramMap.subscribe((params) => {
      const id = Number(params.get('id')) || 1;
      this.activeTab.set('imagen');
      this.cargarObra(id);
    });
  }

  tabLabel(): string {
    switch (this.activeTab()) {
      case 'audio': return 'Audioguía';
      case 'modelo_3d': return 'Modelo 3D';
      default: return 'Imagen';
    }
  }

  mediaActual(): ObraMultimediaResponse | undefined {
    return this.multimedia().find((m) => m.tipo === this.activeTab());
  }

  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  cargarObra(id: number): void {
    this.loading.set(true);
    this.feedback.set('');
    this.estado3d.set('cargando');
    this.multimedia.set([]);
    this.api.getObraById(id).subscribe({
      next: (o) => {
        this.obra.set(o);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
    this.api.getObraMultimedia(id).subscribe({ next: (m) => this.multimedia.set(m) });
    this.api.getValoraciones(id).subscribe({ next: (v) => this.valoraciones.set(v) });
    if (this.auth.isAuthenticated()) {
      this.api.getFavoritos().subscribe({
        next: (ids) => this.esFavorito.set(ids.includes(id))
      });
    }
  }

  agregarAlCarrito(): void {
    const o = this.obra();
    if (!o || !o.enVenta || !o.precio) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión antes de agregar obras al carrito.');
      return;
    }
    this.cart.addItem({
      idObra: o.idObra,
      titulo: o.titulo,
      artista: o.artista,
      precio: o.precio,
      moneda: o.moneda || 'HNL'
    });
    this.toast.success(`"${o.titulo}" se agregó a tu carrito.`, {
      action: { label: 'Ver carrito', route: '/carrito' }
    });
  }

  toggleFavorito(): void {
    const o = this.obra();
    if (!o) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para marcar obras como favoritas.');
      return;
    }
    this.api.toggleFavorito(o.idObra).subscribe({
      next: (res) => this.esFavorito.set(res.esFavorito)
    });
  }

  publicarValoracion(): void {
    const o = this.obra();
    if (!o) return;
    if (!this.auth.isAuthenticated()) {
      this.toast.requireLogin('Debes iniciar sesión para publicar una valoración.');
      return;
    }
    this.savingReview.set(true);
    this.errorMsg.set('');
    this.feedback.set('');
    this.api.publicarValoracion(o.idObra, { puntuacion: this.puntuacion, comentario: this.comentario }).subscribe({
      next: () => {
        this.savingReview.set(false);
        this.comentario = '';
        this.feedback.set('Valoración registrada correctamente.');
        this.api.getValoraciones(o.idObra).subscribe({ next: (v) => this.valoraciones.set(v) });
      },
      error: (err) => {
        this.savingReview.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo registrar la valoración.');
      }
    });
  }
}
