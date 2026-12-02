using WebApiMuseoVirtual.Features.OrdenesCompra.Dtos;
using WebApiMuseoVirtual.Features.OrdenesCompra.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;

namespace WebApiMuseoVirtual.Features.OrdenesCompra.AppServices;

public class OrdenesCompraAppService : IOrdenesCompraAppService
{
    private readonly IOrdenesCompraRepository _repository;
    private readonly IOrdenesCompraDomainService _domainService;

    public OrdenesCompraAppService(IOrdenesCompraRepository repository, IOrdenesCompraDomainService domainService)
    {
        _repository = repository;
        _domainService = domainService;
    }

    public async Task<IEnumerable<HistorialOrdenResponse>> GetHistorialClienteAsync(int idCliente)
    {
        var historial = (await _repository.GetHistorialClienteAsync(idCliente)).ToList();
        var pagosPorOrden = await _repository.GetPagosAprobadosPorOrdenAsync(historial.Select(h => h.IdOrden));

        return historial.Select(h =>
        {
            var resp = _domainService.MapHistorialToResponse(h);
            var pagado = pagosPorOrden.GetValueOrDefault(h.IdOrden, 0m);
            resp.SaldoPendiente = Math.Max(0m, h.Total - pagado);
            return resp;
        });
    }

    public async Task<OrdenCompraResponse?> GetByIdAsync(int id)
    {
        var orden = await _repository.GetByIdAsync(id);
        return orden == null ? null : _domainService.MapToResponse(orden);
    }

    public async Task<OrdenCompraResponse> CreateAsync(CrearOrdenRequest request)
    {
        if (request.Detalles == null || request.Detalles.Count == 0)
            throw new InvalidOperationException("La orden debe incluir al menos una obra.");

        var idsObras = request.Detalles.Select(d => d.IdObra).ToList();
        if (idsObras.Distinct().Count() != idsObras.Count)
            throw new InvalidOperationException("No se puede incluir la misma obra más de una vez en la compra.");

        await using var transaction = await _repository.BeginTransactionAsync();
        var ordenesCreadas = new List<OrdenCompraResponse>();

        try
        {
            await _repository.EnsureClienteExistsAsync(request.IdCliente, request.DireccionEnvio);

            foreach (var item in request.Detalles)
            {
                // Crea cada orden mediante SP_CREAR_ORDEN_COMPRA (obras únicas)
                var idOrden = await _repository.CreateOrdenViaSpAsync(request.IdCliente, item.IdObra);

                var ordenCreada = await _repository.GetByIdAsync(idOrden)
                    ?? throw new InvalidOperationException("No se pudo recuperar la orden creada.");

                if (request.PagarInmediatamente && ordenCreada.Total > 0)
                {
                    var referencia = string.IsNullOrWhiteSpace(request.Referencia)
                        ? $"REF-{Guid.NewGuid().ToString("N")[..8].ToUpper()}"
                        : request.Referencia;

                    await _repository.RegistrarPagoViaSpAsync(idOrden, request.IdMetodoPago, ordenCreada.Total, referencia);
                    ordenCreada = await _repository.GetByIdAsync(idOrden)
                        ?? throw new InvalidOperationException("No se pudo recuperar la orden pagada.");
                }

                ordenesCreadas.Add(_domainService.MapToResponse(ordenCreada));
            }

            await transaction.CommitAsync();
        }
        catch
        {
            try
            {
                await transaction.RollbackAsync();
            }
            catch
            {
                // Si el SP ya ejecutó ROLLBACK TRANSACTION en su bloque CATCH, la transacción ya fue revertida.
            }
            throw;
        }

        var last = ordenesCreadas[^1];
        return new OrdenCompraResponse
        {
            IdOrden = last.IdOrden,
            FechaOrden = last.FechaOrden,
            Cliente = last.Cliente,
            EstadoOrden = last.EstadoOrden,
            Moneda = last.Moneda,
            Subtotal = last.Subtotal,
            Impuesto = last.Impuesto,
            Total = last.Total,
            OrdenesCreadas = ordenesCreadas.Count > 1 ? ordenesCreadas : null
        };
    }

    public async Task<PagoRegistradoResponse> RegistrarPagoAsync(int idOrden, RegistrarPagoRequest request)
    {
        var referencia = string.IsNullOrWhiteSpace(request.Referencia)
            ? $"REF-{Guid.NewGuid().ToString("N")[..8].ToUpper()}"
            : request.Referencia;

        var mensaje = await _repository.RegistrarPagoViaSpAsync(idOrden, request.IdMetodoPago, request.Monto, referencia);
        var orden = await _repository.GetByIdAsync(idOrden)
            ?? throw new KeyNotFoundException($"Orden {idOrden} no encontrada.");
        var saldo = await _repository.GetSaldoPendienteAsync(idOrden);

        return new PagoRegistradoResponse
        {
            IdOrden = orden.IdOrden,
            EstadoOrden = orden.IdEstadoOrdenNavigation?.Nombre ?? string.Empty,
            Mensaje = mensaje,
            Total = orden.Total,
            SaldoPendiente = saldo
        };
    }
}
