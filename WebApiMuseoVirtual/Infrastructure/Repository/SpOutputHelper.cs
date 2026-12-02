using System.Data;
using Microsoft.Data.SqlClient;

namespace WebApiMuseoVirtual.Infrastructure.Repository;

internal static class SpOutputHelper
{
    public static (SqlParameter TipoMensaje, SqlParameter Mensaje) CreateResultParameters()
    {
        var pTipoMensaje = new SqlParameter("@pnTipoMensaje", SqlDbType.Int)
        {
            Direction = ParameterDirection.Output
        };
        var pMensaje = new SqlParameter("@pcMensaje", SqlDbType.VarChar, 100)
        {
            Direction = ParameterDirection.Output
        };
        return (pTipoMensaje, pMensaje);
    }

    public static string EnsureSuccess(SqlParameter pTipoMensaje, SqlParameter pMensaje, string fallbackError)
    {
        var tipoMensaje = pTipoMensaje.Value is int t ? t : 1;
        var mensaje = pMensaje.Value is string s && !string.IsNullOrWhiteSpace(s)
            ? s
            : fallbackError;

        if (tipoMensaje != 0)
            throw new InvalidOperationException(mensaje);

        return mensaje;
    }

    public static int ReadOutputInt(SqlParameter pId, string fallbackError)
    {
        if (pId.Value is int id)
            return id;

        throw new InvalidOperationException(fallbackError);
    }
}
