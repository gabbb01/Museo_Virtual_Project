using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebApiMuseoVirtual.Features.Autenticacion.Dtos;
using WebApiMuseoVirtual.Features.Autenticacion.Interfaces;

namespace WebApiMuseoVirtual.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthAppService _appService;

    public AuthController(IAuthAppService appService)
    {
        _appService = appService;
    }

    /// <summary>Login: valida credenciales y retorna token JWT + datos del usuario y rol.</summary>
    [AllowAnonymous]
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest request)
    {
        var resultado = await _appService.LoginAsync(request);
        if (resultado == null)
            return Unauthorized(new { message = "Correo o contraseña incorrectos." });
        return Ok(resultado);
    }

    /// <summary>Registro: crea Persona + Usuario y retorna token JWT.</summary>
    [AllowAnonymous]
    [HttpPost("registro")]
    public async Task<IActionResult> Registro([FromBody] RegistroRequest request)
    {
        try
        {
            var creado = await _appService.RegistroAsync(request);
            return CreatedAtAction(nameof(GetPerfil), null, creado);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>Obtiene el perfil del usuario autenticado desde el token JWT.</summary>
    [Authorize]
    [HttpGet("me")]
    public async Task<IActionResult> GetPerfil()
    {
        var idClaim = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!int.TryParse(idClaim, out var idPersona))
            return Unauthorized();

        var perfil = await _appService.GetPerfilAsync(idPersona);
        if (perfil == null)
            return NotFound(new { message = "Usuario no encontrado." });

        return Ok(perfil);
    }

    /// <summary>Login con Google: valida el ID Token de Google y retorna token JWT.</summary>
    [AllowAnonymous]
    [HttpPost("google")]
    public async Task<IActionResult> LoginGoogle([FromBody] GoogleLoginRequest request)
    {
        var resultado = await _appService.LoginGoogleAsync(request);
        if (resultado == null)
            return Unauthorized(new { message = "No se pudo validar la cuenta de Google o el usuario está inactivo." });

        return Ok(resultado);
    }
}
