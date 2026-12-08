import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterLink, ActivatedRoute } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { MuseoApiService } from '../../core/services/api.service';
import { CatalogoObraResponse } from '../../core/models/api.models';

@Component({
  selector: 'app-inicio',
  standalone: true,
  imports: [RouterLink],
  templateUrl: './inicio.component.html',
  styleUrl: './inicio.component.css'
})
export class InicioComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly api = inject(MuseoApiService);
  private readonly route = inject(ActivatedRoute);
  readonly permisoError = signal(false);
  readonly obraPrincipal = signal<CatalogoObraResponse | null>(null);
  readonly destacadas = signal<CatalogoObraResponse[]>([]);

  ngOnInit(): void {
    this.route.queryParamMap.subscribe((params) => {
      this.permisoError.set(params.get('error') === 'sin-permiso');
    });

    this.api.getCatalogoObras().subscribe({
      next: (obras) => {
        const conImagen = obras.filter((o) => !!o.imagenUrl);
        const lista = conImagen.length > 0 ? conImagen : obras;
        const estrella = lista.find((o) => o.titulo.toLowerCase().includes('noche estrellada')) ?? lista[0] ?? null;
        this.obraPrincipal.set(estrella);
        this.destacadas.set(lista.filter((o) => o.idObra !== estrella?.idObra).slice(0, 4));
      }
    });
  }

  ocultarImagen(event: Event): void {
    (event.target as HTMLImageElement).style.display = 'none';
  }
}
