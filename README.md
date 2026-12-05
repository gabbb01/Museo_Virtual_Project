# Lucem Museum — Museo Virtual

Plataforma web de un museo virtual donde los visitantes pueden explorar un catálogo de obras, recorrer exposiciones, comprar entradas para eventos y adquirir obras en venta. El personal del museo cuenta con paneles para administrar el contenido.

> Proyecto universitario — Base de Datos I, UNAH-COMAYAGUA.

---

## Tabla de contenido

- [Características](#-características)
- [Tecnologías](#-tecnologías)
- [Estructura del repositorio](#-estructura-del-repositorio)
- [Requisitos previos](#-requisitos-previos)
- [Instalación y ejecución](#-instalación-y-ejecución)
- [Usuarios de prueba](#-usuarios-de-prueba)
- [Roles y permisos](#-roles-y-permisos)
- [Páginas del frontend](#-páginas-del-frontend)
- [API REST](#-api-rest)
- [Base de datos](#-base-de-datos)
- [Arquitectura del backend](#-arquitectura-del-backend)
- [Configuración](#-configuración)
- [Integrantes](#-integrantes)

---

## Características

- **Catálogo de obras** con detalle, multimedia, valoraciones y favoritos.
- **Exposiciones** con sus obras y recorridos virtuales.
- **Eventos** y compra de entradas con control de cupo y código QR.
- **Carrito y órdenes de compra** con registro de pagos incluye pagos parciales.
- **Autenticación con JWT** y control de acceso por roles.
- **Paneles de administración** para obras, clientes y exposiciones.
- **Tema visual** configurable en el frontend.
- Lógica de negocio crítica implementada en **procedimientos almacenados** de SQL Server.

## Tecnologías

| Capa | Tecnología |
| --- | --- |
| Frontend | Angular 21, TypeScript 5.9, RxJS |
| Backend | ASP.NET Core Web API (.NET 10), Entity Framework Core |
| Base de datos | Microsoft SQL Server (T-SQL, procedimientos almacenados y vistas) |
| Autenticación | JWT Bearer |
| Documentación API | OpenAPI + Swagger UI |

##  Estructura del repositorio

```
Museo_Virtual_Project/
├── Frontend/                      # Aplicación Angular Lucem Museum Web
│   └── src/app/
│       ├── core/                  # guards, interceptors, models y services
│       └── pages/                 # páginas (inicio, catálogo, carrito, admin...)
├── WebApiMuseoVirtual/            # API REST en ASP.NET Core
│   ├── Controllers/               # Endpoints HTTP
│   ├── Features/                  # Lógica por funcionalidad (AppServices, DomainServices, Dtos)
│   ├── Infrastructure/            # Repositorios y acceso a datos
│   └── Models/                    # Entidades de EF Core (DbContext)
├── museo_virtual_sqlserver.sql    # Esquema completo: tablas, vistas y carga inicial
├── SP_museo_virtual.sql           # Procedimientos almacenados
├── seed_datos_prueba.sql          # Datos de prueba y usuarios de ejemplo
└── WebApiMuseoVirtual.slnx        # Solución de Visual Studio
```

##  Requisitos previos

- [.NET SDK 10](https://dotnet.microsoft.com/download)
- [Node.js](https://nodejs.org/) (LTS) y npm
- SQL Server o SQL Server Express (la configuración por defecto usa `localhost\SQLEXPRESS`)
- SQL Server Management Studio (SSMS) o Azure Data Studio para ejecutar los scripts
- Angular CLI (opcional): `npm install -g @angular/cli`

##  Instalación y ejecución

### 1. Clonar el repositorio

```bash
git clone https://github.com/gabbb01/Museo_Virtual_Project.git
cd Museo_Virtual_Project
```

### 2. Crear la base de datos

Ejecuta los scripts **en este orden** desde SSMS o Azure Data Studio:

1. `museo_virtual_sqlserver.sql` — crea la base `museo_virtual`, las tablas, vistas y datos iniciales.
2. `SP_museo_virtual.sql` — crea los procedimientos almacenados.
3. `seed_datos_prueba.sql` — agrega datos de prueba y los usuarios de ejemplo.

>  **Cuidado:** `museo_virtual_sqlserver.sql` **elimina y vuelve a crear** la base de datos `museo_virtual` si ya existe. Se pierden todos los datos previos.

### 3. Levantar el backend

```bash
cd WebApiMuseoVirtual
dotnet restore
dotnet run --launch-profile https
```

La API queda disponible en:

- `https://localhost:7297`
- `http://localhost:5229`
- Swagger UI: `https://localhost:7297/swagger`

> Si usas otra instancia de SQL Server, ajusta la cadena de conexión en `appsettings.json` (ver [Configuración](#-configuración)).

### 4. Levantar el frontend

```bash
cd Frontend
npm install
npm start
```

Abre [http://localhost:4200](http://localhost:4200). El frontend consume la API en `https://localhost:7297/api` (definido en `Frontend/src/environments/environment.ts`).

> Si el navegador bloquea la API por el certificado HTTPS de desarrollo, ejecuta una vez `dotnet dev-certs https --trust`.

##  Usuarios de prueba

Creados por `seed_datos_prueba.sql` (**solo para desarrollo**):

| Rol | Usuario / correo | Contraseña |
| --- | --- | --- |
| Administrador | `admin` | `admin123` |
| Visitante | `valeria.nunez@correo.com` | `Visitante123!` |

##  Roles y permisos

| Rol | Acceso principal |
| --- | --- |
| **Administrador** | Acceso total |
| **Curador Jefe** | Obras, exposiciones y creación de eventos |
| **Curador Asociado** | Obras y exposiciones |
| **Gestor de Tienda** | Administración de clientes |
| **Coordinador de Eventos** | Creación de eventos |
| **Visitante / Cliente** | Catálogo, favoritos, valoraciones, compras y entradas |

##  Páginas del frontend

| Ruta | Descripción | Acceso |
| --- | --- | --- |
| `/inicio` | Página principal | Público |
| `/acceso` | Inicio de sesión y registro | Público |
| `/catalogo` | Catálogo de obras | Público |
| `/obras/:id` | Detalle de una obra | Público |
| `/exposiciones` | Listado de exposiciones | Público |
| `/eventos` | Eventos y compra de entradas | Público |
| `/carrito` | Carrito de compras | Público |
| `/admin/obras` | Administración de obras | Administrador, Curador Jefe, Curador Asociado |
| `/admin/clientes` | Administración de clientes | Administrador, Gestor de Tienda |
| `/curador/exposiciones` | Gestión de exposiciones | Administrador, Curador Jefe, Curador Asociado |

##  API REST

Prefijo base: `/api`. La documentación interactiva está en `/swagger`.

### Auth — `/api/Auth`

| Método | Ruta | Descripción | Auth |
| --- | --- | --- | --- |
| POST | `/login` | Iniciar sesión (devuelve JWT) | No |
| POST | `/registro` | Registrar un nuevo usuario | No |
| GET | `/me` | Datos del usuario autenticado | Sí |

### Obras — `/api/Obras`

| Método | Ruta | Descripción | Auth |
| --- | --- | --- | --- |
| GET | `/` | Listar obras | No |
| GET | `/catalogo` | Catálogo público | No |
| GET | `/{id}` | Detalle de una obra | No |
| GET | `/{id}/multimedia` | Multimedia de la obra | No |
| GET | `/{id}/valoraciones` | Valoraciones de la obra | No |
| GET | `/favoritos` | Favoritos del usuario | Sí |
| POST | `/{id}/valoraciones` | Registrar valoración | Sí |
| POST | `/{id}/favorito` | Marcar/desmarcar favorito | Sí |
| POST | `/` | Crear obra | Admin, Curadores |
| PUT | `/{id}` | Actualizar obra | Admin, Curadores |
| PATCH | `/{id}/activa` | Activar/desactivar obra | Admin, Curadores |

### Exposiciones — `/api/Exposiciones`

| Método | Ruta | Descripción | Auth |
| --- | --- | --- | --- |
| GET | `/` | Listar exposiciones | No |
| GET | `/{id}` | Detalle | No |
| GET | `/{id}/obras` | Obras de la exposición | No |
| GET | `/{id}/recorridos` | Recorridos virtuales | No |
| POST | `/` | Crear exposición | Admin, Curadores |
| PUT | `/{id}` | Actualizar exposición | Admin, Curadores |
| POST | `/{id}/obras` | Agregar obra a la exposición | Admin, Curadores |
| DELETE | `/{id}/obras/{idObra}` | Quitar obra de la exposición | Admin, Curadores |

### Eventos — `/api/Eventos`

| Método | Ruta | Descripción | Auth |
| --- | --- | --- | --- |
| GET | `/` | Listar eventos | No |
| GET | `/{id}` | Detalle | No |
| POST | `/` | Crear evento | Admin, Coordinador de Eventos, Curador Jefe |
| POST | `/entradas` | Comprar entrada | Sí |
| GET | `/entradas/mis-entradas` | Mis entradas | Sí |
| GET | `/entradas/usuario/{idUsuario}` | Entradas de un usuario | Sí |

### Órdenes de compra — `/api/OrdenesCompra` (requiere autenticación)

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/mis-ordenes` | Órdenes del usuario autenticado |
| GET | `/cliente/{idCliente}` | Órdenes de un cliente |
| GET | `/{id}` | Detalle de una orden |
| POST | `/` | Crear orden de compra |
| POST | `/{id}/pagos` | Registrar un pago |

### Clientes — `/api/Clientes` (solo Administrador y Gestor de Tienda)

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/` | Listar clientes |
| GET | `/{id}` | Detalle |
| POST | `/` | Crear cliente |
| PUT | `/{id}` | Actualizar cliente |
| DELETE | `/{id}` | Eliminar cliente |

### Catálogos — `/api/Catalogos`

Todos son `GET` y públicos: `categorias`, `tecnicas`, `movimientos`, `estados-conservacion`, `salas-virtuales`, `metodos-pago`, `tipos-entrada`, `tipos-evento`, `monedas`, `roles`, `ciudades`.

##  Base de datos

- **Motor:** Microsoft SQL Server — base `museo_virtual`.
- **Esquema:** 37 tablas y varias vistas (obras en venta, exposiciones activas, ranking de valoraciones, resumen de órdenes, auditoría de acceso, entre otras).
- **Dominios principales:** personas y usuarios, roles y permisos, obras y artistas, exposiciones y salas virtuales, recorridos, eventos y entradas, órdenes de compra y pagos, valoraciones y favoritos, historial de conservación y bitácora de accesos.

### Procedimientos almacenados

| Procedimiento | Función |
| --- | --- |
| `SP_COMPRAR_ENTRADA` | Compra una entrada para una exposición y, opcionalmente, un evento. Valida usuario, fechas y cupo. |
| `SP_REGISTRAR_VALORACION` | Registra la valoración de un usuario sobre una obra. |
| `SP_AGREGAR_OBRA_EXPOSICION` | Asocia una obra a una exposición. |
| `SP_CREAR_ORDEN_COMPRA` | Crea una orden de compra con sus detalles. |
| `SP_REGISTRAR_PAGO` | Registra un pago (total o parcial) sobre una orden. |

**Convención de salida:** `@pnTipoMensaje = 0` indica éxito, `1` indica error de validación, y `@pcMensaje` describe el resultado.
**Convención de nombres:** parámetros con prefijo `p` (`pn` numérico, `pc` texto, `pd` fecha) y variables con prefijo `v`.

##  Arquitectura del backend

El backend se organiza por funcionalidades. Cada petición pasa por estas capas:

```
Controller  →  AppService  →  DomainService  →  Repository  →  SQL Server
 (HTTP)       (orquestación)  (reglas de negocio)  (acceso a datos / SP)
```

- **Controllers:** reciben la petición HTTP, validan permisos y devuelven la respuesta.
- **AppServices:** coordinan el caso de uso y transforman datos a DTOs.
- **DomainServices:** contienen las reglas de negocio.
- **Repositories:** acceden a la base de datos mediante Entity Framework y procedimientos almacenados.
- **Dependencias:** se registran por inyección de dependencias en `Program.cs`.

##  Configuración

Archivo `WebApiMuseoVirtual/appsettings.json`:

```json
{
  "ConnectionStrings": {
    "conexion": "Server=localhost\\SQLEXPRESS; DataBase=museo_virtual; Integrated Security=True; TrustServerCertificate=True;"
  },
  "Jwt": {
    "Key": "<clave-secreta-de-al-menos-32-caracteres>",
    "Issuer": "LucemMuseumApi",
    "Audience": "LucemMuseumFrontend",
    "ExpireMinutes": 480
  }
}
```

- Si tu instancia de SQL Server no es `localhost\SQLEXPRESS`, cambia `Server=` en la cadena de conexión.
- **CORS:** el backend solo acepta peticiones desde `http://localhost:4200`.
- **Recomendado:** no subas claves reales al repositorio. Usa [User Secrets](https://learn.microsoft.com/aspnet/core/security/app-secrets) (`dotnet user-secrets set "Jwt:Key" "..."`) o variables de entorno para la clave JWT.

##  Integrantes

| Nombre |
| --- | --- |
| Gabriel Ordoñez - 20231930069 | 
| Eliu Vallecillo - 20231930134 | 
| Kenneth Ramirez - 20241900233 | 

---

Proyecto desarrollado con fines académicos.
