import { Component, OnInit, inject, signal } from '@angular/core';
import { DatePipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { MuseoApiService } from '../../core/services/api.service';
import {
  ExposicionResponse,
  ObraEnExposicionResponse,
  RecorridoVirtualResponse
} from '../../core/models/api.models';

@Component({
  selector: 'app-exposiciones',
  standalone: true,
  imports: [DatePipe, RouterLink],
  templateUrl: './exposiciones.component.html',
  styleUrl: './exposiciones.component.css'
})
export class ExposicionesComponent implements OnInit {
  private readonly api = inject(MuseoApiService);

  readonly loading = signal(true);
  readonly exposiciones = signal<ExposicionResponse[]>([]);
  readonly seleccionada = signal<ExposicionResponse | null>(null);
  readonly obrasSala = signal<ObraEnExposicionResponse[]>([]);
  readonly recorridos = signal<RecorridoVirtualResponse[]>([]);
  readonly salaAbierta = signal(false);
  readonly paradaActiva = signal<number | null>(null);

  ngOnInit(): void {
    this.api.getExposiciones().subscribe({
      next: (data) => {
        this.exposiciones.set(data);
        this.loading.set(false);
        if (data.length > 0) {
          this.seleccionarExpo(data[0]);
        }
      },
      error: () => this.loading.set(false)
    });
  }

  /** Si la imagen no carga, se oculta y se ve el degradado de respaldo. */
  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }

  seleccionarExpo(expo: ExposicionResponse): void {
    this.seleccionada.set(expo);
    this.salaAbierta.set(false);
    this.paradaActiva.set(null);
    this.api.getObrasExposicion(expo.idExposicion).subscribe({
      next: (obras) => this.obrasSala.set(obras)
    });
    this.cargarRecorridos(expo.idExposicion);
  }

  cargarRecorridos(idExposicion: number): void {
    this.api.getRecorridosExposicion(idExposicion).subscribe({
      next: (rec) => this.recorridos.set(rec)
    });
  }

  avanzarParada(total: number): void {
    if (total === 0) return;
    const current = this.paradaActiva();
    if (current === null) {
      this.paradaActiva.set(0);
    } else {
      this.paradaActiva.set((current + 1) % total);
    }
  }
}
