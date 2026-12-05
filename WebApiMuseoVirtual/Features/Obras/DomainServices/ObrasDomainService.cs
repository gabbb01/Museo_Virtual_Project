using WebApiMuseoVirtual.Features.Obras.Dtos;
using WebApiMuseoVirtual.Features.Obras.Interfaces;
using WebApiMuseoVirtual.Models;

namespace WebApiMuseoVirtual.Features.Obras.DomainServices;

public class ObrasDomainService : IObrasDomainService
{
    public ObraResponse MapToResponse(Obra obra)
    {
        var autor = obra.ObraArtista?.FirstOrDefault()?.IdArtistaNavigation?.NombreArtistico;
        var imagenUrl = obra.ObraMultimedia?
            .Where(m => m.Tipo == "imagen")
            .OrderByDescending(m => m.EsPrincipal)
            .ThenBy(m => m.IdMultimedia)
            .FirstOrDefault()?.Url;

        return new ObraResponse
        {
            IdObra = obra.IdObra,
            IdCategoria = obra.IdCategoria,
            IdTecnica = obra.IdTecnica,
            IdMovimiento = obra.IdMovimiento,
            IdEstadoConservacion = obra.IdEstadoConservacion,
            IdMoneda = obra.IdMoneda,
            Titulo = obra.Titulo,
            AnioCreacion = obra.AnioCreacion,
            Descripcion = obra.Descripcion,
            Artista = autor,
            Categoria = obra.IdCategoriaNavigation?.Nombre ?? string.Empty,
            Tecnica = obra.IdTecnicaNavigation?.Nombre ?? string.Empty,
            Movimiento = obra.IdMovimientoNavigation?.Nombre,
            EstadoConservacion = obra.IdEstadoConservacionNavigation?.Nombre ?? string.Empty,
            AltoCm = obra.AltoCm,
            AnchoCm = obra.AnchoCm,
            ProfundidadCm = obra.ProfundidadCm,
            EnVenta = obra.EnVenta,
            Precio = obra.Precio,
            Moneda = obra.IdMonedaNavigation?.Codigo,
            FechaIngreso = obra.FechaIngreso,
            Activa = obra.Activa,
            ImagenUrl = imagenUrl
        };
    }

    public Obra MapFromCreateRequest(CrearObraRequest request)
    {
        return new Obra
        {
            IdCategoria = request.IdCategoria,
            IdTecnica = request.IdTecnica,
            IdMovimiento = request.IdMovimiento,
            IdEstadoConservacion = request.IdEstadoConservacion,
            IdMoneda = request.IdMoneda,
            Titulo = request.Titulo,
            AnioCreacion = request.AnioCreacion,
            Descripcion = request.Descripcion,
            AltoCm = request.AltoCm,
            AnchoCm = request.AnchoCm,
            ProfundidadCm = request.ProfundidadCm,
            EnVenta = request.EnVenta,
            Precio = request.Precio,
            FechaIngreso = request.FechaIngreso,
            Activa = true
        };
    }

    public void ApplyUpdateRequest(Obra obra, EditarObraRequest request)
    {
        obra.IdCategoria = request.IdCategoria;
        obra.IdTecnica = request.IdTecnica;
        obra.IdMovimiento = request.IdMovimiento;
        obra.IdEstadoConservacion = request.IdEstadoConservacion;
        obra.IdMoneda = request.IdMoneda;
        obra.Titulo = request.Titulo;
        obra.AnioCreacion = request.AnioCreacion;
        obra.Descripcion = request.Descripcion;
        obra.AltoCm = request.AltoCm;
        obra.AnchoCm = request.AnchoCm;
        obra.ProfundidadCm = request.ProfundidadCm;
        obra.EnVenta = request.EnVenta;
        obra.Precio = request.Precio;
    }

    public CatalogoObraResponse MapCatalogoToResponse(VwCatalogoObra catalogo)
    {
        return new CatalogoObraResponse
        {
            IdObra = catalogo.IdObra,
            Titulo = catalogo.Titulo,
            AnioCreacion = catalogo.AnioCreacion,
            Artista = catalogo.Artista,
            Categoria = catalogo.Categoria,
            Tecnica = catalogo.Tecnica,
            Movimiento = catalogo.Movimiento,
            EstadoConservacion = catalogo.EstadoConservacion,
            EnVenta = catalogo.EnVenta,
            Precio = catalogo.Precio,
            Moneda = catalogo.Moneda
        };
    }

    public ObraMultimediaResponse MapMultimediaToResponse(ObraMultimedium media)
    {
        return new ObraMultimediaResponse
        {
            IdMultimedia = media.IdMultimedia,
            IdObra = media.IdObra,
            Tipo = media.Tipo,
            Url = media.Url,
            Descripcion = media.Descripcion,
            EsPrincipal = media.EsPrincipal
        };
    }

    public ValoracionResponse MapValoracionToResponse(Valoracion valoracion)
    {
        var persona = valoracion.IdUsuarioNavigation?.IdPersonaNavigation;
        var nombre = persona != null
            ? (!string.IsNullOrEmpty(persona.Papellido)
                ? $"{persona.Pnombre} {persona.Papellido[..1]}."
                : persona.Pnombre)
            : "Visitante";

        return new ValoracionResponse
        {
            IdValoracion = valoracion.IdValoracion,
            IdObra = valoracion.IdObra,
            IdUsuario = valoracion.IdUsuario,
            UsuarioNombre = nombre,
            Puntuacion = valoracion.Puntuacion,
            Comentario = valoracion.Comentario,
            Fecha = valoracion.Fecha
        };
    }
}
