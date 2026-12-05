using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebApiMuseoVirtual.Features.Obras.Dtos;
using WebApiMuseoVirtual.Features.Obras.Interfaces;

namespace WebApiMuseoVirtual.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ObrasController : ControllerBase
{
    /// <summary>Subir archivo multimedia (audio .mp3 o modelo 3D .glb) al servidor.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPost("{id}/multimedia/upload")]
    public async Task<IActionResult> UploadMultimedia(
        int id,
        [FromForm] string tipo,
        [FromForm] string? descripcion,
        IFormFile archivo)
    {
        if (archivo == null || archivo.Length == 0)
            return BadRequest(new { message = "Selecciona un archivo válido." });

        var tipoNorm = tipo?.Trim().ToLower() ?? "audio";
        var subcarpeta = tipoNorm == "modelo_3d" ? "models" : (tipoNorm == "audio" ? "audios" : "images/obras");

        // Apunta a Frontend/public/<subcarpeta> (ajusta la ruta relativa si tu API corre desde bin/Debug)
        var rutaPublicaFrontend = Path.GetFullPath(Path.Combine(Directory.GetCurrentDirectory(), "..", "Frontend", "public", subcarpeta));
        Directory.CreateDirectory(rutaPublicaFrontend);

        var nombreLimpio = Path.GetFileName(archivo.FileName).Replace(" ", "-").ToLower();
        var rutaCompleta = Path.Combine(rutaPublicaFrontend, nombreLimpio);

        using (var stream = new FileStream(rutaCompleta, FileMode.Create))
        {
            await archivo.CopyToAsync(stream);
        }

        var urlRelativa = $"/{subcarpeta}/{nombreLimpio}";
        var media = await _appService.AddOrUpdateMultimediaAsync(id, new GuardarMultimediaRequest
        {
            Tipo = tipoNorm,
            Url = urlRelativa,
            Descripcion = descripcion,
            EsPrincipal = tipoNorm == "imagen"
        });

        return Ok(media);
    }
    private readonly IObrasAppService _appService;

    public ObrasController(IObrasAppService appService)
    {
        _appService = appService;
    }

    /// <summary>Listar obras. Filtrar por activa=true|false.</summary>
    [AllowAnonymous]
    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] bool? activa)
    {
        var obras = await _appService.GetAllAsync(activa);
        return Ok(obras);
    }

    /// <summary>Catálogo público de obras (usa vista vw_catalogo_obra).</summary>
    [AllowAnonymous]
    [HttpGet("catalogo")]
    public async Task<IActionResult> GetCatalogo()
    {
        var catalogo = await _appService.GetCatalogoAsync();
        return Ok(catalogo);
    }

    /// <summary>Obtener IDs de obras favoritas del usuario autenticado.</summary>
    [Authorize]
    [HttpGet("favoritos")]
    public async Task<IActionResult> GetFavoritos()
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idUsuario))
            return Unauthorized();

        var ids = await _appService.GetFavoritosIdsAsync(idUsuario);
        return Ok(ids);
    }

    /// <summary>Obtener obra por ID.</summary>
    [AllowAnonymous]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var obra = await _appService.GetByIdAsync(id);
        if (obra == null) return NotFound(new { message = $"Obra {id} no encontrada." });
        return Ok(obra);
    }

    /// <summary>Obtener multimedia de una obra.</summary>
    [AllowAnonymous]
    [HttpGet("{id}/multimedia")]
    public async Task<IActionResult> GetMultimedia(int id)
    {
        var media = await _appService.GetMultimediaAsync(id);
        return Ok(media);
    }
    /// <summary>Agregar o actualizar recurso multimedia (audio, modelo 3D, imagen) de una obra.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPost("{id}/multimedia")]
    public async Task<IActionResult> SaveMultimedia(int id, [FromBody] GuardarMultimediaRequest request)
    {
        try
        {
            var media = await _appService.AddOrUpdateMultimediaAsync(id, request);
            return Ok(media);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
    /// <summary>Obtener valoraciones de una obra.</summary>
    [AllowAnonymous]
    [HttpGet("{id}/valoraciones")]
    public async Task<IActionResult> GetValoraciones(int id)
    {
        var valoraciones = await _appService.GetValoracionesAsync(id);
        return Ok(valoraciones);
    }

    /// <summary>Registrar valoración de una obra mediante SP_REGISTRAR_VALORACION.</summary>
    [Authorize]
    [HttpPost("{id}/valoraciones")]
    public async Task<IActionResult> PublicarValoracion(int id, [FromBody] CrearValoracionRequest request)
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idUsuario))
            return Unauthorized();

        try
        {
            var valoracion = await _appService.AddOrUpdateValoracionAsync(idUsuario, id, request);
            return Ok(valoracion);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>Marcar o desmarcar obra como favorita.</summary>
    [Authorize]
    [HttpPost("{id}/favorito")]
    public async Task<IActionResult> ToggleFavorito(int id)
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idUsuario))
            return Unauthorized();

        var esFavorito = await _appService.ToggleFavoritoAsync(idUsuario, id);
        return Ok(new { esFavorito });
    }

    /// <summary>Crear nueva obra.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CrearObraRequest request)
    {
        var creada = await _appService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = creada.IdObra }, creada);
    }

    /// <summary>Editar obra.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPut("{id}")]
    public async Task<IActionResult> Update(int id, [FromBody] EditarObraRequest request)
    {
        try
        {
            var actualizada = await _appService.UpdateAsync(id, request);
            return Ok(actualizada);
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { message = ex.Message });
        }
    }

    /// <summary>Activar o desactivar obra.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPatch("{id}/activa")]
    public async Task<IActionResult> SetActiva(int id, [FromQuery] bool activa)
    {
        try
        {
            var obra = await _appService.SetActivaAsync(id, activa);
            return Ok(obra);
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { message = ex.Message });
        }
    }
}
