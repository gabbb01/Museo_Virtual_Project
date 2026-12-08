using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using WebApiMuseoVirtual.Infrastructure.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Repository;

public class ObrasRepository : IObrasRepository
{
    private readonly MuseoVirtualContext _context;

    public ObrasRepository(MuseoVirtualContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<Obra>> GetAllAsync(bool? activa)
    {
        var query = _context.Obras
            .Include(o => o.IdCategoriaNavigation)
            .Include(o => o.IdTecnicaNavigation)
            .Include(o => o.IdMovimientoNavigation)
            .Include(o => o.IdEstadoConservacionNavigation)
            .Include(o => o.IdMonedaNavigation)
            .Include(o => o.ObraArtista)
                .ThenInclude(oa => oa.IdArtistaNavigation)
            .Include(o => o.ObraMultimedia)
            .AsQueryable();

        if (activa.HasValue)
            query = query.Where(o => o.Activa == activa.Value);

        return await query.OrderBy(o => o.IdObra).ToListAsync();
    }

    public async Task<Obra?> GetByIdAsync(int id)
    {
        return await _context.Obras
            .Include(o => o.IdCategoriaNavigation)
            .Include(o => o.IdTecnicaNavigation)
            .Include(o => o.IdMovimientoNavigation)
            .Include(o => o.IdEstadoConservacionNavigation)
            .Include(o => o.IdMonedaNavigation)
            .Include(o => o.ObraArtista)
                .ThenInclude(oa => oa.IdArtistaNavigation)
            .Include(o => o.ObraMultimedia)
            .FirstOrDefaultAsync(o => o.IdObra == id);
    }

    public async Task<Obra> CreateAsync(Obra obra)
    {
        _context.Obras.Add(obra);
        await _context.SaveChangesAsync();
        return obra;
    }

    public async Task<Obra> UpdateAsync(Obra obra)
    {
        _context.Obras.Update(obra);
        await _context.SaveChangesAsync();
        return obra;
    }

    public async Task<Obra> SetActivaAsync(int id, bool activa)
    {
        var obra = await _context.Obras.FindAsync(id)
            ?? throw new KeyNotFoundException($"Obra {id} no encontrada.");
        obra.Activa = activa;
        await _context.SaveChangesAsync();
        return obra;
    }

    public async Task<IEnumerable<VwCatalogoObra>> GetCatalogoAsync()
    {
        return await _context.VwCatalogoObras.ToListAsync();
    }

    /// <summary>
    /// Devuelve la URL de la imagen principal de cada obra (si no hay principal, la primera imagen registrada).
    /// </summary>
    public async Task<Dictionary<int, string>> GetImagenesPrincipalesAsync()
    {
        var imagenes = await _context.ObraMultimedia
            .Where(m => m.Tipo == "imagen")
            .OrderByDescending(m => m.EsPrincipal)
            .ThenBy(m => m.IdMultimedia)
            .Select(m => new { m.IdObra, m.Url })
            .ToListAsync();

        return imagenes
            .GroupBy(m => m.IdObra)
            .ToDictionary(g => g.Key, g => g.First().Url);
    }

    /// <summary>
    /// Crea o actualiza la imagen principal de una obra en dbo.obra_multimedia.
    /// </summary>
    public async Task UpsertImagenPrincipalAsync(int idObra, string? url)
    {
        var cleanUrl = url?.Trim();
        if (string.IsNullOrEmpty(cleanUrl)) return;

        var principal = await _context.ObraMultimedia
            .Where(m => m.IdObra == idObra && m.Tipo == "imagen")
            .OrderByDescending(m => m.EsPrincipal)
            .ThenBy(m => m.IdMultimedia)
            .FirstOrDefaultAsync();

        if (principal != null)
        {
            principal.Url = cleanUrl;
            principal.EsPrincipal = true;
        }
        else
        {
            _context.ObraMultimedia.Add(new ObraMultimedium
            {
                IdObra = idObra,
                Tipo = "imagen",
                Url = cleanUrl,
                Descripcion = "Imagen principal de la obra",
                EsPrincipal = true
            });
        }

        await _context.SaveChangesAsync();
    }
    public async Task<ObraMultimedium> UpsertMultimediaAsync(int idObra, string tipo, string url, string? descripcion, bool esPrincipal)
    {
        var tipoNormalizado = tipo.Trim().ToLower();
        var cleanUrl = url.Trim();

        var existente = await _context.ObraMultimedia
            .FirstOrDefaultAsync(m => m.IdObra == idObra && m.Tipo == tipoNormalizado);

        if (existente != null && tipoNormalizado != "imagen")
        {
            existente.Url = cleanUrl;
            existente.Descripcion = descripcion?.Trim();
            existente.EsPrincipal = esPrincipal;
            await _context.SaveChangesAsync();
            return existente;
        }

        var nuevo = new ObraMultimedium
        {
            IdObra = idObra,
            Tipo = tipoNormalizado,
            Url = cleanUrl,
            Descripcion = descripcion?.Trim(),
            EsPrincipal = esPrincipal
        };

        _context.ObraMultimedia.Add(nuevo);
        await _context.SaveChangesAsync();
        return nuevo;
    }

    public async Task<IEnumerable<ObraMultimedium>> GetMultimediaAsync(int idObra)
    {
        return await _context.ObraMultimedia
            .Where(m => m.IdObra == idObra)
            .OrderByDescending(m => m.EsPrincipal)
            .ThenByDescending(m => m.IdMultimedia)
            .ToListAsync();
    }

    public async Task<IEnumerable<Valoracion>> GetValoracionesAsync(int idObra)
    {
        return await _context.Valoracions
            .Include(v => v.IdUsuarioNavigation)
                .ThenInclude(u => u.IdPersonaNavigation)
            .Where(v => v.IdObra == idObra)
            .OrderByDescending(v => v.Fecha)
            .ToListAsync();
    }

    public async Task<Valoracion> AddOrUpdateValoracionAsync(int idUsuario, int idObra, byte puntuacion, string? comentario)
    {
        var (pTipoMensaje, pMensaje) = SpOutputHelper.CreateResultParameters();

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_REGISTRAR_VALORACION @pnIdUsuario, @pnIdObra, @pnPuntuacion, @pcComentario, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdUsuario", SqlDbType.Int) { Value = idUsuario },
            new SqlParameter("@pnIdObra", SqlDbType.Int) { Value = idObra },
            new SqlParameter("@pnPuntuacion", SqlDbType.Int) { Value = (int)puntuacion },
            new SqlParameter("@pcComentario", SqlDbType.VarChar, 1000) { Value = (object?)comentario ?? DBNull.Value },
            pTipoMensaje,
            pMensaje
        );

        SpOutputHelper.EnsureSuccess(pTipoMensaje, pMensaje, "Error al registrar la valoración.");

        return await _context.Valoracions
            .Include(v => v.IdUsuarioNavigation)
                .ThenInclude(u => u.IdPersonaNavigation)
            .FirstAsync(v => v.IdUsuario == idUsuario && v.IdObra == idObra);
    }

    public async Task<IEnumerable<int>> GetFavoritosIdsAsync(int idUsuario)
    {
        return await _context.Favoritos
            .Where(f => f.IdUsuario == idUsuario)
            .Select(f => f.IdObra)
            .ToListAsync();
    }

    public async Task<bool> ToggleFavoritoAsync(int idUsuario, int idObra)
    {
        var existente = await _context.Favoritos
            .FirstOrDefaultAsync(f => f.IdUsuario == idUsuario && f.IdObra == idObra);

        if (existente != null)
        {
            _context.Favoritos.Remove(existente);
            await _context.SaveChangesAsync();
            return false;
        }

        _context.Favoritos.Add(new Favorito
        {
            IdUsuario = idUsuario,
            IdObra = idObra,
            FechaAgregado = DateTime.Now
        });
        await _context.SaveChangesAsync();
        return true;
    }
}
