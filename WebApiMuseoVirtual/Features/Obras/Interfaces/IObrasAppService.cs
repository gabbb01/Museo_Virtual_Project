using WebApiMuseoVirtual.Features.Obras.Dtos;

namespace WebApiMuseoVirtual.Features.Obras.Interfaces;

public interface IObrasAppService
{
    Task<IEnumerable<ObraResponse>> GetAllAsync(bool? activa);
    Task<ObraResponse?> GetByIdAsync(int id);
    Task<ObraResponse> CreateAsync(CrearObraRequest request);
    Task<ObraResponse> UpdateAsync(int id, EditarObraRequest request);
    Task<ObraResponse> SetActivaAsync(int id, bool activa);
    Task<IEnumerable<CatalogoObraResponse>> GetCatalogoAsync();
    Task<IEnumerable<ObraMultimediaResponse>> GetMultimediaAsync(int idObra);
    Task<IEnumerable<ValoracionResponse>> GetValoracionesAsync(int idObra);
    Task<ValoracionResponse> AddOrUpdateValoracionAsync(int idUsuario, int idObra, CrearValoracionRequest request);
    Task<IEnumerable<int>> GetFavoritosIdsAsync(int idUsuario);
    Task<bool> ToggleFavoritoAsync(int idUsuario, int idObra);
    Task<ObraMultimediaResponse> AddOrUpdateMultimediaAsync(int idObra, GuardarMultimediaRequest request);
}
