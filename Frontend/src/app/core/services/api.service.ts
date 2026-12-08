import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable, map } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  AgregarObraExposicionRequest,
  CatalogoObraResponse,
  CategoriaObra,
  Ciudad,
  ClienteResponse,
  CrearClienteRequest,
  CrearEntradaRequest,
  CrearExposicionRequest,
  CrearObraRequest,
  CrearOrdenRequest,
  CrearValoracionRequest,
  EditarClienteRequest,
  EditarExposicionRequest,
  EditarObraRequest,
  EntradaResponse,
  EstadoConservacion,
  EventoResponse,
  ExposicionResponse,
  HistorialOrdenResponse,
  MetodoPago,
  Moneda,
  MovimientoArtistico,
  ObraEnExposicionResponse,
  ObraMultimediaResponse,
  ObraResponse,
  OrdenCompraResponse,
  PagoRegistradoResponse,
  RecorridoVirtualResponse,
  RegistrarPagoRequest,
  Rol,
  SalaVirtual,
  Tecnica,
  TipoEntrada,
  TipoEvento,
  ValoracionResponse
} from '../models/api.models';

@Injectable({ providedIn: 'root' })
export class MuseoApiService {
  private readonly http = inject(HttpClient);
  private readonly api = environment.apiUrl;

  /** Los archivos subidos viven en la API (/uploads/...): se convierten en URL completa. */
  private resolverMedia(url?: string | null): string | null | undefined {
    const origen = environment.apiUrl.replace(/\/api\/?$/, '');
    return url && url.startsWith('/uploads/') ? origen + url : url;
  }

  // ── Obras ────────────────────────────────────────────────────────────────
  getCatalogoObras(): Observable<CatalogoObraResponse[]> {
    return this.http.get<CatalogoObraResponse[]>(`${this.api}/obras/catalogo`).pipe(
      map((lista) => lista.map((o) => ({ ...o, imagenUrl: this.resolverMedia(o.imagenUrl) })))
    );
  }

  getObras(activa?: boolean): Observable<ObraResponse[]> {
    let params = new HttpParams();
    if (activa !== undefined) {
      params = params.set('activa', String(activa));
    }
    return this.http.get<ObraResponse[]>(`${this.api}/obras`, { params });
  }

  getObraById(id: number): Observable<ObraResponse> {
    return this.http.get<ObraResponse>(`${this.api}/obras/${id}`);
  }

  createObra(req: CrearObraRequest): Observable<ObraResponse> {
    return this.http.post<ObraResponse>(`${this.api}/obras`, req);
  }

  updateObra(id: number, req: EditarObraRequest): Observable<ObraResponse> {
    return this.http.put<ObraResponse>(`${this.api}/obras/${id}`, req);
  }

  setObraActiva(id: number, activa: boolean): Observable<ObraResponse> {
    return this.http.patch<ObraResponse>(`${this.api}/obras/${id}/activa`, null, {
      params: { activa: String(activa) }
    });
  }

 getObraMultimedia(id: number): Observable<ObraMultimediaResponse[]> {
    return this.http.get<ObraMultimediaResponse[]>(`${this.api}/obras/${id}/multimedia`).pipe(
      map((lista) => lista.map((m) => ({ ...m, url: this.resolverMedia(m.url) ?? m.url })))
    );
  }

  saveObraMultimedia(
    id: number,
    req: { tipo: string; url: string; descripcion?: string | null; esPrincipal?: boolean }
  ): Observable<ObraMultimediaResponse> {
    return this.http.post<ObraMultimediaResponse>(`${this.api}/obras/${id}/multimedia`, req);
  }
  uploadObraMultimedia(
    id: number,
    tipo: string,
    archivo: File,
    descripcion?: string
  ): Observable<ObraMultimediaResponse> {
    const formData = new FormData();
    formData.append('tipo', tipo);
    formData.append('archivo', archivo);
    if (descripcion) {
      formData.append('descripcion', descripcion);
    }
    return this.http.post<ObraMultimediaResponse>(`${this.api}/obras/${id}/multimedia/upload`, formData);
  }

  getValoraciones(id: number): Observable<ValoracionResponse[]> {
    return this.http.get<ValoracionResponse[]>(`${this.api}/obras/${id}/valoraciones`);
  }

  publicarValoracion(id: number, req: CrearValoracionRequest): Observable<ValoracionResponse> {
    return this.http.post<ValoracionResponse>(`${this.api}/obras/${id}/valoraciones`, req);
  }

  getFavoritos(): Observable<number[]> {
    return this.http.get<number[]>(`${this.api}/obras/favoritos`);
  }

  toggleFavorito(id: number): Observable<{ esFavorito: boolean }> {
    return this.http.post<{ esFavorito: boolean }>(`${this.api}/obras/${id}/favorito`, {});
  }

  // ── Exposiciones ─────────────────────────────────────────────────────────
  getExposiciones(estado?: string): Observable<ExposicionResponse[]> {
    let params = new HttpParams();
    if (estado) params = params.set('estado', estado);
    return this.http.get<ExposicionResponse[]>(`${this.api}/exposiciones`, { params }).pipe(
      map((lista) => lista.map((e) => ({ ...e, imagenUrl: this.resolverMedia(e.imagenUrl) })))
    );
  }

  createExposicion(req: CrearExposicionRequest): Observable<ExposicionResponse> {
    return this.http.post<ExposicionResponse>(`${this.api}/exposiciones`, req);
  }

