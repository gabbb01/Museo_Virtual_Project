using WebApiMuseoVirtual.Features.Exposiciones.Dtos;

namespace WebApiMuseoVirtual.Features.Exposiciones.Interfaces;

public interface IExposicionesAppService
{
    Task<IEnumerable<ExposicionResponse>> GetAllAsync(string? estado = null);
    Task<ExposicionResponse?> GetByIdAsync(int id);
    Task<ExposicionResponse> CreateAsync(CrearExposicionRequest request);
    Task<ExposicionResponse> UpdateAsync(int id, EditarExposicionRequest request);
    Task<string> AddObraAsync(int idExposicion, AgregarObraExposicionRequest request);
    Task RemoveObraAsync(int idExposicion, int idObra);
    Task<IEnumerable<ObraEnExposicionResponse>> GetObrasAsync(int idExposicion);
    Task<IEnumerable<RecorridoVirtualResponse>> GetRecorridosAsync(int idExposicion);
}
