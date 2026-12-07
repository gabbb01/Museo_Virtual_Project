using Google.Apis.Auth;
using WebApiMuseoVirtual.Features.Autenticacion.Dtos;
using WebApiMuseoVirtual.Features.Autenticacion.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;

namespace WebApiMuseoVirtual.Features.Autenticacion.AppServices;

public class AuthAppService : IAuthAppService
{
    private readonly IAuthRepository _repository;
    private readonly IAuthDomainService _domainService;
    private readonly IConfiguration _configuration;

    public AuthAppService(IAuthRepository repository, IAuthDomainService domainService, IConfiguration configuration)
    {
        _repository = repository;
        _domainService = domainService;
        _configuration = configuration;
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

    public async Task<LoginResponse?> LoginGoogleAsync(GoogleLoginRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.IdToken))
            return null;

        GoogleJsonWebSignature.Payload payload;
        try
        {
            var clientId = _configuration["GoogleAuth:ClientId"]
                ?? throw new InvalidOperationException("GoogleAuth:ClientId no está configurado.");

            var settings = new GoogleJsonWebSignature.ValidationSettings
            {
                Audience = new[] { clientId }
            };

            payload = await GoogleJsonWebSignature.ValidateAsync(request.IdToken, settings);
        }
        catch (InvalidJwtException)
        {
            return null;
        }

        var correoNormalizado = payload.Email.Trim().ToLower();
        var usuario = await _repository.GetByCorreoAsync(correoNormalizado);

        if (usuario == null)
        {
            var (persona, nuevoUsuario) = _domainService.MapFromGooglePayload(
                correoNormalizado,
                payload.GivenName,
                payload.FamilyName,
                payload.Name);

            usuario = await _repository.RegisterAsync(persona, nuevoUsuario);
        }

        var vw = await _repository.GetUsuarioRoleByPersonaAsync(usuario.IdPersona);
        if (vw == null)
            return null;

        var token = _domainService.GenerateJwtToken(vw, out var expiracion);
        return _domainService.MapToLoginResponse(vw, token, expiracion);
    }
}
