using WebApiMuseoVirtual.Features.Autenticacion.Dtos;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Features.Autenticacion.Interfaces;

public interface IAuthDomainService
{
    string HashPassword(string password);
    bool VerifyPassword(string password, string hash);
    string GenerateJwtToken(VwUsuariosRole usuario, out DateTime expiracion);
    (Persona persona, Usuario usuario) MapFromRegistroRequest(RegistroRequest request);
    (Persona persona, Usuario usuario) MapFromGooglePayload(string correo, string? givenName, string? familyName, string? fullName);
    LoginResponse MapToLoginResponse(VwUsuariosRole vw, string token, DateTime expiracion);
    RegistroResponse MapToRegistroResponse(VwUsuariosRole vw, string token, DateTime expiracion);
    PerfilUsuarioResponse MapToPerfilResponse(VwUsuariosRole vw);
}
