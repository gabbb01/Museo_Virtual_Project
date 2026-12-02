using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebApiMuseoVirtual.Features.OrdenesCompra.Dtos;
using WebApiMuseoVirtual.Features.OrdenesCompra.Interfaces;

namespace WebApiMuseoVirtual.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class OrdenesCompraController : ControllerBase
{
    private readonly IOrdenesCompraAppService _appService;

    public OrdenesCompraController(IOrdenesCompraAppService appService)
    {
        _appService = appService;
    }

    /// <summary>Historial de órdenes del cliente autenticado.</summary>
    [HttpGet("mis-ordenes")]
    public async Task<IActionResult> GetMisOrdenes()
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idCliente))
            return Unauthorized();

        var historial = await _appService.GetHistorialClienteAsync(idCliente);
        return Ok(historial);
    }

    /// <summary>Historial de órdenes de un cliente.</summary>
    [HttpGet("cliente/{idCliente}")]
    public async Task<IActionResult> GetHistorial(int idCliente)
    {
        var historial = await _appService.GetHistorialClienteAsync(idCliente);
        return Ok(historial);
    }

    /// <summary>Obtener detalle de una orden.</summary>
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var orden = await _appService.GetByIdAsync(id);
        if (orden == null) return NotFound(new { message = $"Orden {id} no encontrada." });
        return Ok(orden);
    }

    /// <summary>Crear orden de compra mediante SP_CREAR_ORDEN_COMPRA y (opcionalmente) registrar pago con SP_REGISTRAR_PAGO.</summary>
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CrearOrdenRequest request)
    {
        try
        {
            if (request.IdCliente <= 0 && int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var userId))
                request.IdCliente = userId;

            var creada = await _appService.CreateAsync(request);
            return CreatedAtAction(nameof(GetById), new { id = creada.IdOrden }, creada);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>Registrar pago sobre una orden pendiente mediante SP_REGISTRAR_PAGO.</summary>
    [HttpPost("{id}/pagos")]
    public async Task<IActionResult> RegistrarPago(int id, [FromBody] RegistrarPagoRequest request)
    {
        try
        {
            var resultado = await _appService.RegistrarPagoAsync(id, request);
            return Ok(resultado);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { message = ex.Message });
        }
    }
}
