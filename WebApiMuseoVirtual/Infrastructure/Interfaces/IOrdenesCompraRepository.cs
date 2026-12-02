using Microsoft.EntityFrameworkCore.Storage;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Infrastructure.Interfaces;

public interface IOrdenesCompraRepository
{
    Task<IDbContextTransaction> BeginTransactionAsync();
    Task<IEnumerable<VwResumenOrdenesCompra>> GetHistorialClienteAsync(int idCliente);
    Task<OrdenCompra?> GetByIdAsync(int id);
    Task<int> CreateOrdenViaSpAsync(int idCliente, int idObra);
    Task<string> RegistrarPagoViaSpAsync(int idOrden, int idMetodoPago, decimal monto, string? referencia);
    Task<decimal> GetSaldoPendienteAsync(int idOrden);
    Task<Dictionary<int, decimal>> GetPagosAprobadosPorOrdenAsync(IEnumerable<int> idsOrdenes);
    Task EnsureClienteExistsAsync(int idPersona, string? direccionEnvio);
}
