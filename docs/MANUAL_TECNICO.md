# Manual Técnico — Lucem Museum (Museo Virtual)

Proyecto universitario desarrollado para **Base de Datos I (UNAH-Comayagua)**.  
Arquitectura compuesta por un frontend SPA en **Angular 21**, una API REST en **ASP.NET Core Web API (.NET 10)** y una base de datos relacional en **Microsoft SQL Server**.

---

## 1. Arquitectura general del sistema

```text
+-----------------------------------+       HTTPS + JSON + JWT        +----------------------------------------+
|       Frontend (Angular 21)       | ------------------------------> |   Backend (ASP.NET Core Web API .NET 10) |
|  http://localhost:4200            |                                 |   https://localhost:7297               |
|  - Pages (10 módulos)             | <------------------------------ |   http://localhost:5229                |
|  - MuseoApiService + CartService  |       Static /uploads/...       |   - Controllers -> AppServices         |
|  - jwtInterceptor + roleGuard     |                                 |   - DomainServices -> Repositories     |
+-----------------------------------+                                 +----------------------------------------+
                                                                                          |
                                                                          EF Core 10 + SqlClient (EXEC SP_*)
                                                                                          v
                                                                      +----------------------------------------+
                                                                      |  Microsoft SQL Server (SQLEXPRESS)     |
                                                                      |  Base de datos: museo_virtual          |
                                                                      |  37 tablas · 10 vistas · 5 SPs         |
                                                                      +----------------------------------------+
```

---

## 2. Procedimiento de instalación

