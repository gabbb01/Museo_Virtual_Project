using WebApiMuseoVirtual.Features.Exposiciones.Dtos;
using WebApiMuseoVirtual.Features.Exposiciones.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;

namespace WebApiMuseoVirtual.Features.Exposiciones.AppServices;

public class ExposicionesAppService : IExposicionesAppService
{
    private readonly IExposicionesRepository _repository;
    private readonly IExposicionesDomainService _domainService;

    public ExposicionesAppService(IExposicionesRepository repository, IExposicionesDomainService domainService)
    {
        _repository = repository;
        _domainService = domainService;
    }

    public async Task<IEnumerable<ExposicionResponse>> GetAllAsync(string? estado = null)
    {
        var exposiciones = await _repository.GetAllAsync(estado);
        return exposiciones.Select(e => _domainService.MapToResponse(e));
    }

    public async Task<ExposicionResponse?> GetByIdAsync(int id)
    {
        var expo = await _repository.GetByIdAsync(id);
        return expo == null ? null : _domainService.MapToResponse(expo);
    }

    public async Task<ExposicionResponse> CreateAsync(CrearExposicionRequest request)
    {
        var exposicion = _domainService.MapFromCreateRequest(request);
        var creada = await _repository.CreateAsync(exposicion);
        var cargada = await _repository.GetByIdAsync(creada.IdExposicion);
        return _domainService.MapToResponse(cargada!);
    }

    public async Task<ExposicionResponse> UpdateAsync(int id, EditarExposicionRequest request)
    {
        var exposicion = await _repository.GetByIdAsync(id)
            ?? throw new KeyNotFoundException($"Exposición {id} no encontrada.");
        _domainService.ApplyUpdateRequest(exposicion, request);
        await _repository.UpdateAsync(exposicion);
        var actualizada = await _repository.GetByIdAsync(id);
        return _domainService.MapToResponse(actualizada!);
    }

    public async Task<string> AddObraAsync(int idExposicion, AgregarObraExposicionRequest request)
    {
        return await _repository.AddObraAsync(idExposicion, request.IdObra, request.PosicionEnSala);
    }

    public async Task RemoveObraAsync(int idExposicion, int idObra)
    {
        await _repository.RemoveObraAsync(idExposicion, idObra);
    }

    public async Task<IEnumerable<ObraEnExposicionResponse>> GetObrasAsync(int idExposicion)
    {
        var obras = await _repository.GetObrasAsync(idExposicion);
        return obras.Select(eo => _domainService.MapObraToResponse(eo));
    }

    public async Task<IEnumerable<RecorridoVirtualResponse>> GetRecorridosAsync(int idExposicion)
    {
        var recorridos = await _repository.GetRecorridosAsync(idExposicion);
        return recorridos.Select(r => _domainService.MapRecorridoToResponse(r));
    }
}
