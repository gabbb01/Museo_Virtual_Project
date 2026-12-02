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

    public async Task<IEnumerable<ObraMultimedium>> GetMultimediaAsync(int idObra)
    {
        return await _context.ObraMultimedia
            .Where(m => m.IdObra == idObra)
            .OrderByDescending(m => m.EsPrincipal)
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
        var pTipoMensaje = new SqlParameter("@pnTipoMensaje", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var pMensaje = new SqlParameter("@pcMensaje", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_REGISTRAR_VALORACION @pnIdUsuario, @pnIdObra, @pnPuntuacion, @pcComentario, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdUsuario", SqlDbType.Int) { Value = idUsuario },
            new SqlParameter("@pnIdObra", SqlDbType.Int) { Value = idObra },
            new SqlParameter("@pnPuntuacion", SqlDbType.Int) { Value = (int)puntuacion },
            new SqlParameter("@pcComentario", SqlDbType.VarChar, 1000) { Value = (object?)comentario ?? DBNull.Value },
            pTipoMensaje,
            pMensaje
        );

        var tipoMensaje = pTipoMensaje.Value is int t ? t : 1;
        var mensaje = pMensaje.Value?.ToString() ?? "Error al registrar la valoración.";
        if (tipoMensaje != 0)
            throw new InvalidOperationException(mensaje);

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
