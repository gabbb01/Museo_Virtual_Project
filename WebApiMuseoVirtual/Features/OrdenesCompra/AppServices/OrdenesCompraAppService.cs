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

        await _repository.EnsureClienteExistsAsync(request.IdCliente, request.DireccionEnvio);

        int ultimaOrdenId = 0;

        foreach (var item in request.Detalles)
        {
            // Crea cada orden mediante SP_CREAR_ORDEN_COMPRA (obras únicas)
            ultimaOrdenId = await _repository.CreateOrdenViaSpAsync(request.IdCliente, item.IdObra);

            if (request.PagarInmediatamente)
            {
                var ordenCreada = await _repository.GetByIdAsync(ultimaOrdenId)
                    ?? throw new InvalidOperationException("No se pudo recuperar la orden creada.");

                var referencia = string.IsNullOrWhiteSpace(request.Referencia)
                    ? $"REF-{Guid.NewGuid().ToString("N")[..8].ToUpper()}"
                    : request.Referencia;

                await _repository.RegistrarPagoViaSpAsync(ultimaOrdenId, request.IdMetodoPago, ordenCreada.Total, referencia);
            }
        }

        var resultado = await _repository.GetByIdAsync(ultimaOrdenId);
        return _domainService.MapToResponse(resultado!);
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
