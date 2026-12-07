using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using WebApiMuseoVirtual.Features.Autenticacion.Dtos;
using WebApiMuseoVirtual.Features.Autenticacion.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Features.Autenticacion.DomainServices;

public class AuthDomainService : IAuthDomainService
{
    private readonly IConfiguration _configuration;

    public AuthDomainService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public string HashPassword(string password)
    {
        using var sha = SHA256.Create();
        var bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
        return Convert.ToHexString(bytes).ToLower();
    }

    public bool VerifyPassword(string password, string hash)
    {
        return string.Equals(HashPassword(password), hash, StringComparison.OrdinalIgnoreCase);
    }

    public string GenerateJwtToken(VwUsuariosRole usuario, out DateTime expiracion)
    {
        var jwtSection = _configuration.GetSection("Jwt");
        var key = jwtSection["Key"]
            ?? throw new InvalidOperationException("La clave JWT ('Jwt:Key') no está configurada.");
        var issuer = jwtSection["Issuer"] ?? "LucemMuseumApi";
        var audience = jwtSection["Audience"] ?? "LucemMuseumFrontend";
        var expireMinutes = int.TryParse(jwtSection["ExpireMinutes"], out var mins) ? mins : 480;

        expiracion = DateTime.UtcNow.AddMinutes(expireMinutes);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, usuario.IdPersona.ToString()),
            new(ClaimTypes.NameIdentifier, usuario.IdPersona.ToString()),
            new(JwtRegisteredClaimNames.Email, usuario.Correo),
            new(ClaimTypes.Name, usuario.NombreCompleto),
            new(ClaimTypes.Role, usuario.Rol),
            new("rol", usuario.Rol),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key));
        var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: expiracion,
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public (Persona persona, Usuario usuario) MapFromRegistroRequest(RegistroRequest request)
    {
        var persona = new Persona
        {
            Pnombre = request.Pnombre,
            Snombre = request.Snombre,
            Papellido = request.Papellido,
            Sapellido = request.Sapellido,
            Identificacion = request.Identificacion,
            FechaNacimiento = request.FechaNacimiento,
            Telefono = request.Telefono,
            Direccion = request.Direccion,
            IdCiudad = request.IdCiudad,
            FechaCreacion = DateTime.Now
        };

        var usuario = new Usuario
        {
            Correo = request.Correo.Trim().ToLower(),
            ContrasenaHash = HashPassword(request.Contrasena),
            IdRol = request.IdRol > 0 ? request.IdRol : 5, // Default: Visitante Registrado
            FechaRegistro = DateTime.Now,
            Activo = true
        };

        return (persona, usuario);
    }

    public LoginResponse MapToLoginResponse(VwUsuariosRole vw, string token, DateTime expiracion)
    {
        return new LoginResponse
        {
            IdPersona = vw.IdPersona,
            NombreCompleto = vw.NombreCompleto,
            Correo = vw.Correo,
            Rol = vw.Rol,
            Ciudad = vw.Ciudad,
            Pais = vw.Pais,
            FechaRegistro = vw.FechaRegistro,
            Token = token,
            Expiracion = expiracion
        };
    }

    public RegistroResponse MapToRegistroResponse(VwUsuariosRole vw, string token, DateTime expiracion)
    {
        return new RegistroResponse
        {
            IdPersona = vw.IdPersona,
            NombreCompleto = vw.NombreCompleto,
            Correo = vw.Correo,
            Rol = vw.Rol,
            Token = token,
            Expiracion = expiracion
        };
    }

    public PerfilUsuarioResponse MapToPerfilResponse(VwUsuariosRole vw)
    {
        return new PerfilUsuarioResponse
        {
            IdPersona = vw.IdPersona,
            NombreCompleto = vw.NombreCompleto,
            Correo = vw.Correo,
            Rol = vw.Rol,
            Ciudad = vw.Ciudad,
            Pais = vw.Pais,
            FechaRegistro = vw.FechaRegistro,
            Activo = vw.Activo
        };
    }

    public (Persona persona, Usuario usuario) MapFromGooglePayload(string correo, string? givenName, string? familyName, string? fullName)
    {
        var pnombre = !string.IsNullOrWhiteSpace(givenName)
            ? givenName.Trim()
            : (fullName?.Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? "Visitante");

        var papellido = !string.IsNullOrWhiteSpace(familyName)
            ? familyName.Trim()
            : (fullName?.Split(' ', StringSplitOptions.RemoveEmptyEntries).Skip(1).FirstOrDefault() ?? "Google");

        var persona = new Persona
        {
            Pnombre = pnombre,
            Papellido = papellido,
            FechaCreacion = DateTime.Now
        };

        var usuario = new Usuario
        {
            Correo = correo.Trim().ToLower(),
            // Contraseña aleatoria imposible de adivinar: este usuario entra solo con Google
            ContrasenaHash = HashPassword(Guid.NewGuid().ToString("N")),
            IdRol = 5, // Visitante Registrado
            FechaRegistro = DateTime.Now,
            Activo = true
        };

        return (persona, usuario);
    }
}
