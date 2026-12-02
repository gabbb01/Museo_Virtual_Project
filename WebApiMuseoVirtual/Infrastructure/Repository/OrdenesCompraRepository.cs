using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using WebApiMuseoVirtual.Infrastructure.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Repository;

public class OrdenesCompraRepository : IOrdenesCompraRepository
{
    private readonly MuseoVirtualContext _context;

    public OrdenesCompraRepository(MuseoVirtualContext context)
    {
        _context = context;
    }

    public Task<IDbContextTransaction> BeginTransactionAsync()
    {
        return _context.Database.BeginTransactionAsync();
    }

    public async Task<IEnumerable<VwResumenOrdenesCompra>> GetHistorialClienteAsync(int idCliente)
    {
        var idsOrdenes = await _context.OrdenCompras
            .Where(o => o.IdCliente == idCliente)
            .Select(o => o.IdOrden)
            .ToListAsync();

        return await _context.VwResumenOrdenesCompras
            .Where(r => idsOrdenes.Contains(r.IdOrden))
            .OrderByDescending(r => r.FechaOrden)
            .ToListAsync();
    }

    public async Task<OrdenCompra?> GetByIdAsync(int id)
    {
        return await _context.OrdenCompras
            .AsNoTracking()
            .Include(o => o.IdClienteNavigation)
                .ThenInclude(c => c.IdPersonaNavigation)
            .Include(o => o.DetalleOrdens)
                .ThenInclude(d => d.IdObraNavigation)
            .Include(o => o.Pagos)
            .Include(o => o.IdEstadoOrdenNavigation)
            .Include(o => o.IdMonedaNavigation)
            .FirstOrDefaultAsync(o => o.IdOrden == id);
    }

    public async Task<int> CreateOrdenViaSpAsync(int idCliente, int idObra)
    {
        var pIdOrden = new SqlParameter("@pnIdOrden", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var (pTipoMensaje, pMensaje) = SpOutputHelper.CreateResultParameters();

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_CREAR_ORDEN_COMPRA @pnIdCliente, @pnIdObra, @pnIdOrden OUTPUT, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdCliente", SqlDbType.Int) { Value = idCliente },
            new SqlParameter("@pnIdObra", SqlDbType.Int) { Value = idObra },
            pIdOrden,
            pTipoMensaje,
            pMensaje
        );

        SpOutputHelper.EnsureSuccess(pTipoMensaje, pMensaje, "Error al crear la orden de compra.");
        return SpOutputHelper.ReadOutputInt(pIdOrden, "No se generó el identificador de la orden.");
    }

    public async Task<string> RegistrarPagoViaSpAsync(int idOrden, int idMetodoPago, decimal monto, string? referencia)
    {
        if (decimal.Round(monto, 2) != monto)
            throw new InvalidOperationException("El monto no puede tener más de 2 decimales.");

        var (pTipoMensaje, pMensaje) = SpOutputHelper.CreateResultParameters();

        await _context.Database.ExecuteSqlRawAsync(
            "EXEC dbo.SP_REGISTRAR_PAGO @pnIdOrden, @pnIdMetodoPago, @pnMonto, @pcReferencia, @pnTipoMensaje OUTPUT, @pcMensaje OUTPUT",
            new SqlParameter("@pnIdOrden", SqlDbType.Int) { Value = idOrden },
            new SqlParameter("@pnIdMetodoPago", SqlDbType.Int) { Value = idMetodoPago },
            new SqlParameter("@pnMonto", SqlDbType.Decimal) { Precision = 12, Scale = 2, Value = monto },
            new SqlParameter("@pcReferencia", SqlDbType.VarChar, 60) { Value = (object?)referencia ?? DBNull.Value },
            pTipoMensaje,
            pMensaje
        );

        return SpOutputHelper.EnsureSuccess(pTipoMensaje, pMensaje, "Error al registrar el pago.");
    }

    public async Task<decimal> GetSaldoPendienteAsync(int idOrden)
    {
        var orden = await _context.OrdenCompras.AsNoTracking().FirstOrDefaultAsync(o => o.IdOrden == idOrden);
        if (orden == null) return 0;

        var pagado = await _context.Pagos
            .Where(p => p.IdOrden == idOrden && p.Estado == "aprobado")
            .SumAsync(p => (decimal?)p.Monto) ?? 0m;

        return Math.Max(0m, orden.Total - pagado);
    }

    public async Task<Dictionary<int, decimal>> GetPagosAprobadosPorOrdenAsync(IEnumerable<int> idsOrdenes)
    {
        var ids = idsOrdenes.ToList();
        if (ids.Count == 0) return new Dictionary<int, decimal>();

        return await _context.Pagos
            .Where(p => ids.Contains(p.IdOrden) && p.Estado == "aprobado")
            .GroupBy(p => p.IdOrden)
            .Select(g => new { IdOrden = g.Key, Pagado = g.Sum(x => x.Monto) })
            .ToDictionaryAsync(x => x.IdOrden, x => x.Pagado);
    }

    public async Task EnsureClienteExistsAsync(int idPersona, string? direccionEnvio)
    {
        var cliente = await _context.Clientes.FirstOrDefaultAsync(c => c.IdPersona == idPersona);
        if (cliente == null)
        {
            var personaExists = await _context.Personas.AnyAsync(p => p.IdPersona == idPersona);
            if (!personaExists)
                throw new InvalidOperationException($"No existe la persona/cliente con ID {idPersona}.");

            cliente = new Cliente
            {
                IdPersona = idPersona,
                DireccionEnvio = direccionEnvio,
                FechaAlta = DateTime.Now
            };
            _context.Clientes.Add(cliente);
            await _context.SaveChangesAsync();
        }
        else if (!string.IsNullOrWhiteSpace(direccionEnvio))
        {
            cliente.DireccionEnvio = direccionEnvio;
            await _context.SaveChangesAsync();
        }
    }
}
