namespace WebApiMuseoVirtual.Features.Obras.Dtos;

public class CrearObraRequest
{
    public int IdCategoria { get; set; }
    public int IdTecnica { get; set; }
    public int? IdMovimiento { get; set; }
    public int IdEstadoConservacion { get; set; }
    public int? IdMoneda { get; set; }
    public string Titulo { get; set; } = null!;
    public short? AnioCreacion { get; set; }
    public string? Descripcion { get; set; }
    public decimal? AltoCm { get; set; }
    public decimal? AnchoCm { get; set; }
    public decimal? ProfundidadCm { get; set; }
    public bool EnVenta { get; set; }
    public decimal? Precio { get; set; }
    public DateOnly FechaIngreso { get; set; }
    public string? ImagenUrl { get; set; }
}

public class EditarObraRequest
{
    public int IdCategoria { get; set; }
    public int IdTecnica { get; set; }
    public int? IdMovimiento { get; set; }
    public int IdEstadoConservacion { get; set; }
    public int? IdMoneda { get; set; }
    public string Titulo { get; set; } = null!;
    public short? AnioCreacion { get; set; }
    public string? Descripcion { get; set; }
    public decimal? AltoCm { get; set; }
    public decimal? AnchoCm { get; set; }
    public decimal? ProfundidadCm { get; set; }
    public bool EnVenta { get; set; }
    public decimal? Precio { get; set; }
    public string? ImagenUrl { get; set; }
}

public class ObraResponse
{
    public int IdObra { get; set; }
    public int IdCategoria { get; set; }
    public int IdTecnica { get; set; }
    public int? IdMovimiento { get; set; }
    public int IdEstadoConservacion { get; set; }
    public int? IdMoneda { get; set; }
    public string Titulo { get; set; } = null!;
    public short? AnioCreacion { get; set; }
    public string? Descripcion { get; set; }
    public string? Artista { get; set; }
    public string Categoria { get; set; } = null!;
    public string Tecnica { get; set; } = null!;
    public string? Movimiento { get; set; }
    public string EstadoConservacion { get; set; } = null!;
    public decimal? AltoCm { get; set; }
    public decimal? AnchoCm { get; set; }
    public decimal? ProfundidadCm { get; set; }
    public bool EnVenta { get; set; }
    public decimal? Precio { get; set; }
    public string? Moneda { get; set; }
    public DateOnly FechaIngreso { get; set; }
    public bool Activa { get; set; }
    public string? ImagenUrl { get; set; }
}

public class CatalogoObraResponse
{
    public int IdObra { get; set; }
    public string Titulo { get; set; } = null!;
    public short? AnioCreacion { get; set; }
    public string? Artista { get; set; }
    public string Categoria { get; set; } = null!;
    public string Tecnica { get; set; } = null!;
    public string? Movimiento { get; set; }
    public string EstadoConservacion { get; set; } = null!;
    public bool EnVenta { get; set; }
    public decimal? Precio { get; set; }
    public string? Moneda { get; set; }
    public string? ImagenUrl { get; set; }
}

public class ObraMultimediaResponse
{
    public int IdMultimedia { get; set; }
    public int IdObra { get; set; }
    public string Tipo { get; set; } = null!;
    public string Url { get; set; } = null!;
    public string? Descripcion { get; set; }
    public bool EsPrincipal { get; set; }
}

public class CrearValoracionRequest
{
    public byte Puntuacion { get; set; }
    public string? Comentario { get; set; }
}

public class ValoracionResponse
{
    public int IdValoracion { get; set; }
    public int IdObra { get; set; }
    public int IdUsuario { get; set; }
    public string UsuarioNombre { get; set; } = null!;
    public byte Puntuacion { get; set; }
    public string? Comentario { get; set; }
    public DateTime Fecha { get; set; }
}

public class GuardarMultimediaRequest
{
    public string Tipo { get; set; } = string.Empty; // "audio", "modelo_3d", "imagen", "video"
    public string Url { get; set; } = string.Empty;
    public string? Descripcion { get; set; }
    public bool EsPrincipal { get; set; } = false;
}