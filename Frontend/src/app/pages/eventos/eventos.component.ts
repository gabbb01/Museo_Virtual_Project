import { Component, OnInit, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { MuseoApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import {
  EntradaResponse,
  EventoResponse,
  ExposicionResponse,
  TipoEntrada
} from '../../core/models/api.models';

@Component({
  selector: 'app-eventos',
  standalone: true,
  imports: [FormsModule, DatePipe, DecimalPipe],
  templateUrl: './eventos.component.html',
  styleUrl: './eventos.component.css'
})
export class EventosComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);

  readonly loading = signal(true);
  readonly saving = signal(false);
  readonly errorMsg = signal('');
  readonly eventos = signal<EventoResponse[]>([]);
  readonly tiposEntrada = signal<TipoEntrada[]>([]);
  readonly exposiciones = signal<ExposicionResponse[]>([]);
  readonly misEntradas = signal<EntradaResponse[]>([]);
  readonly entradaGenerada = signal<EntradaResponse | null>(null);

  form = {
    idTipoEntrada: 1,
    idExposicion: 1,
    idEvento: null as number | null,
    fechaVisita: new Date().toLocaleDateString('en-CA')
  };

  ngOnInit(): void {
    this.api.getEventos().subscribe({
      next: (ev) => {
        this.eventos.set(ev);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
    this.api.getTiposEntrada().subscribe({
      next: (t) => {
        this.tiposEntrada.set(t);
        if (t.length > 0) this.form.idTipoEntrada = t[0].idTipoEntrada;
      }
    });
    this.api.getExposiciones().subscribe({
      next: (e) => {
        this.exposiciones.set(e);
        if (e.length > 0) this.form.idExposicion = e[0].idExposicion;
      }
    });
    if (this.auth.isAuthenticated()) {
      this.cargarMisEntradas();
    }
  }

  cargarMisEntradas(): void {
    this.api.getMisEntradas().subscribe({
      next: (data) => this.misEntradas.set(data)
    });
  }

  comprarEntrada(): void {
    const user = this.auth.currentUser();
    if (!user) return;

    this.saving.set(true);
    this.errorMsg.set('');

    this.api.crearEntrada({
      idTipoEntrada: this.form.idTipoEntrada,
      idUsuario: user.idPersona,
      idExposicion: this.form.idExposicion,
      idEvento: this.form.idEvento,
      fechaVisita: this.form.fechaVisita
    }).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.entradaGenerada.set(res);
        this.cargarMisEntradas();
      },
      error: (err) => {
        this.saving.set(false);
        this.errorMsg.set(err.error?.message || 'No se pudo generar la entrada.');
      }
    });
  }
}
