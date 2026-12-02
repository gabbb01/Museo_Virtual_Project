using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebApiMuseoVirtual.Features.Exposiciones.Dtos;
using WebApiMuseoVirtual.Features.Exposiciones.Interfaces;

namespace WebApiMuseoVirtual.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ExposicionesController : ControllerBase
{
    private readonly IExposicionesAppService _appService;

    public ExposicionesController(IExposicionesAppService appService)
    {
        _appService = appService;
    }

    /// <summary>Listar exposiciones (filtrar por estado opcional: planificada, activa, finalizada).</summary>
    [AllowAnonymous]
    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? estado = null)
    {
        var exposiciones = await _appService.GetAllAsync(estado);
        return Ok(exposiciones);
    }

    /// <summary>Obtener exposición por ID.</summary>
    [AllowAnonymous]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var exposicion = await _appService.GetByIdAsync(id);
        if (exposicion == null) return NotFound(new { message = $"Exposición {id} no encontrada." });
        return Ok(exposicion);
    }

    /// <summary>Crear exposición (Curador o Administrador).</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CrearExposicionRequest request)
    {
        var creada = await _appService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = creada.IdExposicion }, creada);
    }

    /// <summary>Editar exposición (Curador o Administrador).</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPut("{id}")]
    public async Task<IActionResult> Update(int id, [FromBody] EditarExposicionRequest request)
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

    /// <summary>Listar obras de una exposición.</summary>
    [AllowAnonymous]
    [HttpGet("{id}/obras")]
    public async Task<IActionResult> GetObras(int id)
    {
        var obras = await _appService.GetObrasAsync(id);
        return Ok(obras);
    }

    /// <summary>Listar recorridos guiados de una exposición.</summary>
    [AllowAnonymous]
    [HttpGet("{id}/recorridos")]
    public async Task<IActionResult> GetRecorridos(int id)
    {
        var recorridos = await _appService.GetRecorridosAsync(id);
        return Ok(recorridos);
    }

    /// <summary>Agregar obra a una exposición mediante SP_AGREGAR_OBRA_EXPOSICION.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpPost("{id}/obras")]
    public async Task<IActionResult> AddObra(int id, [FromBody] AgregarObraExposicionRequest request)
    {
        try
        {
            var mensaje = await _appService.AddObraAsync(id, request);
            return Ok(new { message = mensaje });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>Quitar obra de una exposición.</summary>
    [Authorize(Roles = "Administrador,Curador Jefe,Curador Asociado")]
    [HttpDelete("{id}/obras/{idObra}")]
    public async Task<IActionResult> RemoveObra(int id, int idObra)
    {
        await _appService.RemoveObraAsync(id, idObra);
        return NoContent();
    }
}
