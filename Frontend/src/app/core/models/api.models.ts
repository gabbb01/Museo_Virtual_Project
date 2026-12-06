export interface LoginRequest {
  correo: string;
  contrasena: string;
}

export interface LoginResponse {
  idPersona: number;
  nombreCompleto: string;
  correo: string;
  rol: string;
  ciudad?: string | null;
  pais?: string | null;
  fechaRegistro: string;
  token: string;
  expiracion: string;
}

export interface RegistroRequest {
  pnombre: string;
  snombre?: string | null;
  papellido: string;
  sapellido?: string | null;
  identificacion?: string | null;
  fechaNacimiento?: string | null;
  telefono?: string | null;
  direccion?: string | null;
  idCiudad?: number | null;
  correo: string;
  contrasena: string;
  idRol: number;
}

export interface RegistroResponse {
  idPersona: number;
  nombreCompleto: string;
  correo: string;
  rol: string;
  token: string;
  expiracion: string;
}

export interface PerfilUsuarioResponse {
  idPersona: number;
  nombreCompleto: string;
  correo: string;
  rol: string;
  ciudad?: string | null;
  pais?: string | null;
  fechaRegistro: string;
  activo: boolean;
}

export interface CatalogoObraResponse {
  idObra: number;
  titulo: string;
  anioCreacion?: number | null;
  artista?: string | null;
  categoria: string;
  tecnica: string;
  movimiento?: string | null;
  estadoConservacion: string;
  enVenta: boolean;
  precio?: number | null;
  moneda?: string | null;
  imagenUrl?: string | null;
}

export interface ObraResponse {
  idObra: number;
  idCategoria: number;
  idTecnica: number;
  idMovimiento?: number | null;
  idEstadoConservacion: number;
  idMoneda?: number | null;
  titulo: string;
  anioCreacion?: number | null;
  descripcion?: string | null;
  artista?: string | null;
  categoria: string;
  tecnica: string;
  movimiento?: string | null;
  estadoConservacion: string;
  altoCm?: number | null;
  anchoCm?: number | null;
  profundidadCm?: number | null;
  enVenta: boolean;
  precio?: number | null;
  moneda?: string | null;
  fechaIngreso: string;
  activa: boolean;
  imagenUrl?: string | null;
}

export interface CrearObraRequest {
  idCategoria: number;
  idTecnica: number;
  idMovimiento?: number | null;
  idEstadoConservacion: number;
  idMoneda?: number | null;
  titulo: string;
  anioCreacion?: number | null;
  descripcion?: string | null;
  altoCm?: number | null;
  anchoCm?: number | null;
  profundidadCm?: number | null;
  enVenta: boolean;
  precio?: number | null;
  fechaIngreso: string;
  imagenUrl?: string | null;
}

export interface EditarObraRequest {
  idCategoria: number;
  idTecnica: number;
  idMovimiento?: number | null;
  idEstadoConservacion: number;
  idMoneda?: number | null;
  titulo: string;
  anioCreacion?: number | null;
  descripcion?: string | null;
  altoCm?: number | null;
  anchoCm?: number | null;
  profundidadCm?: number | null;
  enVenta: boolean;
  precio?: number | null;
  imagenUrl?: string | null;
}

export interface ObraMultimediaResponse {
  idMultimedia: number;
  idObra: number;
  tipo: 'imagen' | 'video' | 'audio' | 'modelo_3d';
  url: string;
  descripcion?: string | null;
  esPrincipal: boolean;
}

export interface ValoracionResponse {
  idValoracion: number;
  idObra: number;
  idUsuario: number;
  usuarioNombre: string;
  puntuacion: number;
  comentario?: string | null;
  fecha: string;
}

export interface CrearValoracionRequest {
  puntuacion: number;
  comentario?: string | null;
}

export interface ClienteResponse {
  idPersona: number;
  nombreCompleto: string;
  identificacion?: string | null;
  fechaNacimiento?: string | null;
  telefono?: string | null;
  direccion?: string | null;
  idCiudad?: number | null;
  ciudad?: string | null;
  rtn?: string | null;
  direccionEnvio?: string | null;
  fechaAlta: string;
  totalCompras: number;
}

export interface CrearClienteRequest {
  pnombre: string;
  snombre?: string | null;
  papellido: string;
  sapellido?: string | null;
  identificacion?: string | null;
  fechaNacimiento?: string | null;
  telefono?: string | null;
  direccion?: string | null;
  idCiudad?: number | null;
  rtn?: string | null;
  direccionEnvio?: string | null;
}

