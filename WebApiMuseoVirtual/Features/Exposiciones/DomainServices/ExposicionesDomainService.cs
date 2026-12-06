using WebApiMuseoVirtual.Features.Exposiciones.Dtos;
using WebApiMuseoVirtual.Features.Exposiciones.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Features.Exposiciones.DomainServices;

public class ExposicionesDomainService : IExposicionesDomainService
{
    public ExposicionResponse MapToResponse(Exposicion exposicion)
    {
        var primerCurador = exposicion.IdCuradors?.FirstOrDefault()?.IdPersonaNavigation;
        var nombreCurador = primerCurador != null
            ? $"{primerCurador.Pnombre} {primerCurador.Papellido}".Trim()
            : null;

        return new ExposicionResponse
        {
            IdExposicion = exposicion.IdExposicion,
            IdSala = exposicion.IdSala,
            Titulo = exposicion.Titulo,
            Descripcion = exposicion.Descripcion,
            SalaVirtual = exposicion.IdSalaNavigation?.Nombre ?? string.Empty,
            UrlEntorno3d = exposicion.IdSalaNavigation?.UrlEntorno3d,
            CapacidadVisitantes = exposicion.IdSalaNavigation?.CapacidadVisitantes ?? 0,
            FechaInicio = exposicion.FechaInicio,
            FechaFin = exposicion.FechaFin,
            EsPermanente = exposicion.EsPermanente,
            Estado = exposicion.Estado,
            Curador = nombreCurador,
            TotalObrasExhibidas = exposicion.ExposicionObras?.Count ?? 0,
            ImagenUrl = exposicion.ImagenUrl
        };
    }

    public Exposicion MapFromCreateRequest(CrearExposicionRequest request)
    {
        var estadoValido = request.Estado?.ToLower() is "planificada" or "activa" or "finalizada"
            ? request.Estado.ToLower()
            : "planificada";

        return new Exposicion
        {
            IdSala = request.IdSala,
            Titulo = request.Titulo,
            Descripcion = request.Descripcion,
            FechaInicio = request.FechaInicio,
            FechaFin = request.FechaFin,
            EsPermanente = request.EsPermanente,
            Estado = estadoValido
        };
    }

    public void ApplyUpdateRequest(Exposicion exposicion, EditarExposicionRequest request)
    {
        exposicion.IdSala = request.IdSala;
        exposicion.Titulo = request.Titulo;
        exposicion.Descripcion = request.Descripcion;
        exposicion.FechaInicio = request.FechaInicio;
        exposicion.FechaFin = request.FechaFin;
        exposicion.EsPermanente = request.EsPermanente;
        exposicion.Estado = request.Estado.ToLower();
    }

    public ObraEnExposicionResponse MapObraToResponse(ExposicionObra eo)
    {
        return new ObraEnExposicionResponse
        {
            IdObra = eo.IdObra,
            Titulo = eo.IdObraNavigation?.Titulo ?? string.Empty,
            OrdenVisualizacion = eo.OrdenVisualizacion,
            PosicionEnSala = eo.PosicionEnSala
        };
    }

    public RecorridoVirtualResponse MapRecorridoToResponse(RecorridoVirtual recorrido)
    {
        return new RecorridoVirtualResponse
        {
            IdRecorrido = recorrido.IdRecorrido,
            IdExposicion = recorrido.IdExposicion,
            Nombre = recorrido.Nombre,
            Descripcion = recorrido.Descripcion,
            DuracionEstimadaMin = recorrido.DuracionEstimadaMin,
            Paradas = recorrido.RecorridoParada
                .OrderBy(p => p.Orden)
                .Select(p => new RecorridoParadaResponse
                {
                    IdParada = p.IdParada,
                    IdObra = p.IdObra,
                    ObraTitulo = p.IdObraNavigation?.Titulo ?? string.Empty,
                    Orden = p.Orden,
                    Narracion = p.Narracion
                })
                .ToList()
        };
    }
}