### 2.1. Requisitos previos
1. **Sistema operativo**: Windows 10 / 11 (x64).
2. **Motor de base de datos**: Microsoft SQL Server o SQL Server Express (instancia por defecto `localhost\SQLEXPRESS`) y **SQL Server Management Studio (SSMS)** o `sqlcmd`.
3. **Backend**: [.NET SDK 10.0](https://dotnet.microsoft.com/download) (verificado con `10.0.403`).
4. **Frontend**: [Node.js LTS](https://nodejs.org/) (v24.x o v22.x) y **npm** (v11.x). Angular CLI (`@angular/cli`) es opcional de forma global porque el proyecto lo incluye en `devDependencies`.

---

### 2.2. Instalación y creación de la base de datos

Ejecutar los scripts SQL **en el siguiente orden exacto** (desde SSMS o mediante `sqlcmd` en la raíz del repositorio):

1. **Esquema, vistas y carga inicial de datos** (`museo_virtual_sqlserver.sql`):
   - Crea (o recrea) la base de datos `museo_virtual`, las 37 tablas con sus constraints y propiedades extendidas, las 10 vistas del sistema y la carga inicial de datos reales.
   > **Nota:** Este script elimina la base `museo_virtual` si ya existe antes de volver a crearla.
2. **Procedimientos almacenados** (`SP_museo_virtual.sql`):
   - Crea los 5 procedimientos almacenados de negocio (`SP_COMPRAR_ENTRADA`, `SP_REGISTRAR_VALORACION`, `SP_AGREGAR_OBRA_EXPOSICION`, `SP_CREAR_ORDEN_COMPRA`, `SP_REGISTRAR_PAGO`).
3. **Datos de prueba y usuarios de acceso rápido** (`seed_datos_prueba.sql`):
   - Agrega usuarios de prueba (`admin` / `valeria.nunez@correo.com`), obras maestras adicionales, eventos de prueba y órdenes de ejemplo.
4. **Multimedia, audioguías y modelos 3D** (`seed_multimedia_audio_3d.sql`):
   - Limpia rutas externas obsoletas y vincula los archivos locales de audio (`/audios/*.mp3`) y modelos 3D (`/models/*.glb`).
5. **Imágenes locales de exposiciones** (`rutas_locales_exposiciones.sql`):
   - Asigna las rutas `/images/exposiciones/*.jpg` a cada exposición (opcional si no se usa `seed_imagenes_exposiciones.sql`).

Ejemplo de ejecución automatizada por consola (`sqlcmd`):

```powershell
sqlcmd -S "localhost\SQLEXPRESS" -E -i "museo_virtual_sqlserver.sql"
sqlcmd -S "localhost\SQLEXPRESS" -E -i "SP_museo_virtual.sql"
sqlcmd -S "localhost\SQLEXPRESS" -E -i "seed_datos_prueba.sql"
sqlcmd -S "localhost\SQLEXPRESS" -E -i "seed_multimedia_audio_3d.sql"
sqlcmd -S "localhost\SQLEXPRESS" -E -i "rutas_locales_exposiciones.sql"
```

---

### 2.3. Instalación y ejecución del Backend (`WebApiMuseoVirtual`)

1. Abrir una terminal en la carpeta `WebApiMuseoVirtual/`:
   ```powershell
   cd WebApiMuseoVirtual
   ```
2. Restaurar paquetes NuGet y compilar:
   ```powershell
   dotnet restore
   dotnet build
   ```
3. Confiar en el certificado HTTPS de desarrollo (solo la primera vez):
   ```powershell
   dotnet dev-certs https --trust
   ```
4. Ejecutar la API con el perfil HTTPS:
   ```powershell
   dotnet run --launch-profile https
   ```
5. Verificar endpoints disponibles:
   - API HTTPS: `https://localhost:7297`
   - API HTTP: `http://localhost:5229`
   - Documentación OpenAPI / Swagger UI: `https://localhost:7297/swagger`

---

### 2.4. Instalación y ejecución del Frontend (`Frontend`)

1. Abrir otra terminal en la carpeta `Frontend/`:
   ```powershell
   cd Frontend
   ```
2. Instalar dependencias de Node:
   ```powershell
   npm install
   ```
   *(Si PowerShell bloquea `npm.ps1` por política de ejecución, usar `cmd /c npm install`.)*
3. Levantar el servidor de desarrollo Angular:
   ```powershell
   npm start
   ```
4. Abrir en el navegador: **`http://localhost:4200`**
5. Para generar el paquete de producción (`Frontend/dist/LucemMuseumWeb`):
   ```powershell
   npx ng build
   ```

---

## 3. Procedimiento de conexión entre el aplicativo y la base de datos

La comunicación sigue un flujo completo desde la SPA de Angular hasta SQL Server:

### 3.1. Conexión Frontend → Backend (HTTP + JWT + CORS)
1. **URL base de la API**: definida en `Frontend/src/environments/environment.ts`:
   ```ts
   export const environment = {
     production: false,
     apiUrl: 'https://localhost:7297/api',
     googleClientId: '606136944493-cc7fcnd260edkqn9lr1e7r95fcijhji4.apps.googleusercontent.com'
   };
   ```
2. **Cliente HTTP e Interceptor JWT**:
   - Registrado en `Frontend/src/app/app.config.ts` mediante `provideHttpClient(withInterceptors([jwtInterceptor]))`.
   - `jwtInterceptor` (`Frontend/src/app/core/interceptors/jwt.interceptor.ts`) lee el token JWT desde `localStorage` (`lucem_jwt_token`) e inyecta automáticamente la cabecera:
     ```http
     Authorization: Bearer <token_jwt>
     ```
   - Si el backend responde `401 Unauthorized`, el interceptor cierra la sesión local y redirige a `/acceso`.
3. **Política CORS en el Backend**:
   - Configurada en `WebApiMuseoVirtual/Program.cs` con la política `"AllowAngular"` autorizando el origen `http://localhost:4200`, cualquier cabecera y cualquier método HTTP (`app.UseCors("AllowAngular")`).
4. **Archivos multimedia subidos (`/uploads/...`)**:
   - Cuando se suben imágenes, audios o modelos `.glb` desde *Admin: obras*, `ObrasController.UploadMultimedia` los guarda en `WebApiMuseoVirtual/uploads/{images|audios|models}` y `Program.cs` los sirve como archivos estáticos bajo `/uploads` (con MIME types `.glb` → `model/gltf-binary` y `.gltf` → `model/gltf+json`).
   - En el frontend, `MuseoApiService.resolverMedia()` antepone `https://localhost:7297` a cualquier ruta que comience con `/uploads/`.

---

### 3.2. Conexión Backend → SQL Server (`MuseoVirtualContext` y Procedimientos Almacenados)
1. **Cadena de conexión**: definida en `WebApiMuseoVirtual/appsettings.json`:
   ```json
   "ConnectionStrings": {
     "conexion": "Server=localhost\\SQLEXPRESS; DataBase=museo_virtual;Integrated Security=True; TrustServerCertificate=True;"
   }
   ```
   - `Server=localhost\SQLEXPRESS`: instancia local de SQL Server Express (cambiar si se usa una instancia nombrada distinta o SQL Server completo, p. ej. `Server=localhost;` o `Server=.;`).
   - `DataBase=museo_virtual`: nombre de la base creada por `museo_virtual_sqlserver.sql`.
   - `Integrated Security=True`: autenticación integrada de Windows (SSPI) usando el usuario del sistema operativo. Si se requiere usuario SQL (`sa` u otro), reemplazar por `User Id=<usuario>; Password=<clave>;`.
   - `TrustServerCertificate=True`: acepta el certificado TLS local de SQL Server en entorno de desarrollo.
2. **Registro de DbContext en DI** (`WebApiMuseoVirtual/Program.cs`):
   ```csharp
   builder.Services.AddDbContext<MuseoVirtualContext>(options =>
       options.UseSqlServer(builder.Configuration.GetConnectionString("conexion")));
   ```
3. **Acceso híbrido a datos en la capa `Infrastructure/Repository/`**:
   - **Consultas y catálogos**: utilizan LINQ sobre `MuseoVirtualContext` (tablas y vistas como `VwCatalogoObras`, `VwResumenOrdenesCompras`, `VwUsuariosRoles`).
   - **Operaciones críticas de negocio**: invocan los **5 procedimientos almacenados** mediante `_context.Database.ExecuteSqlRawAsync("EXEC dbo.SP_... ...")` con `SqlParameter` y la clase auxiliar `SpOutputHelper`, capturando `@pnTipoMensaje` (`0` = éxito, `1` = error de validación) y `@pcMensaje`:
     - `EventosRepository.CreateEntradaAsync` → `SP_COMPRAR_ENTRADA`
     - `ObrasRepository.AddOrUpdateValoracionAsync` → `SP_REGISTRAR_VALORACION`
     - `ExposicionesRepository.AddObraAsync` → `SP_AGREGAR_OBRA_EXPOSICION`
     - `OrdenesCompraRepository.CreateOrdenViaSpAsync` → `SP_CREAR_ORDEN_COMPRA`
     - `OrdenesCompraRepository.RegistrarPagoViaSpAsync` → `SP_REGISTRAR_PAGO`

---

## 4. Credenciales y configuración utilizadas

### 4.1. Credenciales de Base de Datos
| Parámetro | Valor configurado | Archivo |
| --- | --- | --- |
| Servidor / Instancia | `localhost\SQLEXPRESS` | `WebApiMuseoVirtual/appsettings.json` |
| Base de datos | `museo_virtual` | `WebApiMuseoVirtual/appsettings.json` |
| Autenticación SQL | Integrada de Windows (`Integrated Security=True`) | `WebApiMuseoVirtual/appsettings.json` |
| Certificado TLS | `TrustServerCertificate=True` | `WebApiMuseoVirtual/appsettings.json` |

---

### 4.2. Configuración de Autenticación (JWT, Google OAuth y PayPal)
| Servicio | Clave / Parámetro | Valor de desarrollo | Ubicación |
| --- | --- | --- | --- |
| **JWT** | `Jwt:Key` | `LucemMuseum_SuperSecretKey_2026_Min32Chars_Security!` | `WebApiMuseoVirtual/appsettings.json` |
| **JWT** | `Jwt:Issuer` | `LucemMuseumApi` | `WebApiMuseoVirtual/appsettings.json` |
| **JWT** | `Jwt:Audience` | `LucemMuseumFrontend` | `WebApiMuseoVirtual/appsettings.json` |
| **JWT** | `Jwt:ExpireMinutes` | `480` (8 horas) | `WebApiMuseoVirtual/appsettings.json` |
| **Algoritmo de contraseñas** | Hash | SHA-256 en hexadecimal minúsculas | `AuthDomainService.cs` |
| **Google Sign-In** | `ClientId` | `606136944493-cc7fcnd260edkqn9lr1e7r95fcijhji4.apps.googleusercontent.com` | `appsettings.json` y `environment.ts` |
| **PayPal Sandbox** | `client-id` (SDK JS) | Configurado en etiqueta `<script>` (modo USD Sandbox) | `Frontend/src/index.html` |

> **Recomendación de seguridad para producción:** mover `Jwt:Key` fuera de `appsettings.json` usando `dotnet user-secrets set "Jwt:Key" "<clave-segura>"` o variables de entorno, y utilizar autenticación SQL con usuario de privilegios mínimos en lugar de permisos administrativos.

---

### 4.3. Credenciales de usuarios de prueba del aplicativo

Cuentas precargadas por `museo_virtual_sqlserver.sql` y `seed_datos_prueba.sql`:

| Usuario / Correo | Contraseña | Rol en BD | Origen | Acceso principal |
| --- | --- | --- | --- | --- |
| `admin` | `admin123` | `Administrador` (`id_rol = 1`) | `seed_datos_prueba.sql` | Acceso total (obras, clientes, exposiciones, eventos, compras) |
| `admin@lucem.hn` | `Admin123!` | `Administrador` (`id_rol = 1`) | `museo_virtual_sqlserver.sql` | Acceso total al sistema |
| `curador@lucem.hn` | `Curador123!` | `Curador Jefe` (`id_rol = 2`) | `museo_virtual_sqlserver.sql` | Obras, exposiciones y creación de eventos |
| `ana.reyes@correo.com` | `Visitante123!` | `Visitante Registrado` (`id_rol = 5`) | `museo_virtual_sqlserver.sql` | Catálogo, favoritos, valoraciones, entradas y compras (con orden pendiente de prueba) |
| `carlos.pineda@correo.com` | `Visitante123!` | `Visitante Registrado` (`id_rol = 5`) | `museo_virtual_sqlserver.sql` | Catálogo, favoritos, valoraciones, entradas y compras |
| `sofia.lagos@correo.com` | `Visitante123!` | `Visitante VIP` (`id_rol = 6`) | `museo_virtual_sqlserver.sql` | Catálogo, entradas y compras |
| `valeria.nunez@correo.com` | `Visitante123!` | `Visitante Registrado` (`id_rol = 5`) | `seed_datos_prueba.sql` | Catálogo, entradas y órdenes de prueba |
| `daniela.matamoros@lucem.hn` | `Visitante123!` | `Gestor de Tienda` (`id_rol = 9`) | `museo_virtual_sqlserver.sql` | Administración de clientes (`/admin/clientes`) |
| `andres.cordova@lucem.hn` | `Visitante123!` | `Coordinador de Eventos` (`id_rol = 10`) | `museo_virtual_sqlserver.sql` | Creación de eventos (`POST /api/eventos`) |

Además, desde la pantalla **Acceso (`/acceso`) → Crear cuenta**, cualquier visitante puede registrar una cuenta nueva con el rol deseado o iniciar sesión mediante **Google Sign-In**.
