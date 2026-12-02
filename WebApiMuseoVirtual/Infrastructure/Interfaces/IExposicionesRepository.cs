using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Interfaces;

public interface IExposicionesRepository
{
    Task<IEnumerable<Exposicion>> GetAllAsync(string? estado = null);
    Task<Exposicion?> GetByIdAsync(int id);
    Task<Exposicion> CreateAsync(Exposicion exposicion);
    Task<Exposicion> UpdateAsync(Exposicion exposicion);
    Task<string> AddObraAsync(int idExposicion, int idObra, string? posicion);
    Task RemoveObraAsync(int idExposicion, int idObra);
    Task<IEnumerable<ExposicionObra>> GetObrasAsync(int idExposicion);
    Task<IEnumerable<RecorridoVirtual>> GetRecorridosAsync(int idExposicion);
}
