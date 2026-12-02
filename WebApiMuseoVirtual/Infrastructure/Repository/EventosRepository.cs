using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using WebApiMuseoVirtual.Infrastructure.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Repository;

public class EventosRepository : IEventosRepository
{
    private readonly MuseoVirtualContext _context;

    public EventosRepository(MuseoVirtualContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<Evento>> GetAllAsync()
    {
        return await _context.Eventos
            .Include(e => e.IdTipoEventoNavigation)
            .Include(e => e.IdExposicionNavigation)
            .OrderBy(e => e.FechaHoraInicio)
            .ToListAsync();
    }

    public async Task<Evento?> GetByIdAsync(int id)
    {
        return await _context.Eventos
            .Include(e => e.IdTipoEventoNavigation)
            .Include(e => e.IdExposicionNavigation)
            .FirstOrDefaultAsync(e => e.IdEvento == id);
    }

    public async Task<Evento> CreateAsync(Evento evento)
    {
        _context.Eventos.Add(evento);
        await _context.SaveChangesAsync();
        return evento;
    }

    public async Task<Entradum> CreateEntradaAsync(Entradum entrada)
    {
        var pIdEntrada = new SqlParameter("@pnIdEntrada", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var pTipoMensaje = new SqlParameter("@pnTipoMensaje", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var pMensaje = new SqlParameter("@pcMensaje", SqlDbType.VarChar, 100) { Direction = ParameterDirection.Output };

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_COMPRAR_ENTRADA @pnIdUsuario, @pnIdTipoEntrada, @pnIdExposicion, @pnIdEvento, @pdFechaVisita, @pnIdEntrada OUTPUT, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdUsuario", SqlDbType.Int) { Value = entrada.IdUsuario },
            new SqlParameter("@pnIdTipoEntrada", SqlDbType.Int) { Value = entrada.IdTipoEntrada },
            new SqlParameter("@pnIdExposicion", SqlDbType.Int) { Value = entrada.IdExposicion },
            new SqlParameter("@pnIdEvento", SqlDbType.Int) { Value = (object?)entrada.IdEvento ?? DBNull.Value },
            new SqlParameter("@pdFechaVisita", SqlDbType.Date) { Value = entrada.FechaVisita.ToDateTime(TimeOnly.MinValue) },
            pIdEntrada,
            pTipoMensaje,
            pMensaje
        );

        var tipoMensaje = pTipoMensaje.Value is int t ? t : 1;
        var mensaje = pMensaje.Value?.ToString() ?? "Error al comprar la entrada.";
        if (tipoMensaje != 0 || pIdEntrada.Value == DBNull.Value)
            throw new InvalidOperationException(mensaje);

        var idEntrada = (int)pIdEntrada.Value;
        return await _context.Entrada
            .Include(e => e.IdExposicionNavigation)
            .Include(e => e.IdEventoNavigation)
            .Include(e => e.IdTipoEntradaNavigation)
            .FirstAsync(e => e.IdEntrada == idEntrada);
    }

    public async Task<IEnumerable<Entradum>> GetEntradasByUsuarioAsync(int idUsuario)
    {
        return await _context.Entrada
            .Include(e => e.IdExposicionNavigation)
            .Include(e => e.IdEventoNavigation)
            .Include(e => e.IdTipoEntradaNavigation)
            .Where(e => e.IdUsuario == idUsuario)
            .OrderByDescending(e => e.FechaCompra)
            .ToListAsync();
    }
}
