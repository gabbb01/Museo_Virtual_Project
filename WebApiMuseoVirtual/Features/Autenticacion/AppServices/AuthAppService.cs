using WebApiMuseoVirtual.Features.Autenticacion.Dtos;
using WebApiMuseoVirtual.Features.Autenticacion.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;

namespace WebApiMuseoVirtual.Features.Autenticacion.AppServices;

public class AuthAppService : IAuthAppService
{
    private readonly IAuthRepository _repository;
    private readonly IAuthDomainService _domainService;

    public AuthAppService(IAuthRepository repository, IAuthDomainService domainService)
    {
        _repository = repository;
        _domainService = domainService;
    }

    public async Task<LoginResponse?> LoginAsync(LoginRequest request)
    {
        var usuario = await _repository.GetByCorreoAsync(request.Correo.Trim().ToLower());
        if (usuario == null)
            return null;

        if (!_domainService.VerifyPassword(request.Contrasena, usuario.ContrasenaHash))
            return null;

        var vw = await _repository.GetUsuarioRoleByPersonaAsync(usuario.IdPersona);
        if (vw == null)
            return null;

        var token = _domainService.GenerateJwtToken(vw, out var expiracion);
        return _domainService.MapToLoginResponse(vw, token, expiracion);
    }

    public async Task<RegistroResponse> RegistroAsync(RegistroRequest request)
    {
        var existente = await _repository.GetByCorreoAsync(request.Correo.Trim().ToLower());
        if (existente != null)
            throw new InvalidOperationException("Ya existe una cuenta registrada con ese correo electrónico.");

        var (persona, usuario) = _domainService.MapFromRegistroRequest(request);
        var creado = await _repository.RegisterAsync(persona, usuario);
        var vw = await _repository.GetUsuarioRoleByPersonaAsync(creado.IdPersona);

        var token = _domainService.GenerateJwtToken(vw!, out var expiracion);
        return _domainService.MapToRegistroResponse(vw!, token, expiracion);
    }

    public async Task<PerfilUsuarioResponse?> GetPerfilAsync(int idPersona)
    {
        var vw = await _repository.GetUsuarioRoleByPersonaAsync(idPersona);
        return vw == null ? null : _domainService.MapToPerfilResponse(vw);
    }
}