export interface EditarClienteRequest extends CrearClienteRequest {}

export interface ExposicionResponse {
  idExposicion: number;
  idSala: number;
  titulo: string;
  descripcion?: string | null;
  salaVirtual: string;
  urlEntorno3d?: string | null;
  capacidadVisitantes: number;
  fechaInicio: string;
  fechaFin?: string | null;
  esPermanente: boolean;
  estado: string;
  curador?: string | null;
  totalObrasExhibidas: number;
  imagenUrl?: string | null;
}

export interface CrearExposicionRequest {
  idSala: number;
  titulo: string;
  descripcion?: string | null;
  fechaInicio: string;
  fechaFin?: string | null;
  esPermanente: boolean;
  estado?: string | null;
}

export interface EditarExposicionRequest {
  idSala: number;
  titulo: string;
  descripcion?: string | null;
  fechaInicio: string;
  fechaFin?: string | null;
  esPermanente: boolean;
  estado: string;
}

export interface ObraEnExposicionResponse {
  idObra: number;
  titulo: string;
  ordenVisualizacion: number;
  posicionEnSala?: string | null;
}

export interface AgregarObraExposicionRequest {
  idObra: number;
  ordenVisualizacion: number;
  posicionEnSala?: string | null;
}

export interface RecorridoParadaResponse {
  idParada: number;
  idObra: number;
  obraTitulo: string;
  orden: number;
  narracion?: string | null;
}

export interface RecorridoVirtualResponse {
  idRecorrido: number;
  idExposicion: number;
  nombre: string;
  descripcion?: string | null;
  duracionEstimadaMin?: number | null;
  paradas: RecorridoParadaResponse[];
}

export interface EventoResponse {
  idEvento: number;
  titulo: string;
  descripcion?: string | null;
  tipoEvento: string;
  exposicion?: string | null;
  fechaHoraInicio: string;
  fechaHoraFin: string;
  cupoMaximo?: number | null;
  enlaceTransmision?: string | null;
  estado: string;
}

export interface CrearEntradaRequest {
  idTipoEntrada: number;
  idUsuario: number;
  idExposicion: number;
  idEvento?: number | null;
  fechaVisita: string;
}

export interface EntradaResponse {
  idEntrada: number;
  codigoQr: string;
  tipoEntrada: string;
  exposicion: string;
  evento?: string | null;
  fechaVisita: string;
  fechaCompra: string;
  usada: boolean;
}

export interface CrearOrdenRequest {
  idCliente: number;
  idMoneda: number;
  idMetodoPago: number;
  direccionEnvio?: string | null;
  referencia?: string | null;
  pagarInmediatamente?: boolean;
  detalles: { idObra: number; cantidad: number }[];
}

export interface RegistrarPagoRequest {
  idMetodoPago: number;
  monto: number;
  referencia?: string | null;
}

export interface PagoRegistradoResponse {
  idOrden: number;
  estadoOrden: string;
  mensaje: string;
  total: number;
  saldoPendiente: number;
}

export interface OrdenCompraResponse {
  idOrden: number;
  fechaOrden: string;
  cliente: string;
  estadoOrden: string;
  moneda: string;
  subtotal: number;
  impuesto: number;
  total: number;
  ordenesCreadas?: OrdenCompraResponse[] | null;
}

export interface HistorialOrdenResponse {
  idOrden: number;
  fechaOrden: string;
  cliente: string;
  rtn?: string | null;
  estadoOrden: string;
  moneda: string;
  subtotal: number;
  impuesto: number;
  total: number;
  saldoPendiente: number;
}

export interface CartItem {
  idObra: number;
  titulo: string;
  artista?: string | null;
  precio: number;
  moneda: string;
  cantidad: number;
}

export interface CategoriaObra { idCategoria: number; nombre: string; }
export interface Tecnica { idTecnica: number; nombre: string; }
export interface MovimientoArtistico { idMovimiento: number; nombre: string; }
export interface EstadoConservacion { idEstadoConservacion: number; nombre: string; }
export interface SalaVirtual { idSala: number; nombre: string; capacidadVisitantes: number; }
export interface MetodoPago { idMetodoPago: number; nombre: string; }
export interface TipoEntrada { idTipoEntrada: number; idMoneda: number; nombre: string; precio: number; }
export interface TipoEvento { idTipoEvento: number; nombre: string; }
export interface Moneda { idMoneda: number; codigo: string; nombre: string; simbolo: string; }
export interface Rol { idRol: number; nombre: string; descripcion?: string; }
export interface Ciudad { idCiudad: number; idPais: number; nombre: string; }
