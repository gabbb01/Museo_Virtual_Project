using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using WebApiMuseoVirtual.Infrastructure.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Repository;

public class ExposicionesRepository : IExposicionesRepository
{
    private readonly MuseoVirtualContext _context;

    public ExposicionesRepository(MuseoVirtualContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<Exposicion>> GetAllAsync(string? estado = null)
    {
        var query = _context.Exposicions
            .Include(e => e.IdSalaNavigation)
            .Include(e => e.ExposicionObras)
            .Include(e => e.IdCuradors)
                .ThenInclude(c => c.IdPersonaNavigation)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(estado))
            query = query.Where(e => e.Estado.ToLower() == estado.ToLower());

        return await query.OrderBy(e => e.IdExposicion).ToListAsync();
    }

    public async Task<Exposicion?> GetByIdAsync(int id)
    {
        return await _context.Exposicions
            .Include(e => e.IdSalaNavigation)
            .Include(e => e.ExposicionObras)
                .ThenInclude(eo => eo.IdObraNavigation)
            .Include(e => e.IdCuradors)
                .ThenInclude(c => c.IdPersonaNavigation)
            .FirstOrDefaultAsync(e => e.IdExposicion == id);
    }

    public async Task<Exposicion> CreateAsync(Exposicion exposicion)
    {
        _context.Exposicions.Add(exposicion);
        await _context.SaveChangesAsync();
        return exposicion;
    }

    public async Task<Exposicion> UpdateAsync(Exposicion exposicion)
    {
        _context.Exposicions.Update(exposicion);
        await _context.SaveChangesAsync();
        return exposicion;
    }

    public async Task<string> AddObraAsync(int idExposicion, int idObra, string? posicion)
    {
        var pTipoMensaje = new SqlParameter("@pnTipoMensaje", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var pMensaje = new SqlParameter("@pcMensaje", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_AGREGAR_OBRA_EXPOSICION @pnIdExposicion, @pnIdObra, @pcPosicionEnSala, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdExposicion", SqlDbType.Int) { Value = idExposicion },
            new SqlParameter("@pnIdObra", SqlDbType.Int) { Value = idObra },
            new SqlParameter("@pcPosicionEnSala", SqlDbType.VarChar, 50) { Value = (object?)posicion ?? DBNull.Value },
            pTipoMensaje,
            pMensaje
        );

        var tipoMensaje = pTipoMensaje.Value is int t ? t : 1;
        var mensaje = pMensaje.Value?.ToString() ?? "Error al agregar la obra a la exposición.";
        if (tipoMensaje != 0)
            throw new InvalidOperationException(mensaje);

        return mensaje;
    }

    public async Task RemoveObraAsync(int idExposicion, int idObra)
    {
        var link = await _context.ExposicionObras
            .FirstOrDefaultAsync(eo => eo.IdExposicion == idExposicion && eo.IdObra == idObra);

        if (link != null)
        {
            _context.ExposicionObras.Remove(link);
            await _context.SaveChangesAsync();
        }
    }

    public async Task<IEnumerable<ExposicionObra>> GetObrasAsync(int idExposicion)
    {
        return await _context.ExposicionObras
            .Include(eo => eo.IdObraNavigation)
            .Where(eo => eo.IdExposicion == idExposicion)
            .OrderBy(eo => eo.OrdenVisualizacion)
            .ToListAsync();
    }

    public async Task<IEnumerable<RecorridoVirtual>> GetRecorridosAsync(int idExposicion)
    {
        return await _context.RecorridoVirtuals
            .Include(r => r.RecorridoParada)
                .ThenInclude(p => p.IdObraNavigation)
            .Where(r => r.IdExposicion == idExposicion)
            .ToListAsync();
    }
}