  updateExposicion(id: number, req: EditarExposicionRequest): Observable<ExposicionResponse> {
    return this.http.put<ExposicionResponse>(`${this.api}/exposiciones/${id}`, req);
  }

  getObrasExposicion(id: number): Observable<ObraEnExposicionResponse[]> {
    return this.http.get<ObraEnExposicionResponse[]>(`${this.api}/exposiciones/${id}/obras`);
  }

  addObraExposicion(id: number, req: AgregarObraExposicionRequest): Observable<{ message: string }> {
    return this.http.post<{ message: string }>(`${this.api}/exposiciones/${id}/obras`, req);
  }

  removeObraExposicion(id: number, idObra: number): Observable<void> {
    return this.http.delete<void>(`${this.api}/exposiciones/${id}/obras/${idObra}`);
  }

  getRecorridosExposicion(id: number): Observable<RecorridoVirtualResponse[]> {
    return this.http.get<RecorridoVirtualResponse[]>(`${this.api}/exposiciones/${id}/recorridos`);
  }

  // ── Eventos y Entradas ───────────────────────────────────────────────────
  getEventos(): Observable<EventoResponse[]> {
    return this.http.get<EventoResponse[]>(`${this.api}/eventos`);
  }

  crearEntrada(req: CrearEntradaRequest): Observable<EntradaResponse> {
    return this.http.post<EntradaResponse>(`${this.api}/eventos/entradas`, req);
  }

  getMisEntradas(): Observable<EntradaResponse[]> {
    return this.http.get<EntradaResponse[]>(`${this.api}/eventos/entradas/mis-entradas`);
  }

  // ── Clientes ─────────────────────────────────────────────────────────────
  getClientes(idCiudad?: number | null, tieneCompras?: boolean | null): Observable<ClienteResponse[]> {
    let params = new HttpParams();
    if (idCiudad) params = params.set('idCiudad', String(idCiudad));
    if (tieneCompras !== null && tieneCompras !== undefined) {
      params = params.set('tieneCompras', String(tieneCompras));
    }
    return this.http.get<ClienteResponse[]>(`${this.api}/clientes`, { params });
  }

  getClienteById(id: number): Observable<ClienteResponse> {
    return this.http.get<ClienteResponse>(`${this.api}/clientes/${id}`);
  }

  createCliente(req: CrearClienteRequest): Observable<ClienteResponse> {
    return this.http.post<ClienteResponse>(`${this.api}/clientes`, req);
  }

  updateCliente(id: number, req: EditarClienteRequest): Observable<ClienteResponse> {
    return this.http.put<ClienteResponse>(`${this.api}/clientes/${id}`, req);
  }

  deleteCliente(id: number): Observable<void> {
    return this.http.delete<void>(`${this.api}/clientes/${id}`);
  }

  // ── Órdenes de Compra ────────────────────────────────────────────────────
  crearOrden(req: CrearOrdenRequest): Observable<OrdenCompraResponse> {
    return this.http.post<OrdenCompraResponse>(`${this.api}/ordenescompra`, req);
  }

  registrarPago(idOrden: number, req: RegistrarPagoRequest): Observable<PagoRegistradoResponse> {
    return this.http.post<PagoRegistradoResponse>(`${this.api}/ordenescompra/${idOrden}/pagos`, req);
  }

  getMisOrdenes(): Observable<HistorialOrdenResponse[]> {
    return this.http.get<HistorialOrdenResponse[]>(`${this.api}/ordenescompra/mis-ordenes`);
  }

  // ── Catálogos ────────────────────────────────────────────────────────────
  getCategorias(): Observable<CategoriaObra[]> {
    return this.http.get<CategoriaObra[]>(`${this.api}/catalogos/categorias`);
  }

  getTecnicas(): Observable<Tecnica[]> {
    return this.http.get<Tecnica[]>(`${this.api}/catalogos/tecnicas`);
  }

  getMovimientos(): Observable<MovimientoArtistico[]> {
    return this.http.get<MovimientoArtistico[]>(`${this.api}/catalogos/movimientos`);
  }

  getEstadosConservacion(): Observable<EstadoConservacion[]> {
    return this.http.get<EstadoConservacion[]>(`${this.api}/catalogos/estados-conservacion`);
  }

  getSalasVirtuales(): Observable<SalaVirtual[]> {
    return this.http.get<SalaVirtual[]>(`${this.api}/catalogos/salas-virtuales`);
  }

  getMetodosPago(): Observable<MetodoPago[]> {
    return this.http.get<MetodoPago[]>(`${this.api}/catalogos/metodos-pago`);
  }

  getTiposEntrada(): Observable<TipoEntrada[]> {
    return this.http.get<TipoEntrada[]>(`${this.api}/catalogos/tipos-entrada`);
  }

  getTiposEvento(): Observable<TipoEvento[]> {
    return this.http.get<TipoEvento[]>(`${this.api}/catalogos/tipos-evento`);
  }

  getMonedas(): Observable<Moneda[]> {
    return this.http.get<Moneda[]>(`${this.api}/catalogos/monedas`);
  }

  getRoles(): Observable<Rol[]> {
    return this.http.get<Rol[]>(`${this.api}/catalogos/roles`);
  }

  getCiudades(): Observable<Ciudad[]> {
    return this.http.get<Ciudad[]>(`${this.api}/catalogos/ciudades`);
  }
}
