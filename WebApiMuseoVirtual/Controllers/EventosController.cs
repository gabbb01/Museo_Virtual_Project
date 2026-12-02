using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebApiMuseoVirtual.Features.Eventos.Dtos;
using WebApiMuseoVirtual.Features.Eventos.Interfaces;

namespace WebApiMuseoVirtual.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EventosController : ControllerBase
{
    private readonly IEventosAppService _appService;

    public EventosController(IEventosAppService appService)
    {
        _appService = appService;
    }

    /// <summary>Listar todos los eventos.</summary>
    [AllowAnonymous]
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var eventos = await _appService.GetAllAsync();
        return Ok(eventos);
    }

    /// <summary>Obtener evento por ID.</summary>
    [AllowAnonymous]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var evento = await _appService.GetByIdAsync(id);
        if (evento == null) return NotFound(new { message = $"Evento {id} no encontrado." });
        return Ok(evento);
    }

    /// <summary>Crear evento.</summary>
    [Authorize(Roles = "Administrador,Coordinador de Eventos,Curador Jefe")]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CrearEventoRequest request)
    {
        var creado = await _appService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = creado.IdEvento }, creado);
    }

    /// <summary>Crear entrada para una exposición/evento mediante SP_COMPRAR_ENTRADA (genera QR).</summary>
    [Authorize]
    [HttpPost("entradas")]
    public async Task<IActionResult> CrearEntrada([FromBody] CrearEntradaRequest request)
    {
        if (request.IdUsuario <= 0 && int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var userId))
            request.IdUsuario = userId;

        try
        {
            var entrada = await _appService.CrearEntradaAsync(request);
            return CreatedAtAction(nameof(GetEntradasByUsuario), new { idUsuario = request.IdUsuario }, entrada);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>Consultar entradas del usuario autenticado.</summary>
    [Authorize]
    [HttpGet("entradas/mis-entradas")]
    public async Task<IActionResult> GetMisEntradas()
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var userId))
            return Unauthorized();

        var entradas = await _appService.GetEntradasByUsuarioAsync(userId);
        return Ok(entradas);
    }

    /// <summary>Consultar entradas de un usuario.</summary>
    [Authorize]
    [HttpGet("entradas/usuario/{idUsuario}")]
    public async Task<IActionResult> GetEntradasByUsuario(int idUsuario)
    {
        var entradas = await _appService.GetEntradasByUsuarioAsync(idUsuario);
        return Ok(entradas);
    }
}
