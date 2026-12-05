using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Interfaces;

public interface IObrasRepository
{
    Task<IEnumerable<Obra>> GetAllAsync(bool? activa);
    Task<Obra?> GetByIdAsync(int id);
    Task<Obra> CreateAsync(Obra obra);
    Task<Obra> UpdateAsync(Obra obra);
    Task<Obra> SetActivaAsync(int id, bool activa);
    Task<IEnumerable<VwCatalogoObra>> GetCatalogoAsync();
    Task<IEnumerable<ObraMultimedium>> GetMultimediaAsync(int idObra);
    Task<Dictionary<int, string>> GetImagenesPrincipalesAsync();
    Task UpsertImagenPrincipalAsync(int idObra, string? url);
    Task<IEnumerable<Valoracion>> GetValoracionesAsync(int idObra);
    Task<Valoracion> AddOrUpdateValoracionAsync(int idUsuario, int idObra, byte puntuacion, string? comentario);
    Task<IEnumerable<int>> GetFavoritosIdsAsync(int idUsuario);
    Task<bool> ToggleFavoritoAsync(int idUsuario, int idObra);
    Task<ObraMultimedium> UpsertMultimediaAsync(int idObra, string tipo, string url, string? descripcion, bool esPrincipal);
}

