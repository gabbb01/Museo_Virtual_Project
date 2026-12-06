using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Microsoft.IdentityModel.Tokens;
using WebApiMuseoVirtual.Features.Autenticacion.AppServices;
using WebApiMuseoVirtual.Features.Autenticacion.DomainServices;
using WebApiMuseoVirtual.Features.Autenticacion.Interfaces;
using WebApiMuseoVirtual.Features.Catalogos.AppServices;
using WebApiMuseoVirtual.Features.Catalogos.Interfaces;
using WebApiMuseoVirtual.Features.Clientes.AppServices;
using WebApiMuseoVirtual.Features.Clientes.DomainServices;
using WebApiMuseoVirtual.Features.Clientes.Interfaces;
using WebApiMuseoVirtual.Features.Eventos.AppServices;
using WebApiMuseoVirtual.Features.Eventos.DomainServices;
using WebApiMuseoVirtual.Features.Eventos.Interfaces;
using WebApiMuseoVirtual.Features.Exposiciones.AppServices;
using WebApiMuseoVirtual.Features.Exposiciones.DomainServices;
using WebApiMuseoVirtual.Features.Exposiciones.Interfaces;
using WebApiMuseoVirtual.Features.Obras.AppServices;
using WebApiMuseoVirtual.Features.Obras.DomainServices;
using WebApiMuseoVirtual.Features.Obras.Interfaces;
using WebApiMuseoVirtual.Features.OrdenesCompra.AppServices;
using WebApiMuseoVirtual.Features.OrdenesCompra.DomainServices;
using WebApiMuseoVirtual.Features.OrdenesCompra.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Interfaces;
using WebApiMuseoVirtual.Infrastructure.Repository;
using WebApiMuseoVirtual.Models;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAngular", policy =>
    {
        policy.WithOrigins("http://localhost:4200") // Permite tu frontend
              .AllowAnyHeader()
              .AllowAnyMethod();
    });
});

// ─── DbContext ──────────────────────────────────────────────────────────────
builder.Services.AddDbContext<MuseoVirtualContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("conexion")));

// ─── JWT Authentication ─────────────────────────────────────────────────────
var jwtSection = builder.Configuration.GetSection("Jwt");
var jwtKey = jwtSection["Key"]
    ?? throw new InvalidOperationException("La clave JWT ('Jwt:Key') no está configurada.");

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer = jwtSection["Issuer"],
        ValidAudience = jwtSection["Audience"],
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
        RoleClaimType = ClaimTypes.Role,
        NameClaimType = ClaimTypes.NameIdentifier,
        ClockSkew = TimeSpan.Zero
    };
});

builder.Services.AddAuthorization();

// ─── Repositories ───────────────────────────────────────────────────────────
builder.Services.AddScoped<IClientesRepository, ClientesRepository>();
builder.Services.AddScoped<IObrasRepository, ObrasRepository>();
builder.Services.AddScoped<IExposicionesRepository, ExposicionesRepository>();
builder.Services.AddScoped<IEventosRepository, EventosRepository>();
builder.Services.AddScoped<IOrdenesCompraRepository, OrdenesCompraRepository>();
builder.Services.AddScoped<IAuthRepository, AuthRepository>();
builder.Services.AddScoped<ICatalogosRepository, CatalogosRepository>();

// ─── Domain Services ────────────────────────────────────────────────────────
builder.Services.AddScoped<IClientesDomainService, ClientesDomainService>();
builder.Services.AddScoped<IObrasDomainService, ObrasDomainService>();
builder.Services.AddScoped<IExposicionesDomainService, ExposicionesDomainService>();
builder.Services.AddScoped<IEventosDomainService, EventosDomainService>();
builder.Services.AddScoped<IOrdenesCompraDomainService, OrdenesCompraDomainService>();
builder.Services.AddScoped<IAuthDomainService, AuthDomainService>();

// ─── App Services ───────────────────────────────────────────────────────────
builder.Services.AddScoped<IClientesAppService, ClientesAppService>();
builder.Services.AddScoped<IObrasAppService, ObrasAppService>();
builder.Services.AddScoped<IExposicionesAppService, ExposicionesAppService>();
builder.Services.AddScoped<IEventosAppService, EventosAppService>();
builder.Services.AddScoped<IOrdenesCompraAppService, OrdenesCompraAppService>();
builder.Services.AddScoped<IAuthAppService, AuthAppService>();
builder.Services.AddScoped<ICatalogosAppService, CatalogosAppService>();

// ─── Controllers + OpenAPI ──────────────────────────────────────────────────
builder.Services.AddControllers()
    .AddJsonOptions(opt =>
    {
        opt.JsonSerializerOptions.ReferenceHandler = System.Text.Json.Serialization.ReferenceHandler.IgnoreCycles;
        opt.JsonSerializerOptions.WriteIndented = true;
    });

builder.Services.AddOpenApi();

var app = builder.Build();

// ─── Middleware ──────────────────────────────────────────────────────────────
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/openapi/v1.json", "Lucem Museum API v1");
    options.RoutePrefix = "swagger";
});

app.UseCors("AllowAngular");

app.UseHttpsRedirection();

// Archivos subidos desde el panel de administración (imagen, audioguía, modelo 3D).
// Se guardan en WebApiMuseoVirtual/uploads y se sirven en /uploads/...
// Va después de UseCors para que el visor 3D pueda leer los .glb desde el frontend.
var uploadsPath = Path.Combine(app.Environment.ContentRootPath, "uploads");
Directory.CreateDirectory(uploadsPath);
var tiposDeArchivo = new FileExtensionContentTypeProvider();
tiposDeArchivo.Mappings[".glb"] = "model/gltf-binary";
tiposDeArchivo.Mappings[".gltf"] = "model/gltf+json";
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(uploadsPath),
    RequestPath = "/uploads",
    ContentTypeProvider = tiposDeArchivo
});



app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
