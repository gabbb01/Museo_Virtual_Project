using WebApiMuseoVirtual.Features.Obras.Dtos;
using WebApiMuseoVirtual.Features.Obras.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;

namespace WebApiMuseoVirtual.Features.Obras.AppServices;

public class ObrasAppService : IObrasAppService
{
    public async Task<ObraMultimediaResponse> AddOrUpdateMultimediaAsync(int idObra, GuardarMultimediaRequest request)
    {
        var tiposPermitidos = new[] { "imagen", "video", "audio", "modelo_3d" };
        var tipo = request.Tipo?.Trim().ToLower() ?? "";

        if (!tiposPermitidos.Contains(tipo))
            throw new ArgumentException("Tipo multimedia no válido. Use: imagen, video, audio o modelo_3d.");

        if (string.IsNullOrWhiteSpace(request.Url))
            throw new ArgumentException("La URL o ruta del archivo es obligatoria.");

        var entidad = await _repository.UpsertMultimediaAsync(
            idObra,
            tipo,
            request.Url,
            request.Descripcion,
            request.EsPrincipal
        );

        return new ObraMultimediaResponse
        {
            IdMultimedia = entidad.IdMultimedia,
            Tipo = entidad.Tipo,
            Url = entidad.Url,
            Descripcion = entidad.Descripcion,
            EsPrincipal = entidad.EsPrincipal
        };
    }

    private readonly IObrasRepository _repository;
    private readonly IObrasDomainService _domainService;

    public ObrasAppService(IObrasRepository repository, IObrasDomainService domainService)
    {
        _repository = repository;
        _domainService = domainService;
    }

    public async Task<IEnumerable<ObraResponse>> GetAllAsync(bool? activa)
    {
        var obras = await _repository.GetAllAsync(activa);
        return obras.Select(o => _domainService.MapToResponse(o));
    }

    public async Task<ObraResponse?> GetByIdAsync(int id)
    {
        var obra = await _repository.GetByIdAsync(id);
        return obra == null ? null : _domainService.MapToResponse(obra);
    }

    public async Task<ObraResponse> CreateAsync(CrearObraRequest request)
    {
        var obra = _domainService.MapFromCreateRequest(request);
        var creada = await _repository.CreateAsync(obra);
        await _repository.UpsertImagenPrincipalAsync(creada.IdObra, request.ImagenUrl);
        var resultado = await _repository.GetByIdAsync(creada.IdObra);
        return _domainService.MapToResponse(resultado!);
    }

    public async Task<ObraResponse> UpdateAsync(int id, EditarObraRequest request)
    {
        var obra = await _repository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException($"Obra {id} no encontrada.");
        _domainService.ApplyUpdateRequest(obra, request);
        var actualizada = await _repository.UpdateAsync(obra);
        await _repository.UpsertImagenPrincipalAsync(actualizada.IdObra, request.ImagenUrl);
        var resultado = await _repository.GetByIdAsync(actualizada.IdObra);
        return _domainService.MapToResponse(resultado!);
    }

    public async Task<ObraResponse> SetActivaAsync(int id, bool activa)
    {
        var obra = await _repository.SetActivaAsync(id, activa);
        var resultado = await _repository.GetByIdAsync(obra.IdObra);
        return _domainService.MapToResponse(resultado!);
    }

    public async Task<IEnumerable<CatalogoObraResponse>> GetCatalogoAsync()
    {
        var catalogo = await _repository.GetCatalogoAsync();
        var imagenes = await _repository.GetImagenesPrincipalesAsync();

        return catalogo.Select(c =>
        {
            var response = _domainService.MapCatalogoToResponse(c);
            response.ImagenUrl = imagenes.GetValueOrDefault(c.IdObra);
            return response;
        }).ToList();
    }

    public async Task<IEnumerable<ObraMultimediaResponse>> GetMultimediaAsync(int idObra)
    {
        var media = await _repository.GetMultimediaAsync(idObra);
        return media.Select(m => _domainService.MapMultimediaToResponse(m));
    }

    public async Task<IEnumerable<ValoracionResponse>> GetValoracionesAsync(int idObra)
    {
        var valoraciones = await _repository.GetValoracionesAsync(idObra);
        return valoraciones.Select(v => _domainService.MapValoracionToResponse(v));
    }

    public async Task<ValoracionResponse> AddOrUpdateValoracionAsync(int idUsuario, int idObra, CrearValoracionRequest request)
    {
        if (request.Puntuacion < 1 || request.Puntuacion > 5)
            throw new InvalidOperationException("La puntuación debe estar entre 1 y 5.");

        var valoracion = await _repository.AddOrUpdateValoracionAsync(idUsuario, idObra, request.Puntuacion, request.Comentario);
        return _domainService.MapValoracionToResponse(valoracion);
    }

    public async Task<IEnumerable<int>> GetFavoritosIdsAsync(int idUsuario)
    {
        return await _repository.GetFavoritosIdsAsync(idUsuario);
    }

    public async Task<bool> ToggleFavoritoAsync(int idUsuario, int idObra)
    {
        return await _repository.ToggleFavoritoAsync(idUsuario, idObra);
    }
}
