-- ============================================================================
-- PROYECTO: MUSEO VIRTUAL (BASE DE DATOS I - UNAH)
-- MOTOR: MICROSOFT SQL SERVER (T-SQL)
-- ARCHIVO 2: SCRIPT COMPLETO (DDL, COMENTARIOS, VISTAS Y CARGA MASIVA)
-- ============================================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'museo_virtual')
BEGIN
    ALTER DATABASE museo_virtual SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE museo_virtual;
END
GO

CREATE DATABASE museo_virtual;
GO

USE museo_virtual;
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- 1. CREACIÓN DE TABLAS, TIPOS DE DATOS OPTIMIZADOS Y CONSTRAINTS NOMBRADOS
-- ============================================================================

-- 1.1. pais
CREATE TABLE dbo.pais (
    id_pais INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    codigo_iso CHAR(2) NOT NULL,
    CONSTRAINT pk_pais PRIMARY KEY (id_pais),
    CONSTRAINT uq_pais_nombre UNIQUE (nombre),
    CONSTRAINT uq_pais_iso UNIQUE (codigo_iso)
);
GO

-- 1.2. ciudad
CREATE TABLE dbo.ciudad (
    id_ciudad INT IDENTITY(1,1) NOT NULL,
    id_pais INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT pk_ciudad PRIMARY KEY (id_ciudad),
    CONSTRAINT uq_ciudad_pais_nombre UNIQUE (id_pais, nombre),
    CONSTRAINT fk_ciudad_pais FOREIGN KEY (id_pais) REFERENCES dbo.pais(id_pais)
);
GO

-- 1.3. moneda
CREATE TABLE dbo.moneda (
    id_moneda INT IDENTITY(1,1) NOT NULL,
    codigo CHAR(3) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    simbolo VARCHAR(5) NOT NULL,
    CONSTRAINT pk_moneda PRIMARY KEY (id_moneda),
    CONSTRAINT uq_moneda_codigo UNIQUE (codigo)
);
GO

-- 1.4. metodo_pago
CREATE TABLE dbo.metodo_pago (
    id_metodo_pago INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150) NULL,
    activo BIT NOT NULL CONSTRAINT df_metodo_pago_activo DEFAULT (1),
    CONSTRAINT pk_metodo_pago PRIMARY KEY (id_metodo_pago),
    CONSTRAINT uq_metodo_pago_nombre UNIQUE (nombre)
);
GO

-- 1.5. rol
CREATE TABLE dbo.rol (
    id_rol INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(40) NOT NULL,
    descripcion VARCHAR(150) NULL,
    CONSTRAINT pk_rol PRIMARY KEY (id_rol),
    CONSTRAINT uq_rol_nombre UNIQUE (nombre)
);
GO

-- 1.6. permiso
CREATE TABLE dbo.permiso (
    id_permiso INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(60) NOT NULL,
    descripcion VARCHAR(150) NULL,
    CONSTRAINT pk_permiso PRIMARY KEY (id_permiso),
    CONSTRAINT uq_permiso_codigo UNIQUE (codigo)
);
GO

-- 1.7. rol_permiso
CREATE TABLE dbo.rol_permiso (
    id_rol INT NOT NULL,
    id_permiso INT NOT NULL,
    CONSTRAINT pk_rol_permiso PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT fk_rolperm_rol FOREIGN KEY (id_rol) REFERENCES dbo.rol(id_rol) ON DELETE CASCADE,
    CONSTRAINT fk_rolperm_permiso FOREIGN KEY (id_permiso) REFERENCES dbo.permiso(id_permiso) ON DELETE CASCADE
);
GO

-- 1.8. persona
CREATE TABLE dbo.persona (
    id_persona INT IDENTITY(1,1) NOT NULL,
    id_ciudad INT NULL,
    pnombre VARCHAR(45) NOT NULL,
    snombre VARCHAR(45) NULL,
    papellido VARCHAR(45) NOT NULL,
    sapellido VARCHAR(45) NULL,
    identificacion VARCHAR(20) NULL,
    fecha_nacimiento DATE NULL,
    telefono VARCHAR(20) NULL,
    direccion VARCHAR(200) NULL,
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT df_persona_fecha_creacion DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_persona PRIMARY KEY (id_persona),
    CONSTRAINT fk_persona_ciudad FOREIGN KEY (id_ciudad) REFERENCES dbo.ciudad(id_ciudad)
);
CREATE UNIQUE INDEX uq_persona_identificacion ON dbo.persona(identificacion) WHERE identificacion IS NOT NULL;
GO

-- 1.9. usuario
CREATE TABLE dbo.usuario (
    id_persona INT NOT NULL,
    id_rol INT NOT NULL,
    correo VARCHAR(120) NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    fecha_registro DATETIME2(0) NOT NULL CONSTRAINT df_usuario_fecha_registro DEFAULT (SYSDATETIME()),
    activo BIT NOT NULL CONSTRAINT df_usuario_activo DEFAULT (1),
    CONSTRAINT pk_usuario PRIMARY KEY (id_persona),
    CONSTRAINT uq_usuario_correo UNIQUE (correo),
    CONSTRAINT fk_usuario_persona FOREIGN KEY (id_persona) REFERENCES dbo.persona(id_persona) ON DELETE CASCADE,
    CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES dbo.rol(id_rol)
);
GO

-- 1.10. bitacora_acceso
CREATE TABLE dbo.bitacora_acceso (
    id_bitacora INT IDENTITY(1,1) NOT NULL,
    id_usuario INT NOT NULL,
    fecha_hora DATETIME2(0) NOT NULL CONSTRAINT df_bitacora_fecha_hora DEFAULT (SYSDATETIME()),
    ip_origen VARCHAR(45) NULL,
    accion VARCHAR(50) NOT NULL,
    exitoso BIT NOT NULL CONSTRAINT df_bitacora_exitoso DEFAULT (1),
    CONSTRAINT pk_bitacora_acceso PRIMARY KEY (id_bitacora),
    CONSTRAINT fk_bitacora_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_persona)
);
GO

-- 1.11. artista
CREATE TABLE dbo.artista (
    id_persona INT NOT NULL,
    id_pais INT NOT NULL,
    nombre_artistico VARCHAR(120) NOT NULL,
    fecha_fallecimiento DATE NULL,
    biografia VARCHAR(1000) NULL,
    sitio_web VARCHAR(200) NULL,
    CONSTRAINT pk_artista PRIMARY KEY (id_persona),
    CONSTRAINT fk_artista_persona FOREIGN KEY (id_persona) REFERENCES dbo.persona(id_persona) ON DELETE CASCADE,
    CONSTRAINT fk_artista_pais FOREIGN KEY (id_pais) REFERENCES dbo.pais(id_pais)
);
GO

-- 1.12. movimiento_artistico
CREATE TABLE dbo.movimiento_artistico (
    id_movimiento INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    descripcion VARCHAR(1000) NULL,
    anio_inicio SMALLINT NULL,
    anio_fin SMALLINT NULL,
    CONSTRAINT pk_movimiento_artistico PRIMARY KEY (id_movimiento),
    CONSTRAINT uq_movimiento_nombre UNIQUE (nombre),
    CONSTRAINT ck_movimiento_anios CHECK (anio_fin IS NULL OR anio_inicio IS NULL OR anio_fin >= anio_inicio)
);
GO

-- 1.13. tecnica
CREATE TABLE dbo.tecnica (
    id_tecnica INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    descripcion VARCHAR(200) NULL,
    CONSTRAINT pk_tecnica PRIMARY KEY (id_tecnica),
    CONSTRAINT uq_tecnica_nombre UNIQUE (nombre)
);
GO

-- 1.14. categoria_obra
CREATE TABLE dbo.categoria_obra (
    id_categoria INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    descripcion VARCHAR(200) NULL,
    CONSTRAINT pk_categoria_obra PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)
);
GO

-- 1.15. estado_conservacion
CREATE TABLE dbo.estado_conservacion (
    id_estado_conservacion INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200) NULL,
    CONSTRAINT pk_estado_conservacion PRIMARY KEY (id_estado_conservacion),
    CONSTRAINT uq_estcons_nombre UNIQUE (nombre)
);
GO

-- 1.16. obra
CREATE TABLE dbo.obra (
    id_obra INT IDENTITY(1,1) NOT NULL,
    id_categoria INT NOT NULL,
    id_tecnica INT NOT NULL,
    id_movimiento INT NULL,
    id_estado_conservacion INT NOT NULL,
    id_moneda INT NULL,
    titulo VARCHAR(200) NOT NULL,
    anio_creacion SMALLINT NULL,
    descripcion VARCHAR(1000) NULL,
    alto_cm DECIMAL(8,2) NULL,
    ancho_cm DECIMAL(8,2) NULL,
    profundidad_cm DECIMAL(8,2) NULL,
    en_venta BIT NOT NULL CONSTRAINT df_obra_en_venta DEFAULT (0),
    precio DECIMAL(12,2) NULL,
    fecha_ingreso DATE NOT NULL,
    activa BIT NOT NULL CONSTRAINT df_obra_activa DEFAULT (1),
    CONSTRAINT pk_obra PRIMARY KEY (id_obra),
    CONSTRAINT ck_obra_precio CHECK (precio IS NULL OR precio >= 0),
    CONSTRAINT ck_obra_dimensiones CHECK ((alto_cm IS NULL OR alto_cm > 0) AND (ancho_cm IS NULL OR ancho_cm > 0) AND (profundidad_cm IS NULL OR profundidad_cm > 0)),
    CONSTRAINT fk_obra_categoria FOREIGN KEY (id_categoria) REFERENCES dbo.categoria_obra(id_categoria),
    CONSTRAINT fk_obra_tecnica FOREIGN KEY (id_tecnica) REFERENCES dbo.tecnica(id_tecnica),
    CONSTRAINT fk_obra_movimiento FOREIGN KEY (id_movimiento) REFERENCES dbo.movimiento_artistico(id_movimiento),
    CONSTRAINT fk_obra_estcons FOREIGN KEY (id_estado_conservacion) REFERENCES dbo.estado_conservacion(id_estado_conservacion),
    CONSTRAINT fk_obra_moneda FOREIGN KEY (id_moneda) REFERENCES dbo.moneda(id_moneda)
);
GO

-- 1.17. obra_artista
CREATE TABLE dbo.obra_artista (
    id_obra INT NOT NULL,
    id_artista INT NOT NULL,
    rol_artista VARCHAR(40) NOT NULL CONSTRAINT df_obra_artista_rol DEFAULT ('Autor'),
    CONSTRAINT pk_obra_artista PRIMARY KEY (id_obra, id_artista),
    CONSTRAINT fk_obart_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra) ON DELETE CASCADE,
    CONSTRAINT fk_obart_artista FOREIGN KEY (id_artista) REFERENCES dbo.artista(id_persona)
);
GO

-- 1.18. obra_multimedia
CREATE TABLE dbo.obra_multimedia (
    id_multimedia INT IDENTITY(1,1) NOT NULL,
    id_obra INT NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    url VARCHAR(255) NOT NULL,
    descripcion VARCHAR(200) NULL,
    es_principal BIT NOT NULL CONSTRAINT df_obra_multimedia_principal DEFAULT (0),
    CONSTRAINT pk_obra_multimedia PRIMARY KEY (id_multimedia),
    CONSTRAINT ck_obra_multimedia_tipo CHECK (tipo IN ('imagen', 'video', 'audio', 'modelo_3d')),
    CONSTRAINT fk_multi_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra) ON DELETE CASCADE
);
GO

-- 1.19. historial_conservacion
CREATE TABLE dbo.historial_conservacion (
    id_historial INT IDENTITY(1,1) NOT NULL,
    id_obra INT NOT NULL,
    id_estado_conservacion INT NOT NULL,
    fecha DATE NOT NULL,
    responsable VARCHAR(100) NOT NULL,
    observaciones VARCHAR(1000) NULL,
    CONSTRAINT pk_historial_conservacion PRIMARY KEY (id_historial),
    CONSTRAINT fk_histcons_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra),
    CONSTRAINT fk_histcons_estado FOREIGN KEY (id_estado_conservacion) REFERENCES dbo.estado_conservacion(id_estado_conservacion)
);
GO

-- 1.20. sala_virtual
CREATE TABLE dbo.sala_virtual (
    id_sala INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    descripcion VARCHAR(250) NULL,
    capacidad_visitantes INT NOT NULL,
    url_entorno_3d VARCHAR(255) NULL,
    activa BIT NOT NULL CONSTRAINT df_sala_virtual_activa DEFAULT (1),
    CONSTRAINT pk_sala_virtual PRIMARY KEY (id_sala),
    CONSTRAINT uq_sala_nombre UNIQUE (nombre),
    CONSTRAINT ck_sala_capacidad CHECK (capacidad_visitantes > 0)
);
GO

-- 1.21. curador
CREATE TABLE dbo.curador (
    id_persona INT NOT NULL,
    especialidad VARCHAR(100) NULL,
    biografia VARCHAR(1000) NULL,
    CONSTRAINT pk_curador PRIMARY KEY (id_persona),
    CONSTRAINT fk_curador_persona FOREIGN KEY (id_persona) REFERENCES dbo.persona(id_persona) ON DELETE CASCADE
);
GO

-- 1.22. exposicion
CREATE TABLE dbo.exposicion (
    id_exposicion INT IDENTITY(1,1) NOT NULL,
    id_sala INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    descripcion VARCHAR(1000) NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    es_permanente BIT NOT NULL CONSTRAINT df_exposicion_permanente DEFAULT (0),
    estado VARCHAR(20) NOT NULL CONSTRAINT df_exposicion_estado DEFAULT ('planificada'),
    CONSTRAINT pk_exposicion PRIMARY KEY (id_exposicion),
    CONSTRAINT ck_exposicion_estado CHECK (estado IN ('planificada', 'activa', 'finalizada')),
    CONSTRAINT ck_exposicion_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT fk_expo_sala FOREIGN KEY (id_sala) REFERENCES dbo.sala_virtual(id_sala)
);
GO

-- 1.23. exposicion_curador
CREATE TABLE dbo.exposicion_curador (
    id_exposicion INT NOT NULL,
    id_curador INT NOT NULL,
    CONSTRAINT pk_exposicion_curador PRIMARY KEY (id_exposicion, id_curador),
    CONSTRAINT fk_expcur_expo FOREIGN KEY (id_exposicion) REFERENCES dbo.exposicion(id_exposicion) ON DELETE CASCADE,
    CONSTRAINT fk_expcur_curador FOREIGN KEY (id_curador) REFERENCES dbo.curador(id_persona)
);
GO

-- 1.24. exposicion_obra
CREATE TABLE dbo.exposicion_obra (
    id_exposicion INT NOT NULL,
    id_obra INT NOT NULL,
    orden_visualizacion INT NOT NULL CONSTRAINT df_exposicion_obra_orden DEFAULT (1),
    posicion_en_sala VARCHAR(50) NULL,
    CONSTRAINT pk_exposicion_obra PRIMARY KEY (id_exposicion, id_obra),
    CONSTRAINT fk_expobra_expo FOREIGN KEY (id_exposicion) REFERENCES dbo.exposicion(id_exposicion) ON DELETE CASCADE,
    CONSTRAINT fk_expobra_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra)
);
GO

-- 1.25. recorrido_virtual
CREATE TABLE dbo.recorrido_virtual (
    id_recorrido INT IDENTITY(1,1) NOT NULL,
    id_exposicion INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(250) NULL,
    duracion_estimada_min INT NULL,
    CONSTRAINT pk_recorrido_virtual PRIMARY KEY (id_recorrido),
    CONSTRAINT fk_recorrido_expo FOREIGN KEY (id_exposicion) REFERENCES dbo.exposicion(id_exposicion)
);
GO

-- 1.26. recorrido_parada
CREATE TABLE dbo.recorrido_parada (
    id_parada INT IDENTITY(1,1) NOT NULL,
    id_recorrido INT NOT NULL,
    id_obra INT NOT NULL,
    orden INT NOT NULL,
    narracion VARCHAR(1000) NULL,
    CONSTRAINT pk_recorrido_parada PRIMARY KEY (id_parada),
    CONSTRAINT uq_parada_orden UNIQUE (id_recorrido, orden),
    CONSTRAINT fk_parada_recorrido FOREIGN KEY (id_recorrido) REFERENCES dbo.recorrido_virtual(id_recorrido) ON DELETE CASCADE,
    CONSTRAINT fk_parada_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra)
);
GO

-- 1.27. tipo_evento
CREATE TABLE dbo.tipo_evento (
    id_tipo_evento INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    descripcion VARCHAR(200) NULL,
    CONSTRAINT pk_tipo_evento PRIMARY KEY (id_tipo_evento),
    CONSTRAINT uq_tipoevento_nombre UNIQUE (nombre)
);
GO

-- 1.28. evento
CREATE TABLE dbo.evento (
    id_evento INT IDENTITY(1,1) NOT NULL,
    id_tipo_evento INT NOT NULL,
    id_exposicion INT NULL,
    titulo VARCHAR(150) NOT NULL,
    descripcion VARCHAR(1000) NULL,
    fecha_hora_inicio DATETIME2(0) NOT NULL,
    fecha_hora_fin DATETIME2(0) NOT NULL,
    cupo_maximo INT NULL,
    enlace_transmision VARCHAR(255) NULL,
    estado VARCHAR(20) NOT NULL CONSTRAINT df_evento_estado DEFAULT ('programado'),
    CONSTRAINT pk_evento PRIMARY KEY (id_evento),
    CONSTRAINT ck_evento_estado CHECK (estado IN ('programado', 'en_curso', 'finalizado', 'cancelado')),
    CONSTRAINT ck_evento_fechas CHECK (fecha_hora_fin > fecha_hora_inicio),
    CONSTRAINT fk_evento_tipo FOREIGN KEY (id_tipo_evento) REFERENCES dbo.tipo_evento(id_tipo_evento),
    CONSTRAINT fk_evento_expo FOREIGN KEY (id_exposicion) REFERENCES dbo.exposicion(id_exposicion)
);
GO

-- 1.29. tipo_entrada
CREATE TABLE dbo.tipo_entrada (
    id_tipo_entrada INT IDENTITY(1,1) NOT NULL,
    id_moneda INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150) NULL,
    precio DECIMAL(10,2) NOT NULL CONSTRAINT df_tipo_entrada_precio DEFAULT (0),
    CONSTRAINT pk_tipo_entrada PRIMARY KEY (id_tipo_entrada),
    CONSTRAINT uq_tipoentrada_nombre UNIQUE (nombre),
    CONSTRAINT ck_tipo_entrada_precio CHECK (precio >= 0),
    CONSTRAINT fk_tipoent_moneda FOREIGN KEY (id_moneda) REFERENCES dbo.moneda(id_moneda)
);
GO

-- 1.30. entrada
CREATE TABLE dbo.entrada (
    id_entrada INT IDENTITY(1,1) NOT NULL,
    id_tipo_entrada INT NOT NULL,
    id_usuario INT NOT NULL,
    id_exposicion INT NOT NULL,
    id_evento INT NULL,
    codigo_qr VARCHAR(64) NOT NULL,
    fecha_compra DATETIME2(0) NOT NULL CONSTRAINT df_entrada_fecha_compra DEFAULT (SYSDATETIME()),
    fecha_visita DATE NOT NULL,
    usada BIT NOT NULL CONSTRAINT df_entrada_usada DEFAULT (0),
    CONSTRAINT pk_entrada PRIMARY KEY (id_entrada),
    CONSTRAINT uq_entrada_qr UNIQUE (codigo_qr),
    CONSTRAINT fk_entrada_tipo FOREIGN KEY (id_tipo_entrada) REFERENCES dbo.tipo_entrada(id_tipo_entrada),
    CONSTRAINT fk_entrada_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_persona),
    CONSTRAINT fk_entrada_expo FOREIGN KEY (id_exposicion) REFERENCES dbo.exposicion(id_exposicion),
    CONSTRAINT fk_entrada_evento FOREIGN KEY (id_evento) REFERENCES dbo.evento(id_evento)
);
GO

-- 1.31. cliente
CREATE TABLE dbo.cliente (
    id_persona INT NOT NULL,
    rtn VARCHAR(20) NULL,
    direccion_envio VARCHAR(200) NULL,
    fecha_alta DATETIME2(0) NOT NULL CONSTRAINT df_cliente_fecha_alta DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_cliente PRIMARY KEY (id_persona),
    CONSTRAINT fk_cliente_persona FOREIGN KEY (id_persona) REFERENCES dbo.persona(id_persona) ON DELETE CASCADE
);
CREATE UNIQUE INDEX uq_cliente_rtn ON dbo.cliente(rtn) WHERE rtn IS NOT NULL;
GO

-- 1.32. estado_orden
CREATE TABLE dbo.estado_orden (
    id_estado_orden INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(40) NOT NULL,
    descripcion VARCHAR(150) NULL,
    CONSTRAINT pk_estado_orden PRIMARY KEY (id_estado_orden),
    CONSTRAINT uq_estorden_nombre UNIQUE (nombre)
);
GO

-- 1.33. orden_compra
CREATE TABLE dbo.orden_compra (
    id_orden INT IDENTITY(1,1) NOT NULL,
    id_cliente INT NOT NULL,
    id_estado_orden INT NOT NULL,
    id_moneda INT NOT NULL,
    fecha_orden DATETIME2(0) NOT NULL CONSTRAINT df_orden_compra_fecha DEFAULT (SYSDATETIME()),
    subtotal DECIMAL(12,2) NOT NULL,
    impuesto DECIMAL(12,2) NOT NULL CONSTRAINT df_orden_compra_impuesto DEFAULT (0),
    total DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_orden_compra PRIMARY KEY (id_orden),
    CONSTRAINT ck_orden_montos CHECK (subtotal >= 0 AND impuesto >= 0 AND total >= 0),
    CONSTRAINT fk_orden_cliente FOREIGN KEY (id_cliente) REFERENCES dbo.cliente(id_persona),
    CONSTRAINT fk_orden_estado FOREIGN KEY (id_estado_orden) REFERENCES dbo.estado_orden(id_estado_orden),
    CONSTRAINT fk_orden_moneda FOREIGN KEY (id_moneda) REFERENCES dbo.moneda(id_moneda)
);
GO

-- 1.34. detalle_orden
CREATE TABLE dbo.detalle_orden (
    id_detalle INT IDENTITY(1,1) NOT NULL,
    id_orden INT NOT NULL,
    id_obra INT NOT NULL,
    cantidad INT NOT NULL CONSTRAINT df_detalle_orden_cantidad DEFAULT (1),
    precio_unitario DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detalle_orden PRIMARY KEY (id_detalle),
    CONSTRAINT uq_detalle_orden_obra UNIQUE (id_orden, id_obra),
    CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT ck_detalle_precio CHECK (precio_unitario >= 0),
    CONSTRAINT fk_detalle_orden FOREIGN KEY (id_orden) REFERENCES dbo.orden_compra(id_orden) ON DELETE CASCADE,
    CONSTRAINT fk_detalle_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra)
);
GO

-- 1.35. pago
CREATE TABLE dbo.pago (
    id_pago INT IDENTITY(1,1) NOT NULL,
    id_orden INT NOT NULL,
    id_metodo_pago INT NOT NULL,
    monto DECIMAL(12,2) NOT NULL,
    fecha_pago DATETIME2(0) NOT NULL CONSTRAINT df_pago_fecha DEFAULT (SYSDATETIME()),
    referencia VARCHAR(60) NULL,
    estado VARCHAR(20) NOT NULL CONSTRAINT df_pago_estado DEFAULT ('pendiente'),
    CONSTRAINT pk_pago PRIMARY KEY (id_pago),
    CONSTRAINT ck_pago_monto CHECK (monto > 0),
    CONSTRAINT ck_pago_estado CHECK (estado IN ('pendiente', 'aprobado', 'rechazado')),
    CONSTRAINT fk_pago_orden FOREIGN KEY (id_orden) REFERENCES dbo.orden_compra(id_orden),
    CONSTRAINT fk_pago_metodo FOREIGN KEY (id_metodo_pago) REFERENCES dbo.metodo_pago(id_metodo_pago)
);
GO

-- 1.36. favorito
CREATE TABLE dbo.favorito (
    id_usuario INT NOT NULL,
    id_obra INT NOT NULL,
    fecha_agregado DATETIME2(0) NOT NULL CONSTRAINT df_favorito_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_favorito PRIMARY KEY (id_usuario, id_obra),
    CONSTRAINT fk_fav_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_persona) ON DELETE CASCADE,
    CONSTRAINT fk_fav_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra) ON DELETE CASCADE
);
GO

-- 1.37. valoracion
CREATE TABLE dbo.valoracion (
    id_valoracion INT IDENTITY(1,1) NOT NULL,
    id_usuario INT NOT NULL,
    id_obra INT NOT NULL,
    puntuacion TINYINT NOT NULL,
    comentario VARCHAR(1000) NULL,
    fecha DATETIME2(0) NOT NULL CONSTRAINT df_valoracion_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_valoracion PRIMARY KEY (id_valoracion),
    CONSTRAINT uq_valoracion_usuario_obra UNIQUE (id_usuario, id_obra),
    CONSTRAINT ck_valoracion_puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT fk_valor_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_persona),
    CONSTRAINT fk_valor_obra FOREIGN KEY (id_obra) REFERENCES dbo.obra(id_obra)
);
GO

-- ============================================================================
-- 2. COMENTARIOS EN TODAS LAS TABLAS Y COLUMNAS (MS_Description)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_comentar_objeto
    @tabla SYSNAME,
    @columna SYSNAME = NULL,
    @descripcion SQL_VARIANT
AS
BEGIN
    SET NOCOUNT ON;
    IF @columna IS NULL
        EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=@descripcion,
            @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=@tabla;
    ELSE
        EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=@descripcion,
            @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=@tabla,
            @level2type=N'COLUMN', @level2name=@columna;
END;
GO

EXEC dbo.sp_comentar_objeto 'pais', NULL, 'Catálogo de países';
EXEC dbo.sp_comentar_objeto 'pais', 'id_pais', 'Identificador único del país';
EXEC dbo.sp_comentar_objeto 'pais', 'nombre', 'Nombre del país';
EXEC dbo.sp_comentar_objeto 'pais', 'codigo_iso', 'Código ISO de 2 letras del país';

EXEC dbo.sp_comentar_objeto 'ciudad', NULL, 'Catálogo de ciudades por país';
EXEC dbo.sp_comentar_objeto 'ciudad', 'id_ciudad', 'Identificador único de la ciudad';
EXEC dbo.sp_comentar_objeto 'ciudad', 'id_pais', 'País al que pertenece la ciudad';
EXEC dbo.sp_comentar_objeto 'ciudad', 'nombre', 'Nombre de la ciudad';

EXEC dbo.sp_comentar_objeto 'moneda', NULL, 'Catálogo de monedas para precios y pagos';
EXEC dbo.sp_comentar_objeto 'moneda', 'id_moneda', 'Identificador único de la moneda';
EXEC dbo.sp_comentar_objeto 'moneda', 'codigo', 'Código ISO 4217 de la moneda (HNL, USD)';
EXEC dbo.sp_comentar_objeto 'moneda', 'nombre', 'Nombre de la moneda';
EXEC dbo.sp_comentar_objeto 'moneda', 'simbolo', 'Símbolo de la moneda';

EXEC dbo.sp_comentar_objeto 'metodo_pago', NULL, 'Catálogo de métodos de pago (tarjeta, transferencia, etc.)';
EXEC dbo.sp_comentar_objeto 'metodo_pago', 'id_metodo_pago', 'Identificador único del método de pago';
EXEC dbo.sp_comentar_objeto 'metodo_pago', 'nombre', 'Nombre del método de pago';
EXEC dbo.sp_comentar_objeto 'metodo_pago', 'descripcion', 'Descripción del método de pago';
EXEC dbo.sp_comentar_objeto 'metodo_pago', 'activo', 'Indica si el método está habilitado (1=sí, 0=no)';

EXEC dbo.sp_comentar_objeto 'rol', NULL, 'Catálogo de roles del sistema';
EXEC dbo.sp_comentar_objeto 'rol', 'id_rol', 'Identificador único del rol';
EXEC dbo.sp_comentar_objeto 'rol', 'nombre', 'Nombre del rol (Administrador, Curador, Visitante)';
EXEC dbo.sp_comentar_objeto 'rol', 'descripcion', 'Descripción de las responsabilidades del rol';

EXEC dbo.sp_comentar_objeto 'permiso', NULL, 'Catálogo de permisos del sistema';
EXEC dbo.sp_comentar_objeto 'permiso', 'id_permiso', 'Identificador único del permiso';
EXEC dbo.sp_comentar_objeto 'permiso', 'codigo', 'Código interno del permiso (ej. OBRA_CREAR)';
EXEC dbo.sp_comentar_objeto 'permiso', 'descripcion', 'Descripción de la acción que autoriza';

EXEC dbo.sp_comentar_objeto 'rol_permiso', NULL, 'Tabla intermedia que asigna permisos a roles (N:M)';
EXEC dbo.sp_comentar_objeto 'rol_permiso', 'id_rol', 'Rol al que se asigna el permiso';
EXEC dbo.sp_comentar_objeto 'rol_permiso', 'id_permiso', 'Permiso asignado al rol';

EXEC dbo.sp_comentar_objeto 'persona', NULL, 'Supertipo: datos comunes de toda persona (usuarios, artistas, curadores y clientes)';
EXEC dbo.sp_comentar_objeto 'persona', 'id_persona', 'Identificador único de la persona (supertipo)';
EXEC dbo.sp_comentar_objeto 'persona', 'id_ciudad', 'Ciudad de residencia de la persona';
EXEC dbo.sp_comentar_objeto 'persona', 'pnombre', 'Primer nombre de la persona';
EXEC dbo.sp_comentar_objeto 'persona', 'snombre', 'Segundo nombre de la persona (opcional)';
EXEC dbo.sp_comentar_objeto 'persona', 'papellido', 'Primer apellido de la persona';
EXEC dbo.sp_comentar_objeto 'persona', 'sapellido', 'Segundo apellido de la persona (opcional)';
EXEC dbo.sp_comentar_objeto 'persona', 'identificacion', 'Número de identidad o pasaporte';
EXEC dbo.sp_comentar_objeto 'persona', 'fecha_nacimiento', 'Fecha de nacimiento';
EXEC dbo.sp_comentar_objeto 'persona', 'telefono', 'Teléfono de contacto';
EXEC dbo.sp_comentar_objeto 'persona', 'direccion', 'Dirección de domicilio';
EXEC dbo.sp_comentar_objeto 'persona', 'fecha_creacion', 'Fecha y hora de creación del registro';

EXEC dbo.sp_comentar_objeto 'usuario', NULL, 'Subtipo de persona: cuenta de acceso a la plataforma';
EXEC dbo.sp_comentar_objeto 'usuario', 'id_persona', 'PK y FK hacia persona (subtipo de persona)';
EXEC dbo.sp_comentar_objeto 'usuario', 'id_rol', 'Rol asignado al usuario';
EXEC dbo.sp_comentar_objeto 'usuario', 'correo', 'Correo electrónico (se usa para iniciar sesión)';
EXEC dbo.sp_comentar_objeto 'usuario', 'contrasena_hash', 'Contraseña cifrada (hash)';
EXEC dbo.sp_comentar_objeto 'usuario', 'fecha_registro', 'Fecha y hora de registro en la plataforma';
EXEC dbo.sp_comentar_objeto 'usuario', 'activo', 'Indica si la cuenta está activa (1=sí, 0=no)';

EXEC dbo.sp_comentar_objeto 'bitacora_acceso', NULL, 'Registro de accesos y acciones de los usuarios';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'id_bitacora', 'Identificador único del registro de bitácora';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'id_usuario', 'Usuario que realizó la acción';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'fecha_hora', 'Fecha y hora de la acción';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'ip_origen', 'Dirección IP de origen (IPv4 o IPv6)';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'accion', 'Acción realizada (LOGIN, LOGOUT, etc.)';
EXEC dbo.sp_comentar_objeto 'bitacora_acceso', 'exitoso', 'Indica si la acción fue exitosa (1=sí, 0=no)';

EXEC dbo.sp_comentar_objeto 'artista', NULL, 'Subtipo de persona: artistas autores de las obras';
EXEC dbo.sp_comentar_objeto 'artista', 'id_persona', 'PK y FK hacia persona (subtipo de persona)';
EXEC dbo.sp_comentar_objeto 'artista', 'id_pais', 'País de nacionalidad del artista';
EXEC dbo.sp_comentar_objeto 'artista', 'nombre_artistico', 'Nombre artístico del autor';
EXEC dbo.sp_comentar_objeto 'artista', 'fecha_fallecimiento', 'Fecha de fallecimiento (NULL si vive)';
EXEC dbo.sp_comentar_objeto 'artista', 'biografia', 'Reseña biográfica del artista';
EXEC dbo.sp_comentar_objeto 'artista', 'sitio_web', 'Sitio web oficial o portafolio';

EXEC dbo.sp_comentar_objeto 'movimiento_artistico', NULL, 'Catálogo de movimientos artísticos';
EXEC dbo.sp_comentar_objeto 'movimiento_artistico', 'id_movimiento', 'Identificador único del movimiento artístico';
EXEC dbo.sp_comentar_objeto 'movimiento_artistico', 'nombre', 'Nombre del movimiento (Impresionismo, Cubismo)';
EXEC dbo.sp_comentar_objeto 'movimiento_artistico', 'descripcion', 'Descripción del movimiento';
EXEC dbo.sp_comentar_objeto 'movimiento_artistico', 'anio_inicio', 'Año aproximado de inicio';
EXEC dbo.sp_comentar_objeto 'movimiento_artistico', 'anio_fin', 'Año aproximado de fin';

EXEC dbo.sp_comentar_objeto 'tecnica', NULL, 'Catálogo de técnicas artísticas';
EXEC dbo.sp_comentar_objeto 'tecnica', 'id_tecnica', 'Identificador único de la técnica';
EXEC dbo.sp_comentar_objeto 'tecnica', 'nombre', 'Nombre de la técnica (óleo, acuarela, grabado)';
EXEC dbo.sp_comentar_objeto 'tecnica', 'descripcion', 'Descripción de la técnica';

EXEC dbo.sp_comentar_objeto 'categoria_obra', NULL, 'Catálogo de categorías de obras';
EXEC dbo.sp_comentar_objeto 'categoria_obra', 'id_categoria', 'Identificador único de la categoría';
EXEC dbo.sp_comentar_objeto 'categoria_obra', 'nombre', 'Nombre de la categoría (pintura, escultura, fotografía)';
EXEC dbo.sp_comentar_objeto 'categoria_obra', 'descripcion', 'Descripción de la categoría';

EXEC dbo.sp_comentar_objeto 'estado_conservacion', NULL, 'Catálogo de estados de conservación de las obras';
EXEC dbo.sp_comentar_objeto 'estado_conservacion', 'id_estado_conservacion', 'Identificador único del estado de conservación';
EXEC dbo.sp_comentar_objeto 'estado_conservacion', 'nombre', 'Nombre del estado (excelente, bueno, en restauración)';
EXEC dbo.sp_comentar_objeto 'estado_conservacion', 'descripcion', 'Descripción del estado';

EXEC dbo.sp_comentar_objeto 'obra', NULL, 'Obras de arte de la colección';
EXEC dbo.sp_comentar_objeto 'obra', 'id_obra', 'Identificador único de la obra';
EXEC dbo.sp_comentar_objeto 'obra', 'id_categoria', 'Categoría de la obra';
EXEC dbo.sp_comentar_objeto 'obra', 'id_tecnica', 'Técnica utilizada';
EXEC dbo.sp_comentar_objeto 'obra', 'id_movimiento', 'Movimiento artístico al que pertenece';
EXEC dbo.sp_comentar_objeto 'obra', 'id_estado_conservacion', 'Estado de conservación actual';
EXEC dbo.sp_comentar_objeto 'obra', 'id_moneda', 'Moneda del precio (solo si está a la venta)';
EXEC dbo.sp_comentar_objeto 'obra', 'titulo', 'Título de la obra';
EXEC dbo.sp_comentar_objeto 'obra', 'anio_creacion', 'Año de creación';
EXEC dbo.sp_comentar_objeto 'obra', 'descripcion', 'Descripción de la obra';
EXEC dbo.sp_comentar_objeto 'obra', 'alto_cm', 'Alto en centímetros';
EXEC dbo.sp_comentar_objeto 'obra', 'ancho_cm', 'Ancho en centímetros';
EXEC dbo.sp_comentar_objeto 'obra', 'profundidad_cm', 'Profundidad en centímetros (esculturas)';
EXEC dbo.sp_comentar_objeto 'obra', 'en_venta', 'Indica si la obra está a la venta (1=sí, 0=no)';
EXEC dbo.sp_comentar_objeto 'obra', 'precio', 'Precio de venta';
EXEC dbo.sp_comentar_objeto 'obra', 'fecha_ingreso', 'Fecha de ingreso a la colección';
EXEC dbo.sp_comentar_objeto 'obra', 'activa', 'Indica si la obra está visible (1=sí, 0=no)';

EXEC dbo.sp_comentar_objeto 'obra_artista', NULL, 'Relación N:M entre obras y artistas (obras colaborativas)';
EXEC dbo.sp_comentar_objeto 'obra_artista', 'id_obra', 'Obra';
EXEC dbo.sp_comentar_objeto 'obra_artista', 'id_artista', 'Artista participante';
EXEC dbo.sp_comentar_objeto 'obra_artista', 'rol_artista', 'Rol del artista en la obra (Autor, Coautor)';

EXEC dbo.sp_comentar_objeto 'obra_multimedia', NULL, 'Imágenes, videos, audios y modelos 3D de cada obra';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'id_multimedia', 'Identificador único del archivo multimedia';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'id_obra', 'Obra a la que pertenece el archivo';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'tipo', 'Tipo de archivo multimedia';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'url', 'Ubicación (URL) del archivo';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'descripcion', 'Descripción o pie de imagen';
EXEC dbo.sp_comentar_objeto 'obra_multimedia', 'es_principal', 'Indica si es el archivo principal de la obra';

EXEC dbo.sp_comentar_objeto 'historial_conservacion', NULL, 'Historial de revisiones y restauraciones de cada obra';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'id_historial', 'Identificador único del registro de conservación';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'id_obra', 'Obra evaluada';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'id_estado_conservacion', 'Estado determinado en la revisión';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'fecha', 'Fecha de la revisión o restauración';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'responsable', 'Persona que realizó la revisión';
EXEC dbo.sp_comentar_objeto 'historial_conservacion', 'observaciones', 'Observaciones o trabajos realizados';

EXEC dbo.sp_comentar_objeto 'sala_virtual', NULL, 'Salas virtuales donde se montan las exposiciones';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'id_sala', 'Identificador único de la sala';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'nombre', 'Nombre de la sala virtual';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'descripcion', 'Descripción de la sala';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'capacidad_visitantes', 'Máximo de visitantes simultáneos';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'url_entorno_3d', 'URL del entorno 3D de la sala';
EXEC dbo.sp_comentar_objeto 'sala_virtual', 'activa', 'Indica si la sala está disponible';

EXEC dbo.sp_comentar_objeto 'curador', NULL, 'Subtipo de persona: curadores responsables de las exposiciones';
EXEC dbo.sp_comentar_objeto 'curador', 'id_persona', 'PK y FK hacia persona (subtipo de persona)';
EXEC dbo.sp_comentar_objeto 'curador', 'especialidad', 'Área de especialidad del curador';
EXEC dbo.sp_comentar_objeto 'curador', 'biografia', 'Reseña profesional del curador';

EXEC dbo.sp_comentar_objeto 'exposicion', NULL, 'Exposiciones temporales y permanentes';
EXEC dbo.sp_comentar_objeto 'exposicion', 'id_exposicion', 'Identificador único de la exposición';
EXEC dbo.sp_comentar_objeto 'exposicion', 'id_sala', 'Sala virtual donde se presenta';
EXEC dbo.sp_comentar_objeto 'exposicion', 'titulo', 'Título de la exposición';
EXEC dbo.sp_comentar_objeto 'exposicion', 'descripcion', 'Descripción o concepto de la exposición';
EXEC dbo.sp_comentar_objeto 'exposicion', 'fecha_inicio', 'Fecha de apertura';
EXEC dbo.sp_comentar_objeto 'exposicion', 'fecha_fin', 'Fecha de cierre (NULL si es permanente)';
EXEC dbo.sp_comentar_objeto 'exposicion', 'es_permanente', 'Indica si la exposición es permanente';
EXEC dbo.sp_comentar_objeto 'exposicion', 'estado', 'Estado actual de la exposición';

EXEC dbo.sp_comentar_objeto 'exposicion_curador', NULL, 'Relación N:M entre exposiciones y curadores';
EXEC dbo.sp_comentar_objeto 'exposicion_curador', 'id_exposicion', 'Exposición';
EXEC dbo.sp_comentar_objeto 'exposicion_curador', 'id_curador', 'Curador asignado';

EXEC dbo.sp_comentar_objeto 'exposicion_obra', NULL, 'Relación N:M entre exposiciones y obras exhibidas';
EXEC dbo.sp_comentar_objeto 'exposicion_obra', 'id_exposicion', 'Exposición';
EXEC dbo.sp_comentar_objeto 'exposicion_obra', 'id_obra', 'Obra exhibida';
EXEC dbo.sp_comentar_objeto 'exposicion_obra', 'orden_visualizacion', 'Orden en que se muestra la obra';
EXEC dbo.sp_comentar_objeto 'exposicion_obra', 'posicion_en_sala', 'Ubicación de la obra dentro de la sala (ej. Pared norte)';

EXEC dbo.sp_comentar_objeto 'recorrido_virtual', NULL, 'Recorridos guiados dentro de una exposición';
EXEC dbo.sp_comentar_objeto 'recorrido_virtual', 'id_recorrido', 'Identificador único del recorrido';
EXEC dbo.sp_comentar_objeto 'recorrido_virtual', 'id_exposicion', 'Exposición que recorre';
EXEC dbo.sp_comentar_objeto 'recorrido_virtual', 'nombre', 'Nombre del recorrido guiado';
EXEC dbo.sp_comentar_objeto 'recorrido_virtual', 'descripcion', 'Descripción del recorrido';
EXEC dbo.sp_comentar_objeto 'recorrido_virtual', 'duracion_estimada_min', 'Duración estimada en minutos';

EXEC dbo.sp_comentar_objeto 'recorrido_parada', NULL, 'Paradas (obras) de cada recorrido guiado';
EXEC dbo.sp_comentar_objeto 'recorrido_parada', 'id_parada', 'Identificador único de la parada';
EXEC dbo.sp_comentar_objeto 'recorrido_parada', 'id_recorrido', 'Recorrido al que pertenece';
EXEC dbo.sp_comentar_objeto 'recorrido_parada', 'id_obra', 'Obra que se visita en la parada';
EXEC dbo.sp_comentar_objeto 'recorrido_parada', 'orden', 'Número de orden de la parada';
EXEC dbo.sp_comentar_objeto 'recorrido_parada', 'narracion', 'Texto o guion de la narración de la parada';

EXEC dbo.sp_comentar_objeto 'tipo_evento', NULL, 'Catálogo de tipos de evento';
EXEC dbo.sp_comentar_objeto 'tipo_evento', 'id_tipo_evento', 'Identificador único del tipo de evento';
EXEC dbo.sp_comentar_objeto 'tipo_evento', 'nombre', 'Nombre del tipo (inauguración, taller, conferencia)';
EXEC dbo.sp_comentar_objeto 'tipo_evento', 'descripcion', 'Descripción del tipo de evento';

EXEC dbo.sp_comentar_objeto 'evento', NULL, 'Eventos virtuales del museo';
EXEC dbo.sp_comentar_objeto 'evento', 'id_evento', 'Identificador único del evento';
EXEC dbo.sp_comentar_objeto 'evento', 'id_tipo_evento', 'Tipo de evento';
EXEC dbo.sp_comentar_objeto 'evento', 'id_exposicion', 'Exposición asociada (opcional)';
EXEC dbo.sp_comentar_objeto 'evento', 'titulo', 'Título del evento';
EXEC dbo.sp_comentar_objeto 'evento', 'descripcion', 'Descripción del evento';
EXEC dbo.sp_comentar_objeto 'evento', 'fecha_hora_inicio', 'Fecha y hora de inicio';
EXEC dbo.sp_comentar_objeto 'evento', 'fecha_hora_fin', 'Fecha y hora de finalización';
EXEC dbo.sp_comentar_objeto 'evento', 'cupo_maximo', 'Cupo máximo de asistentes';
EXEC dbo.sp_comentar_objeto 'evento', 'enlace_transmision', 'Enlace de transmisión en línea';
EXEC dbo.sp_comentar_objeto 'evento', 'estado', 'Estado del evento';

EXEC dbo.sp_comentar_objeto 'tipo_entrada', NULL, 'Catálogo de tipos de entrada y su precio';
EXEC dbo.sp_comentar_objeto 'tipo_entrada', 'id_tipo_entrada', 'Identificador único del tipo de entrada';
EXEC dbo.sp_comentar_objeto 'tipo_entrada', 'id_moneda', 'Moneda del precio';
EXEC dbo.sp_comentar_objeto 'tipo_entrada', 'nombre', 'Nombre del tipo (general, estudiante, VIP)';
EXEC dbo.sp_comentar_objeto 'tipo_entrada', 'descripcion', 'Descripción del beneficio';
EXEC dbo.sp_comentar_objeto 'tipo_entrada', 'precio', 'Precio de la entrada (0 = gratuita)';

EXEC dbo.sp_comentar_objeto 'entrada', NULL, 'Entradas adquiridas por los visitantes';
EXEC dbo.sp_comentar_objeto 'entrada', 'id_entrada', 'Identificador único de la entrada';
EXEC dbo.sp_comentar_objeto 'entrada', 'id_tipo_entrada', 'Tipo de entrada adquirida';
EXEC dbo.sp_comentar_objeto 'entrada', 'id_usuario', 'Usuario que adquiere la entrada';
EXEC dbo.sp_comentar_objeto 'entrada', 'id_exposicion', 'Exposición a la que da acceso';
EXEC dbo.sp_comentar_objeto 'entrada', 'id_evento', 'Evento específico (opcional)';
EXEC dbo.sp_comentar_objeto 'entrada', 'codigo_qr', 'Código único de validación de la entrada';
EXEC dbo.sp_comentar_objeto 'entrada', 'fecha_compra', 'Fecha y hora de compra';
EXEC dbo.sp_comentar_objeto 'entrada', 'fecha_visita', 'Fecha para la que es válida';
EXEC dbo.sp_comentar_objeto 'entrada', 'usada', 'Indica si ya fue utilizada';

EXEC dbo.sp_comentar_objeto 'cliente', NULL, 'Subtipo de persona: clientes compradores de obras';
EXEC dbo.sp_comentar_objeto 'cliente', 'id_persona', 'PK y FK hacia persona (subtipo de persona)';
EXEC dbo.sp_comentar_objeto 'cliente', 'rtn', 'RTN para facturación';
EXEC dbo.sp_comentar_objeto 'cliente', 'direccion_envio', 'Dirección de envío de las obras compradas';
EXEC dbo.sp_comentar_objeto 'cliente', 'fecha_alta', 'Fecha de alta como cliente';

EXEC dbo.sp_comentar_objeto 'estado_orden', NULL, 'Catálogo de estados de una orden de compra';
EXEC dbo.sp_comentar_objeto 'estado_orden', 'id_estado_orden', 'Identificador único del estado de orden';
EXEC dbo.sp_comentar_objeto 'estado_orden', 'nombre', 'Nombre del estado (pendiente, pagada, enviada, cancelada)';
EXEC dbo.sp_comentar_objeto 'estado_orden', 'descripcion', 'Descripción del estado';

EXEC dbo.sp_comentar_objeto 'orden_compra', NULL, 'Órdenes de compra de obras (encabezado)';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'id_orden', 'Identificador único de la orden';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'id_cliente', 'Cliente que realiza la compra';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'id_estado_orden', 'Estado actual de la orden';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'id_moneda', 'Moneda de la transacción';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'fecha_orden', 'Fecha y hora de la orden';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'subtotal', 'Suma de los detalles sin impuesto';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'impuesto', 'Impuesto aplicado';
EXEC dbo.sp_comentar_objeto 'orden_compra', 'total', 'Total a pagar';

EXEC dbo.sp_comentar_objeto 'detalle_orden', NULL, 'Detalle de obras incluidas en cada orden';
EXEC dbo.sp_comentar_objeto 'detalle_orden', 'id_detalle', 'Identificador único del detalle';
EXEC dbo.sp_comentar_objeto 'detalle_orden', 'id_orden', 'Orden a la que pertenece';
EXEC dbo.sp_comentar_objeto 'detalle_orden', 'id_obra', 'Obra comprada';
EXEC dbo.sp_comentar_objeto 'detalle_orden', 'cantidad', 'Cantidad (1 para obras únicas)';
EXEC dbo.sp_comentar_objeto 'detalle_orden', 'precio_unitario', 'Precio de la obra al momento de la compra';

EXEC dbo.sp_comentar_objeto 'pago', NULL, 'Pagos realizados por las órdenes de compra';
EXEC dbo.sp_comentar_objeto 'pago', 'id_pago', 'Identificador único del pago';
EXEC dbo.sp_comentar_objeto 'pago', 'id_orden', 'Orden que se paga';
EXEC dbo.sp_comentar_objeto 'pago', 'id_metodo_pago', 'Método de pago utilizado';
EXEC dbo.sp_comentar_objeto 'pago', 'monto', 'Monto pagado';
EXEC dbo.sp_comentar_objeto 'pago', 'fecha_pago', 'Fecha y hora del pago';
EXEC dbo.sp_comentar_objeto 'pago', 'referencia', 'Número de referencia o transacción';
EXEC dbo.sp_comentar_objeto 'pago', 'estado', 'Estado del pago';

EXEC dbo.sp_comentar_objeto 'favorito', NULL, 'Obras favoritas de cada usuario (N:M)';
EXEC dbo.sp_comentar_objeto 'favorito', 'id_usuario', 'Usuario que marca la obra';
EXEC dbo.sp_comentar_objeto 'favorito', 'id_obra', 'Obra marcada como favorita';
EXEC dbo.sp_comentar_objeto 'favorito', 'fecha_agregado', 'Fecha y hora en que se agregó';

EXEC dbo.sp_comentar_objeto 'valoracion', NULL, 'Valoraciones y comentarios de los usuarios sobre las obras';
EXEC dbo.sp_comentar_objeto 'valoracion', 'id_valoracion', 'Identificador único de la valoración';
EXEC dbo.sp_comentar_objeto 'valoracion', 'id_usuario', 'Usuario que valora';
EXEC dbo.sp_comentar_objeto 'valoracion', 'id_obra', 'Obra valorada';
EXEC dbo.sp_comentar_objeto 'valoracion', 'puntuacion', 'Puntuación de 1 a 5';
EXEC dbo.sp_comentar_objeto 'valoracion', 'comentario', 'Comentario del usuario';
EXEC dbo.sp_comentar_objeto 'valoracion', 'fecha', 'Fecha y hora de la valoración';

DROP PROCEDURE dbo.sp_comentar_objeto;
GO

-- ============================================================================
-- 3. VISTAS DEL SISTEMA (10 VISTAS REQUERIDAS)
-- ============================================================================

-- Vista 1: Catálogo completo de obras con artista, categoría, técnica y movimiento
CREATE VIEW dbo.vw_catalogo_obras AS
SELECT 
    o.id_obra,
    o.titulo,
    o.anio_creacion,
    a.nombre_artistico AS artista,
    c.nombre AS categoria,
    t.nombre AS tecnica,
    m.nombre AS movimiento,
    ec.nombre AS estado_conservacion,
    o.en_venta,
    o.precio,
    mon.codigo AS moneda
FROM dbo.obra o
INNER JOIN dbo.categoria_obra c ON o.id_categoria = c.id_categoria
INNER JOIN dbo.tecnica t ON o.id_tecnica = t.id_tecnica
LEFT JOIN dbo.movimiento_artistico m ON o.id_movimiento = m.id_movimiento
INNER JOIN dbo.estado_conservacion ec ON o.id_estado_conservacion = ec.id_estado_conservacion
LEFT JOIN dbo.moneda mon ON o.id_moneda = mon.id_moneda
LEFT JOIN dbo.obra_artista oa ON o.id_obra = oa.id_obra AND oa.rol_artista = 'Autor'
LEFT JOIN dbo.artista a ON oa.id_artista = a.id_persona
WHERE o.activa = 1;
GO

-- Vista 2: Obras disponibles para la venta
CREATE VIEW dbo.vw_obras_en_venta AS
SELECT 
    o.id_obra,
    o.titulo,
    a.nombre_artistico AS artista,
    c.nombre AS categoria,
    o.precio,
    mon.simbolo + ' ' + CAST(o.precio AS VARCHAR(20)) + ' ' + mon.codigo AS precio_formateado
FROM dbo.obra o
INNER JOIN dbo.categoria_obra c ON o.id_categoria = c.id_categoria
INNER JOIN dbo.moneda mon ON o.id_moneda = mon.id_moneda
LEFT JOIN dbo.obra_artista oa ON o.id_obra = oa.id_obra
LEFT JOIN dbo.artista a ON oa.id_artista = a.id_persona
WHERE o.en_venta = 1 AND o.activa = 1;
GO

-- Vista 3: Exposiciones activas y salas virtuales asignadas
CREATE VIEW dbo.vw_exposiciones_activas AS
SELECT 
    e.id_exposicion,
    e.titulo AS exposicion,
    s.nombre AS sala_virtual,
    s.capacidad_visitantes,
    e.fecha_inicio,
    e.fecha_fin,
    e.es_permanente,
    COUNT(eo.id_obra) AS total_obras_exhibidas
FROM dbo.exposicion e
INNER JOIN dbo.sala_virtual s ON e.id_sala = s.id_sala
LEFT JOIN dbo.exposicion_obra eo ON e.id_exposicion = eo.id_exposicion
WHERE e.estado = 'activa'
GROUP BY e.id_exposicion, e.titulo, s.nombre, s.capacidad_visitantes, e.fecha_inicio, e.fecha_fin, e.es_permanente;
GO

-- Vista 4: Perfil completo de usuarios y roles
CREATE VIEW dbo.vw_usuarios_roles AS
SELECT 
    u.id_persona,
    p.pnombre + ' ' + p.papellido AS nombre_completo,
    p.identificacion,
    u.correo,
    r.nombre AS rol,
    ciu.nombre AS ciudad,
    pa.nombre AS pais,
    u.fecha_registro,
    u.activo
FROM dbo.usuario u
INNER JOIN dbo.persona p ON u.id_persona = p.id_persona
INNER JOIN dbo.rol r ON u.id_rol = r.id_rol
LEFT JOIN dbo.ciudad ciu ON p.id_ciudad = ciu.id_ciudad
LEFT JOIN dbo.pais pa ON ciu.id_pais = pa.id_pais;
GO

-- Vista 5: Ventas y órdenes de compra con detalle de cliente
CREATE VIEW dbo.vw_resumen_ordenes_compra AS
SELECT 
    oc.id_orden,
    oc.fecha_orden,
    p.pnombre + ' ' + p.papellido AS cliente,
    c.rtn,
    eo.nombre AS estado_orden,
    mon.codigo AS moneda,
    oc.subtotal,
    oc.impuesto,
    oc.total
FROM dbo.orden_compra oc
INNER JOIN dbo.cliente c ON oc.id_cliente = c.id_persona
INNER JOIN dbo.persona p ON c.id_persona = p.id_persona
INNER JOIN dbo.estado_orden eo ON oc.id_estado_orden = eo.id_estado_orden
INNER JOIN dbo.moneda mon ON oc.id_moneda = mon.id_moneda;
GO

-- Vista 6: Ranking de obras mejor valoradas por los visitantes
CREATE VIEW dbo.vw_ranking_valoraciones_obras AS
SELECT 
    o.id_obra,
    o.titulo,
    COUNT(v.id_valoracion) AS cantidad_resenas,
    CAST(AVG(CAST(v.puntuacion AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS promedio_puntuacion
FROM dbo.obra o
INNER JOIN dbo.valoracion v ON o.id_obra = v.id_obra
GROUP BY o.id_obra, o.titulo;
GO

-- Vista 7: Control de entradas vendidas por exposición
CREATE VIEW dbo.vw_entradas_por_exposicion AS
SELECT 
    ex.id_exposicion,
    ex.titulo AS exposicion,
    te.nombre AS tipo_entrada,
    COUNT(en.id_entrada) AS total_entradas,
    SUM(CASE WHEN en.usada = 1 THEN 1 ELSE 0 END) AS entradas_utilizadas,
    SUM(te.precio) AS recaudacion_estimada
FROM dbo.entrada en
INNER JOIN dbo.exposicion ex ON en.id_exposicion = ex.id_exposicion
INNER JOIN dbo.tipo_entrada te ON en.id_tipo_entrada = te.id_tipo_entrada
GROUP BY ex.id_exposicion, ex.titulo, te.nombre;
GO

-- Vista 8: Itinerario de paradas de los recorridos virtuales
CREATE VIEW dbo.vw_itinerario_recorridos AS
SELECT 
    rv.id_recorrido,
    rv.nombre AS recorrido,
    ex.titulo AS exposicion,
    rp.orden AS numero_parada,
    o.titulo AS obra_parada,
    rp.narracion
FROM dbo.recorrido_virtual rv
INNER JOIN dbo.exposicion ex ON rv.id_exposicion = ex.id_exposicion
INNER JOIN dbo.recorrido_parada rp ON rv.id_recorrido = rp.id_recorrido
INNER JOIN dbo.obra o ON rp.id_obra = o.id_obra;
GO

-- Vista 9: Historial de conservación y restauración de obras
CREATE VIEW dbo.vw_historial_conservacion_obras AS
SELECT 
    hc.id_historial,
    o.titulo AS obra,
    ec.nombre AS estado_registrado,
    hc.fecha AS fecha_revision,
    hc.responsable,
    hc.observaciones
FROM dbo.historial_conservacion hc
INNER JOIN dbo.obra o ON hc.id_obra = o.id_obra
INNER JOIN dbo.estado_conservacion ec ON hc.id_estado_conservacion = ec.id_estado_conservacion;
GO

-- Vista 10: Auditoría de accesos al sistema
CREATE VIEW dbo.vw_auditoria_accesos AS
SELECT 
    ba.id_bitacora,
    ba.fecha_hora,
    u.correo,
    p.pnombre + ' ' + p.papellido AS usuario,
    ba.ip_origen,
    ba.accion,
    ba.exitoso
FROM dbo.bitacora_acceso ba
INNER JOIN dbo.usuario u ON ba.id_usuario = u.id_persona
INNER JOIN dbo.persona p ON u.id_persona = p.id_persona;
GO

-- ============================================================================
-- 4. CARGA MASIVA DE DATOS DE PRUEBA (CATÁLOGOS >= 15, TRANSACCIONALES >= 30)
-- ============================================================================
SET NOCOUNT ON;

-- 4.1. Catálogo: pais (15 registros)
INSERT INTO dbo.pais (nombre, codigo_iso) VALUES
('Honduras', 'HN'), ('Guatemala', 'GT'), ('El Salvador', 'SV'), ('Nicaragua', 'NI'), ('Costa Rica', 'CR'),
('Panamá', 'PA'), ('México', 'MX'), ('Estados Unidos', 'US'), ('España', 'ES'), ('Francia', 'FR'),
('Italia', 'IT'), ('Alemania', 'DE'), ('Reino Unido', 'GB'), ('Japón', 'JP'), ('Argentina', 'AR');

-- 4.2. Catálogo: ciudad (15 registros)
INSERT INTO dbo.ciudad (id_pais, nombre) VALUES
(1, 'Tegucigalpa'), (1, 'San Pedro Sula'), (1, 'Comayagua'), (2, 'Ciudad de Guatemala'), (3, 'San Salvador'),
(4, 'Managua'), (5, 'San José'), (6, 'Ciudad de Panamá'), (7, 'Ciudad de México'), (8, 'Nueva York'),
(9, 'Madrid'), (10, 'París'), (11, 'Florencia'), (12, 'Berlín'), (15, 'Buenos Aires');

-- 4.3. Catálogo: moneda (15 registros)
INSERT INTO dbo.moneda (codigo, nombre, simbolo) VALUES
('HNL', 'Lempira Hondureño', 'L'), ('USD', 'Dólar Estadounidense', '$'), ('EUR', 'Euro', '€'),
('GTQ', 'Quetzal Guatemalteco', 'Q'), ('CRC', 'Colón Costarricense', '₡'), ('NIO', 'Córdoba Nicaragüense', 'C$'),
('MXN', 'Peso Mexicano', '$'), ('GBP', 'Libra Esterlina', '£'), ('JPY', 'Yen Japonés', '¥'),
('ARS', 'Peso Argentino', '$'), ('CAD', 'Dólar Canadiense', 'C$'), ('CHF', 'Franco Suizo', 'CHF'),
('BRL', 'Real Brasileño', 'R$'), ('COP', 'Peso Colombiano', '$'), ('PEN', 'Sol Peruano', 'S/');

-- 4.4. Catálogo: metodo_pago (15 registros)
INSERT INTO dbo.metodo_pago (nombre, descripcion, activo) VALUES
('Tarjeta de Crédito Visa', 'Pago con tarjeta Visa nacional o internacional', 1),
('Tarjeta de Crédito Mastercard', 'Pago con tarjeta Mastercard', 1),
('Tarjeta de Débito', 'Débito directo a cuenta bancaria', 1),
('Transferencia ACH', 'Transferencia interbancaria local', 1),
('Transferencia Internacional SWIFT', 'Transferencia bancaria internacional', 1),
('PayPal', 'Pasarela de pago digital PayPal', 1),
('Apple Pay', 'Pago móvil Apple Pay', 1),
('Google Pay', 'Pago móvil Google Pay', 1),
('Depósito Bancario', 'Depósito directo en ventanilla', 1),
('Billetera Tigo Money', 'Pago mediante billetera electrónica local', 1),
('Billetera Tengo', 'Pago mediante red Tengo', 1),
('Cheque Certificado', 'Cheque de caja certificado', 1),
('Criptomoneda USDC', 'Pago con stablecoin USDC', 1),
('Tarjeta American Express', 'Pago con tarjeta Amex', 1),
('Efectivo en Taquilla Física', 'Pago presencial en sede asociada', 0);

-- 4.5. Catálogo: rol (15 registros)
INSERT INTO dbo.rol (nombre, descripcion) VALUES
('Administrador', 'Control total del sistema'), ('Curador Jefe', 'Dirección de exposiciones y colecciones'),
('Curador Asociado', 'Gestión de salas y montajes'), ('Restaurador', 'Registro de conservación de obras'),
('Visitante Registrado', 'Acceso a recorridos y compras'), ('Visitante VIP', 'Acceso a eventos exclusivos'),
('Artista Verificado', 'Gestión de portafolio propio'), ('Auditor', 'Consulta de bitácoras y reportes'),
('Gestor de Tienda', 'Administración de órdenes y ventas'), ('Coordinador de Eventos', 'Programación de talleres y charlas'),
('Guía Virtual', 'Creación de recorridos narrados'), ('Soporte Técnico', 'Atención a usuarios'),
('Investigador', 'Acceso a fichas técnicas completas'), ('Prensa', 'Acceso a material promocional'),
('Invitado Especial', 'Acceso temporal de cortesía');

-- 4.6. Catálogo: permiso (15 registros)
INSERT INTO dbo.permiso (codigo, descripcion) VALUES
('OBRA_CREAR', 'Registrar nuevas obras'), ('OBRA_EDITAR', 'Modificar fichas de obras'),
('OBRA_ELIMINAR', 'Dar de baja obras'), ('EXPO_CREAR', 'Crear exposiciones'),
('EXPO_PUBLICAR', 'Activar exposiciones en salas'), ('USUARIO_GESTION', 'Administrar cuentas de usuario'),
('ROL_ASIGNAR', 'Modificar roles y permisos'), ('ORDEN_VER', 'Consultar órdenes de compra'),
('ORDEN_ACTUALIZAR', 'Cambiar estado de órdenes'), ('PAGO_VERIFICAR', 'Aprobar o rechazar pagos'),
('CONSERVACION_REG', 'Registrar historial de conservación'), ('EVENTO_CREAR', 'Programar eventos virtuales'),
('RECORRIDO_EDITAR', 'Configurar paradas de recorridos'), ('BITACORA_VER', 'Consultar registros de auditoría'),
('REPORTE_EXPORTAR', 'Descargar reportes del sistema');

-- 4.7. Tabla intermedia: rol_permiso (permisos realistas por rol)
INSERT INTO dbo.rol_permiso (id_rol, id_permiso) VALUES
(1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),(1,8),(1,9),(1,10),(1,11),(1,12),(1,13),(1,14),(1,15),
(2,1),(2,2),(2,4),(2,5),(2,11),(2,12),(2,13),(2,15),
(3,2),(3,4),(3,13),
(4,2),(4,11),
(9,8),(9,9),(9,10),(9,15),
(10,12);

-- 4.8. Catálogo: movimiento_artistico (15 registros)
INSERT INTO dbo.movimiento_artistico (nombre, descripcion, anio_inicio, anio_fin) VALUES
('Renacimiento', 'Movimiento cultural europeo', 1400, 1600),
('Barroco', 'Estilo ornamentado y dramático', 1600, 1750),
('Neoclasicismo', 'Retorno a los valores clásicos', 1750, 1830),
('Romanticismo', 'Énfasis en la emoción y naturaleza', 1800, 1850),
('Realismo', 'Representación objetiva de la vida', 1840, 1880),
('Impresionismo', 'Captura de la luz y el instante', 1860, 1890),
('Postimpresionismo', 'Evolución expresiva del impresionismo', 1886, 1905),
('Modernismo', 'Ruptura con el academicismo tradicional', 1890, 1910),
('Expresionismo', 'Deformación subjetiva de la realidad', 1905, 1925),
('Cubismo', 'Perspectivas múltiples y geometría', 1907, 1914),
('Futurismo', 'Exaltación de la velocidad y tecnología', 1909, 1944),
('Dadaísmo', 'Movimiento antiarte y absurdo', 1916, 1924),
('Surrealismo', 'Exploración del inconsciente y sueños', 1924, 1966),
('Expresionismo Abstracto', 'Arte no figurativo de posguerra', 1943, 1965),
('Arte Contemporáneo', 'Expresiones artísticas actuales', 1970, NULL);

-- 4.9. Catálogo: tecnica (15 registros)
INSERT INTO dbo.tecnica (nombre, descripcion) VALUES
('Óleo sobre lienzo', 'Pigmentos aglutinados con aceites sobre tela'),
('Acrílico', 'Pintura de secado rápido a base de polímeros'),
('Acuarela', 'Pigmentos diluidos en agua sobre papel'),
('Temple', 'Pigmentos mezclados con yema de huevo'),
('Fresco', 'Pintura aplicada sobre yeso húmedo'),
('Grabado en metal', 'Estampación mediante planchas metálicas'),
('Litografía', 'Impresión sobre piedra caliza'),
('Serigrafía', 'Estampación a través de malla tensada'),
('Talla en madera', 'Escultura sustractiva en madera'),
('Fundición en bronce', 'Escultura metálica por moldeado'),
('Talla en mármol', 'Escultura en piedra caliza metamórfica'),
('Fotografía analógica', 'Captura química sobre película'),
('Fotografía digital', 'Captura electrónica de alta resolución'),
('Arte generativo 3D', 'Modelado y renderizado tridimensional'),
('Técnica mixta', 'Combinación de múltiples materiales');

-- 4.10. Catálogo: categoria_obra (15 registros)
INSERT INTO dbo.categoria_obra (nombre, descripcion) VALUES
('Pintura', 'Obras pictóricas bidimensionales'), ('Escultura', 'Obras tridimensionales físicas'),
('Fotografía', 'Obras fotográficas artísticas'), ('Grabado', 'Obra gráfica seriada'),
('Dibujo', 'Obras sobre papel a lápiz, tinta o carboncillo'), ('Arte Digital', 'Creaciones nativas digitales'),
('Instalación Virtual', 'Experiencias espaciales interactivas'), ('Cerámica', 'Piezas artísticas en barro o porcelana'),
('Textil', 'Tapices y arte en fibras'), ('Mosaico', 'Composición con teselas'),
('Collage', 'Ensamblaje de diversos materiales'), ('Arte Cinético', 'Obras con movimiento real o aparente'),
('Miniatura', 'Pintura de formato reducido'), ('Muralismo', 'Obra monumental arquitectónica'),
('Modelado 3D', 'Esculturas digitales navegables');

-- 4.11. Catálogo: estado_conservacion (15 registros)
INSERT INTO dbo.estado_conservacion (nombre, descripcion) VALUES
('Excelente', 'Sin daños visibles ni deterioro'), ('Muy Bueno', 'Desgaste mínimo acorde a su antigüedad'),
('Bueno', 'Estable, requiere monitoreo rutinario'), ('Regular', 'Presenta leves alteraciones superficiales'),
('En Observación', 'Bajo seguimiento preventivo'), ('En Restauración', 'Intervención activa en taller'),
('Requiere Limpieza', 'Acumulación superficial de polvo o barniz oxidado'), ('Frágil', 'Manipulación estrictamente restringida'),
('Estabilizado', 'Tratamiento de emergencia completado'), ('Deterioro Leve', 'Pequeñas fisuras o craquelado'),
('Deterioro Moderado', 'Pérdida parcial de capa pictórica'), ('Digitalizado', 'Respaldo de alta resolución completado'),
('En Cuarentena', 'Aislado por control ambiental'), ('Óptimo para Exhibición', 'Aprobado para sala principal'),
('Baja Temporal', 'Retirado de exhibición por mantenimiento');

-- 4.12. Catálogo: sala_virtual (15 registros)
INSERT INTO dbo.sala_virtual (nombre, descripcion, capacidad_visitantes, url_entorno_3d, activa) VALUES
('Sala Maya y Mesoamérica', 'Galería de arte prehispánico y contemporáneo', 200, 'https://museo.hn/3d/sala-01', 1),
('Sala Renacimiento Europeo', 'Clásicos europeos en alta definición', 150, 'https://museo.hn/3d/sala-02', 1),
('Sala Impresionismo y Luz', 'Galería panorámica con iluminación dinámica', 180, 'https://museo.hn/3d/sala-03', 1),
('Pabellón Arte Hondureño', 'Maestros de la plástica nacional', 250, 'https://museo.hn/3d/sala-04', 1),
('Galería Vanguardias Siglo XX', 'Cubismo, surrealismo y abstracción', 160, 'https://museo.hn/3d/sala-05', 1),
('Rotonda de Escultura', 'Espacio circular 360 grados para piezas 3D', 120, 'https://museo.hn/3d/sala-06', 1),
('Sala Fotografía Documental', 'Exhibición de archivo fotográfico', 140, 'https://museo.hn/3d/sala-07', 1),
('Laboratorio Arte Digital', 'Instalaciones inmersivas y generativas', 300, 'https://museo.hn/3d/sala-08', 1),
('Sala Barroco Colonial', 'Arte sacro y colonial latinoamericano', 130, 'https://museo.hn/3d/sala-09', 1),
('Galería de Grabado y Dibujo', 'Obra sobre papel con zoom microscópico', 100, 'https://museo.hn/3d/sala-10', 1),
('Auditorio Virtual Principal', 'Espacio para inauguraciones y conferencias', 500, 'https://museo.hn/3d/sala-11', 1),
('Sala Temporales Norte', 'Exposiciones itinerantes internacionales', 200, 'https://museo.hn/3d/sala-12', 1),
('Sala Temporales Sur', 'Muestras de artistas emergentes', 200, 'https://museo.hn/3d/sala-13', 1),
('Cámara de Conservación', 'Vista interactiva de procesos de restauración', 80, 'https://museo.hn/3d/sala-14', 1),
('Archivo Histórico', 'Documentos y bocetos originales', 90, 'https://museo.hn/3d/sala-15', 1);

-- 4.13. Catálogo: tipo_evento (15 registros)
INSERT INTO dbo.tipo_evento (nombre, descripcion) VALUES
('Inauguración', 'Apertura oficial de exposición'), ('Conferencia Magistral', 'Charla con expertos internacionales'),
('Taller Práctico', 'Sesión interactiva de técnicas artísticas'), ('Visita Guiada en Vivo', 'Recorrido comentado en tiempo real'),
('Mesa Redonda', 'Debate entre curadores y críticos'), ('Encuentro con el Artista', 'Entrevista y preguntas con autores'),
('Seminario de Historia del Arte', 'Ciclo académico especializado'), ('Subasta Benéfica', 'Puja virtual de obras seleccionadas'),
('Concierto de Cámara', 'Presentación musical ambientada en sala'), ('Lanzamiento de Catálogo', 'Presentación editorial digital'),
('Taller Infantil', 'Actividades educativas para niños'), ('Simposio de Restauración', 'Ponencias técnicas de conservación'),
('Proyección Documental', 'Cine arte y biografías'), ('Noche de Museos', 'Jornada extendida con eventos simultáneos'),
('Clausura de Exposición', 'Cierre especial de muestra temporal');

-- 4.14. Catálogo: tipo_entrada (15 registros)
INSERT INTO dbo.tipo_entrada (id_moneda, nombre, descripcion, precio) VALUES
(1, 'General Nacional', 'Acceso general a exposiciones activas', 100.00),
(1, 'Estudiante Nacional', 'Tarifa preferencial con carné', 50.00),
(1, 'Tercera Edad Nacional', 'Acceso con descuento ley', 40.00),
(1, 'Gratuita Domingo', 'Acceso libre dominical', 0.00),
(2, 'General Internacional', 'Acceso estándar visitantes extranjeros', 10.00),
(2, 'Estudiante Internacional', 'Tarifa estudiante extranjero', 5.00),
(2, 'Pase VIP All-Access', 'Incluye eventos y recorridos exclusivos', 25.00),
(1, 'Pase Familiar (4 personas)', 'Acceso grupal familiar', 300.00),
(1, 'Grupo Escolar', 'Tarifa por alumno en grupo', 25.00),
(2, 'Investigador Acreditado', 'Acceso a archivo y fichas técnicas', 15.00),
(1, 'Taller Práctico', 'Entrada con derecho a taller en vivo', 250.00),
(2, 'Conferencia Magistral', 'Acceso a ponencia internacional', 8.00),
(1, 'Noche de Museos', 'Pase especial jornada nocturna', 150.00),
(2, 'Membresía Mensual', 'Acceso ilimitado durante 30 días', 30.00),
(1, 'Cortesía Institucional', 'Pase emitido por invitación', 0.00);

-- 4.15. Catálogo: estado_orden (15 registros)
INSERT INTO dbo.estado_orden (nombre, descripcion) VALUES
('Pendiente de Pago', 'Orden creada esperando confirmación de pago'),
('Pago en Verificación', 'Comprobante recibido en revisión'),
('Pagada', 'Pago aprobado correctamente'),
('En Preparación', 'Embalaje especializado y certificación'),
('Certificado Emitido', 'Certificado de autenticidad generado'),
('Lista para Envío', 'Empacada y asignada a courier'),
('Enviada', 'En tránsito hacia el destino'),
('En Aduana', 'Proceso de revisión aduanera internacional'),
('En Reparto Local', 'En ruta final de entrega'),
('Entregada', 'Recibida conforme por el cliente'),
('Completada', 'Orden cerrada sin incidencias'),
('Cancelada por Cliente', 'Anulada antes del envío'),
('Cancelada por Falta de Pago', 'Expiró el tiempo de pago'),
('Reembolsada', 'Monto devuelto al cliente'),
('En Disputa', 'Revisión por reclamo de transporte');
GO

-- ============================================================================
-- 4.16. CARGA DE 60 PERSONAS CON DATOS REALES (USUARIOS, ARTISTAS, CURADORES, CLIENTES)
-- ============================================================================
INSERT INTO dbo.persona (id_ciudad, pnombre, snombre, papellido, sapellido, identificacion, fecha_nacimiento, telefono, direccion) VALUES
-- 1-15: Visitantes, Clientes y Administradores principales
(1, 'Ana', 'Lucía', 'Reyes', 'Mejía', '0801-1994-01024', '1994-05-14', '9999-0000', 'Colonia Palmira, Calle República de Chile #214, Tegucigalpa'),
(2, 'Carlos', 'Eduardo', 'Pineda', 'Zelaya', '0501-1991-01025', '1991-09-22', '8888-1111', 'Barrio Río de Piedras, 8 Calle 21 Ave SO, San Pedro Sula'),
(1, 'Kenneth', 'Josué', 'Rodríguez', 'Méndez', '0801-1998-04512', '1998-03-11', '9876-5432', 'Colonia Lomas del Guijarro, Bloque C #18, Tegucigalpa'),
(1, 'Javier', 'Alejandro', 'Mendoza', 'Cruz', '0801-1985-00321', '1985-11-03', '9450-1122', 'Colonia Tepeyac, Avenida Juan Lindo #402, Tegucigalpa'),
(3, 'Sofía', 'Valentina', 'Lagos', 'Turcios', '0301-1996-00784', '1996-07-19', '9312-4455', 'Barrio Arriba, 2 Calle NO, Comayagua'),
(1, 'María', 'Fernanda', 'Castillo', 'Ochoa', '0801-1992-08910', '1992-01-27', '9741-2233', 'Residencial El Trapiche, Casa #14, Tegucigalpa'),
(2, 'Diego', 'Andrés', 'Suazo', 'Bueso', '0501-1989-05641', '1989-08-09', '9615-7788', 'Colonia Trejo, 12 Calle 23 Ave, San Pedro Sula'),
(1, 'Valeria', 'Nicole', 'Flores', 'Erazo', '0801-1997-11203', '1997-04-30', '9520-6644', 'Colonia Florencia Norte, Bloque B #7, Tegucigalpa'),
(4, 'Mateo', 'Gabriel', 'Matute', 'Arriaga', '0101-1988-03412', '1988-12-12', '+502 5541-8890', 'Zona 10, 6ta Avenida 14-33, Ciudad de Guatemala'),
(5, 'Isabella', 'Sofía', 'Ordóñez', 'Velásquez', '0801-1995-07452', '1995-06-05', '+503 7788-3344', 'Colonia Escalón, Paseo General Escalón #410, San Salvador'),
(1, 'Sebastián', 'David', 'Aguilar', 'Cáceres', '0801-1993-06120', '1993-02-18', '9834-5511', 'Colonia Humuya, Calle Principal #92, Tegucigalpa'),
(2, 'Camila', 'Alejandra', 'Galindo', 'Molina', '0501-1999-02389', '1999-10-08', '9401-9988', 'Colonia Los Andes, 14 Ave NO, San Pedro Sula'),
(7, 'Luciana', 'Isabel', 'Herrera', 'Solís', '1101-1990-00981', '1990-07-24', '+506 8821-4430', 'Barrio Escalante, Calle 33, San José'),
(9, 'Fernando', 'José', 'Navarro', 'Prieto', '0801-1986-09871', '1986-04-15', '+52 55 4123-8901', 'Colonia Roma Norte, Calle Colima #180, Ciudad de México'),
(11, 'Gabriela', 'María', 'Salgado', 'Montoya', '0801-1991-04129', '1991-11-29', '+34 612 345 678', 'Barrio Salamanca, Calle Velázquez #45, Madrid'),
-- 16-30: Clientes que además son Artistas registrados
(1, 'Miguel', 'Ángel', 'Castillo', 'Varela', '0801-1968-01102', '1968-03-14', '9911-2201', 'Taller La Ronda, Barrio La Ronda, Tegucigalpa'),
(3, 'Rosa', 'Elena', 'Flores', 'Carbajal', '0301-1974-00415', '1974-08-21', '9911-2202', 'Casa del Arte, Plaza Central, Comayagua'),
(1, 'Alejandro', 'José', 'Mejía', 'Pineda', '0801-1979-02218', '1979-05-02', '9911-2203', 'Estudio Valle de Ángeles, Km 22, Francisco Morazán'),
(2, 'Lucía', 'Beatriz', 'Paz', 'Sabillón', '0501-1981-01745', '1981-09-17', '9911-2204', 'Taller Copán Ruinas, Barrio El Centro, Copán'),
(1, 'José', 'Antonio', 'Velásquez', 'Maradiaga', '0601-1966-00210', '1966-02-08', '9911-2205', 'Calle Real, San Antonio de Oriente'),
(1, 'Teresita', 'María', 'Fortín', 'Lardizábal', '0801-1972-00833', '1972-12-01', '9911-2206', 'Colonia Alameda, 4ta Avenida #312, Tegucigalpa'),
(2, 'Ezequiel', NULL, 'Padilla', 'Ayestas', '0501-1970-01902', '1970-06-25', '9911-2207', 'Colonia Universidad, San Pedro Sula'),
(1, 'Benigno', 'Enrique', 'Gómez', 'Cálix', '0801-1975-03344', '1975-04-11', '9911-2208', 'Barrio El Jazmín, Tegucigalpa'),
(1, 'Julio', 'César', 'Visquerra', 'Reyes', '0703-1977-00592', '1977-10-19', '9911-2209', 'Estudio Danlí, El Paraíso'),
(1, 'Dante', NULL, 'Lazzaroni', 'Andino', '0801-1980-04411', '1980-01-30', '9911-2210', 'Colonia Miramontes, Bloque J, Tegucigalpa'),
(9, 'Valentina', 'Lucía', 'Ibarra', 'Morales', '0901-1983-01234', '1983-07-07', '+52 55 3399-1122', 'Coyoacán, Calle Francisco Sosa #78, Ciudad de México'),
(11, 'Mateo', 'Sebastián', 'Alvarado', 'Ruiz', '1101-1986-05678', '1986-05-23', '+34 644 112 233', 'Lavapiés, Calle Argumosa #19, Madrid'),
(12, 'Claire', 'Marie', 'Laurent', 'Dupont', '1201-1984-09012', '1984-11-15', '+33 6 12 34 56 78', 'Montmartre, Rue Lepic #42, París'),
(13, 'Lorenzo', 'Marco', 'Bellini', 'Conti', '1301-1978-03456', '1978-02-28', '+39 340 555 0199', 'Oltrarno, Via Maggio #14, Florencia'),
(15, 'Camila', 'Victoria', 'Sosa', 'Pellegrini', '1501-1987-07890', '1987-09-03', '+54 11 4567-8901', 'San Telmo, Defensa #640, Buenos Aires'),
-- 31-35: Personal operativo del museo (también usuarios)
(1, 'Ricardo', 'Ernesto', 'Bueso', 'Zúñiga', '0801-1988-05120', '1988-04-12', '9801-3344', 'Colonia Kennedy, Sector 2, Tegucigalpa'),
(1, 'Elena', 'Patricia', 'Villeda', 'Sierra', '0801-1990-06230', '1990-08-19', '9801-3345', 'Colonia Rubén Darío, Tegucigalpa'),
(2, 'Andrés', 'Felipe', 'Córdova', 'Molina', '0501-1993-07340', '1993-01-05', '9801-3346', 'Barrio Guamilito, San Pedro Sula'),
(1, 'Daniela', 'Alejandra', 'Matamoros', 'Paz', '0801-1995-08450', '1995-10-22', '9801-3347', 'Colonia Miraflores, Tegucigalpa'),
(1, 'Óscar', 'Armando', 'Gutiérrez', 'Leiva', '0801-1987-09560', '1987-06-14', '9801-3348', 'Residencial Plaza, Tegucigalpa'),
-- 36-45: Otros 10 Artistas
(1, 'Moises', NULL, 'Becerra', 'Osorto', '1701-1971-00112', '1971-03-20', '9700-1001', 'Taller Nacaome, Valle'),
(1, 'César', 'Augusto', 'Rendón', 'Madrid', '0801-1982-02233', '1982-12-08', '9700-1002', 'Barrio Guanacaste, Tegucigalpa'),
(2, 'Ximena', 'Andrea', 'Sabillón', 'Peña', '0501-1990-03344', '1990-05-16', '9700-1003', 'Colonia Moderna, San Pedro Sula'),
(4, 'Esteban', 'Rafael', 'Samayoa', 'Gálvez', '0401-1976-04455', '1976-09-29', '+502 4123-7788', 'Antigua Guatemala, Calle del Arco #12'),
(10, 'Julian', 'Thomas', 'Vance', 'Mercer', '1001-1985-05566', '1985-07-11', '+1 212 555 0144', 'SoHo, Broome Street #88, Nueva York'),
(14, 'Hannah', 'Sophie', 'Weber', 'Keller', '1401-1989-06677', '1989-01-24', '+49 170 555 0188', 'Kreuzberg, Oranienstraße #51, Berlín'),
(1, 'Natalia', 'Verónica', 'Zúniga', 'Midence', '0801-1994-07788', '1994-11-04', '9700-1004', 'Santa Lucía, Francisco Morazán'),
(6, 'Gabriel', 'Ignacio', 'De León', 'Icaza', '0601-1983-08899', '1983-04-02', '+507 6612-9900', 'Casco Antiguo, Ciudad de Panamá'),
(12, 'Luc', 'Henri', 'Moreau', 'Girard', '1201-1979-09900', '1979-08-13', '+33 6 98 76 54 32', 'Le Marais, Rue des Archives #27, París'),
(13, 'Chiara', 'Sofia', 'Rinaldi', 'Ferrari', '1301-1991-01122', '1991-02-19', '+39 347 888 1234', 'Santa Croce, Florencia'),
-- 46-60: 15 Curadores
(1, 'Helena', 'Beatriz', 'Valladares', 'Cálix', '0801-1980-10101', '1980-06-15', '9600-2001', 'Colonia Palmira, Tegucigalpa'),
(1, 'Rodrigo', 'Manuel', 'Cálix', 'Fiallos', '0801-1978-10202', '1978-09-08', '9600-2002', 'Colonia Matamoros, Tegucigalpa'),
(2, 'Paola', 'Cristina', 'Handal', 'Larach', '0501-1984-10303', '1984-03-27', '9600-2003', 'Colonia Bella Vista, San Pedro Sula'),
(1, 'Mauricio', 'René', 'Bennaton', 'Rivera', '0801-1975-10404', '1975-12-10', '9600-2004', 'Lomas del Mayab, Tegucigalpa'),
(3, 'Carolina', 'Inés', 'Suárez', 'Mendoza', '0301-1986-10505', '1986-05-03', '9600-2005', 'Centro Histórico, Comayagua'),
(9, 'Beatriz', 'Eugenia', 'Alarcón', 'Vega', '0901-1982-10606', '1982-07-19', '+52 55 2233-4455', 'Polanco, Ciudad de México'),
(11, 'Álvaro', 'Luis', 'Serrano', 'Ibáñez', '1101-1979-10707', '1979-11-24', '+34 611 223 344', 'Retiro, Madrid'),
(12, 'Amélie', 'Claire', 'Roche', 'Bernard', '1201-1987-10808', '1987-02-14', '+33 6 22 33 44 55', 'Saint-Germain, París'),
(13, 'Matteo', 'Giovanni', 'Rossi', 'Bianchi', '1301-1981-10909', '1981-08-30', '+39 349 111 2233', 'Centro Storico, Florencia'),
(10, 'Eleanor', 'Grace', 'Sterling', 'Hayes', '1001-1983-11010', '1983-04-21', '+1 212 555 0199', 'Upper East Side, Nueva York'),
(1, 'Marcela', 'Sofía', 'Kafie', 'Canahuati', '0801-1989-11111', '1989-10-09', '9600-2006', 'Las Hadas, Tegucigalpa'),
(2, 'Gustavo', 'Adolfo', 'Facussé', 'Andonie', '0501-1985-11212', '1985-01-17', '9600-2007', 'Jardines del Valle, San Pedro Sula'),
(7, 'Adriana', 'Lucía', 'Jiménez', 'Mora', '0701-1990-11313', '1990-07-04', '+506 8700-1122', 'Escazú, San José'),
(15, 'Tomás', 'Ignacio', 'Echeverría', 'Campos', '1501-1984-11414', '1984-12-28', '+54 11 5555-7788', 'Recoleta, Buenos Aires'),
(14, 'Lukas', 'Stefan', 'Hoffmann', 'Becker', '1401-1982-11515', '1982-03-06', '+49 171 555 0122', 'Mitte, Berlín');
GO

-- ============================================================================
-- 4.17. usuario (35 registros con hashes SHA-256 reales)
-- Contraseñas de prueba:
--   admin@lucem.hn       -> Admin123!
--   curador@lucem.hn     -> Curador123!
--   ana.reyes@correo.com -> Visitante123! (y demás usuarios)
-- ============================================================================
INSERT INTO dbo.usuario (id_persona, id_rol, correo, contrasena_hash, activo) VALUES
(1, 5, 'ana.reyes@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(2, 5, 'carlos.pineda@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(3, 1, 'admin@lucem.hn', '3eb3fe66b31e3b4d10fa70b5cad49c7112294af6ae4e476a1c405155d45aa121', 1),
(4, 2, 'curador@lucem.hn', '8ff54e9077d79e70944d7a9147e52905992e4ac1a4f7cb10db81ade3568de301', 1),
(5, 6, 'sofia.lagos@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(6, 5, 'maria.castillo@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(7, 5, 'diego.suazo@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(8, 6, 'valeria.flores@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(9, 5, 'mateo.matute@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(10, 5, 'isabella.ordonez@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(11, 5, 'sebastian.aguilar@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(12, 5, 'camila.galindo@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(13, 6, 'luciana.herrera@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(14, 5, 'fernando.navarro@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(15, 5, 'gabriela.salgado@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(16, 7, 'miguel.castillo@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(17, 7, 'rosa.flores@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(18, 7, 'alejandro.mejia@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(19, 7, 'lucia.paz@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(20, 7, 'jose.velasquez@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(21, 7, 'teresita.fortin@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(22, 7, 'ezequiel.padilla@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(23, 7, 'benigno.gomez@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(24, 7, 'julio.visquerra@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(25, 7, 'dante.lazzaroni@arte.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(26, 7, 'valentina.ibarra@arte.mx', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(27, 7, 'mateo.alvarado@arte.es', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(28, 7, 'claire.laurent@arte.fr', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(29, 7, 'lorenzo.bellini@arte.it', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(30, 7, 'camila.sosa@arte.ar', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(31, 8, 'ricardo.bueso@lucem.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(32, 4, 'elena.villeda@lucem.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(33, 10, 'andres.cordova@lucem.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(34, 9, 'daniela.matamoros@lucem.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1),
(35, 12, 'oscar.gutierrez@lucem.hn', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1);
GO

-- 4.18. bitacora_acceso (35 registros)
DECLARE @b INT = 1;
WHILE @b <= 35
BEGIN
    INSERT INTO dbo.bitacora_acceso (id_usuario, ip_origen, accion, exitoso)
    VALUES (
        @b,
        '192.168.10.' + CAST(@b + 10 AS VARCHAR(5)),
        CASE WHEN @b % 3 = 0 THEN 'LOGIN' WHEN @b % 3 = 1 THEN 'CONSULTA_CATALOGO' ELSE 'VISITA_EXPOSICION' END,
        1
    );
    SET @b = @b + 1;
END;
GO

-- 4.19. artista (30 registros: personas 16 a 45)
INSERT INTO dbo.artista (id_persona, id_pais, nombre_artistico, biografia, sitio_web) VALUES
(16, 1, 'M. Castillo', 'Pintor hondureño reconocido por sus paisajes atmosféricos al óleo y estudios de luz natural.', 'https://lucem.hn/artistas/m-castillo'),
(17, 1, 'R. Flores', 'Acuarelista especializada en escenas costumbristas y mercados tradicionales de Centroamérica.', 'https://lucem.hn/artistas/r-flores'),
(18, 1, 'A. Mejía', 'Escultor en madera de cedro y caoba con obras inspiradas en la flora mesoamericana.', 'https://lucem.hn/artistas/a-mejia'),
(19, 1, 'L. Paz', 'Grabadora contemporánea enfocada en arquitectura maya y nocturnos arqueológicos.', 'https://lucem.hn/artistas/l-paz'),
(20, 1, 'J. A. Velásquez', 'Maestro primitivista hondureño célebre por sus vistas detalladas de pueblos coloniales.', 'https://lucem.hn/artistas/ja-velasquez'),
(21, 1, 'Teresita Fortín', 'Referente de la pintura naíf y costumbrista en la plástica hondureña del siglo XX.', 'https://lucem.hn/artistas/t-fortin'),
(22, 1, 'Ezequiel Padilla', 'Pintor expresionista de intensa paleta cromática y crítica social.', 'https://lucem.hn/artistas/e-padilla'),
(23, 1, 'Benigno Gómez', 'Pintor figurativo de atmósferas poéticas, palomas y figuras serenas.', 'https://lucem.hn/artistas/b-gomez'),
(24, 1, 'Julio Visquerra', 'Artista surrealista y neobarroco de proyección internacional.', 'https://lucem.hn/artistas/j-visquerra'),
(25, 1, 'Dante Lazzaroni', 'Grabador y pintor enfocado en trazos urbanos y texturas expresivas.', 'https://lucem.hn/artistas/d-lazzaroni'),
(26, 7, 'Valentina Ibarra', 'Muralista y artista visual mexicana enfocada en pigmentos minerales y textil.', 'https://lucem.hn/artistas/v-ibarra'),
(27, 9, 'Mateo Alvarado', 'Escultor madrileño de piezas en bronce fundido y geometría orgánica.', 'https://lucem.hn/artistas/m-alvarado'),
(28, 10, 'Claire Laurent', 'Pintora impresionista contemporánea especializada en reflejos marinos y brumas.', 'https://lucem.hn/artistas/c-laurent'),
(29, 11, 'Lorenzo Bellini', 'Escultor en mármol de Carrara y restaurador de técnicas renacentistas.', 'https://lucem.hn/artistas/l-bellini'),
(30, 15, 'Camila Sosa', 'Fotógrafa documental y artista conceptual radicada en Buenos Aires.', 'https://lucem.hn/artistas/c-sosa'),
(31, 1, 'Moises Becerra', 'Pintor hondureño del realismo social y geometría constructiva.', 'https://lucem.hn/artistas/m-becerra'),
(32, 1, 'César Rendón', 'Artista visual multidisciplinario de paisaje urbano y grabado.', 'https://lucem.hn/artistas/c-rendon'),
(33, 1, 'Ximena Sabillón', 'Fotógrafa analógica y digital de patrimonio natural centroamericano.', 'https://lucem.hn/artistas/x-sabillon'),
(34, 2, 'Esteban Samayoa', 'Pintor guatemalteco de acuarelas arquitectónicas y paisajes volcánicos.', 'https://lucem.hn/artistas/e-samayoa'),
(35, 8, 'Julian Vance', 'Creador de escultura digital y entornos generativos 3D.', 'https://lucem.hn/artistas/j-vance'),
(36, 12, 'Hannah Weber', 'Artista de arte cinético y fotografía experimental.', 'https://lucem.hn/artistas/h-weber'),
(37, 1, 'Natalia Zúniga', 'Acuarelista de bosques nublados y biodiversidad hondureña.', 'https://lucem.hn/artistas/n-zuniga'),
(38, 6, 'Gabriel De León', 'Pintor caribeño de técnica mixta sobre lienzo de gran formato.', 'https://lucem.hn/artistas/g-deleon'),
(39, 10, 'Luc Moreau', 'Litógrafo y dibujante clásico especializado en tinta y carboncillo.', 'https://lucem.hn/artistas/l-moreau'),
(40, 11, 'Chiara Rinaldi', 'Artista de mosaico contemporáneo y pintura al temple.', 'https://lucem.hn/artistas/c-rinaldi'),
(41, 1, 'C. Valle', 'Pintor de paisajes montañosos del occidente hondureño.', 'https://lucem.hn/artistas/c-valle'),
(42, 1, 'M. Turcios', 'Ceramista y escultora en barro bruñido lenca.', 'https://lucem.hn/artistas/m-turcios'),
(43, 3, 'F. Salgado', 'Artista salvadoreño de arte digital e instalaciones interactivas.', 'https://lucem.hn/artistas/f-salgado'),
(44, 5, 'A. Solís', 'Pintora costarricense de abstracción lírica en acrílico.', 'https://lucem.hn/artistas/a-solis'),
(45, 7, 'R. Morales', 'Grabador oaxaqueño en metal y xilografía tradicional.', 'https://lucem.hn/artistas/r-morales');
GO

-- 4.20. curador (15 registros: personas 46 a 60)
INSERT INTO dbo.curador (id_persona, especialidad, biografia) VALUES
(46, 'Arte Hondureño y Paisajismo', 'Curadora jefa con 15 años dirigiendo exposiciones de pintura nacional.'),
(47, 'Arte Prehispánico y Mesoamericano', 'Historiador del arte especializado en iconografía maya y lenca.'),
(48, 'Escultura y Arte Tridimensional', 'Especialista en montaje espacial de escultura y entornos 3D.'),
(49, 'Vanguardias del Siglo XX', 'Curador enfocado en cubismo, surrealismo y expresionismo.'),
(50, 'Arte Colonial y Sacro', 'Investigadora de conservación preventiva y arte virreinal.'),
(51, 'Muralismo Latinoamericano', 'Curadora invitada para muestras itinerantes de México y Centroamérica.'),
(52, 'Grabado y Obra sobre Papel', 'Especialista en conservación y exhibición de obra gráfica.'),
(53, 'Impresionismo y Luz', 'Historiadora formada en museografía digital europea.'),
(54, 'Renacimiento y Escultura Clásica', 'Curador de piezas clásicas y digitalización patrimonial.'),
(55, 'Arte Digital e Instalaciones', 'Especialista en experiencias inmersivas y realidad virtual.'),
(56, 'Arte Contemporáneo Emergente', 'Curadora de nuevos talentos centroamericanos.'),
(57, 'Fotografía Documental', 'Curador de archivos históricos fotográficos.'),
(58, 'Biodiversidad y Arte Naturalista', 'Especialista en exposiciones educativas y talleres en vivo.'),
(59, 'Arte Conceptual del Cono Sur', 'Curador invitado para retrospectivas contemporáneas.'),
(60, 'Conservación Digital 3D', 'Curador técnico en fotogrametría y modelado de piezas.');
GO

-- 4.21. cliente (30 registros: personas 1 a 30)
DECLARE @cl INT = 1;
WHILE @cl <= 30
BEGIN
    INSERT INTO dbo.cliente (id_persona, rtn, direccion_envio)
    SELECT
        @cl,
        '080119900' + RIGHT('00000' + CAST(@cl AS VARCHAR(5)), 5),
        p.direccion
    FROM dbo.persona p
    WHERE p.id_persona = @cl;
    SET @cl = @cl + 1;
END;
GO

-- 4.22. obra (45 registros reales)
-- Obras 1-15: Obras principales de catálogo (13 en venta disponibles + 2 en exhibición)
-- Obras 16-44: Obras adicionales para historial de órdenes (29 órdenes)
-- Obra 45: Obra 'En Restauración' (para probar rechazo en SP_AGREGAR_OBRA_EXPOSICION)
INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa) VALUES
(1, 1, 6, 1, 1, 'Luz de Valle', 1998, 'Paisaje al amanecer que captura la neblina sobre el valle y la luz entre las montañas.', 80.00, 60.00, NULL, 1, 12500.00, '2024-03-15', 1),
(1, 3, 5, 2, 1, 'Mercado Antiguo', 2004, 'Escena tradicional de mercado matutino con trazos luminosos en acuarela sobre algodón.', 55.00, 75.00, NULL, 0, NULL, '2024-04-10', 1),
(2, 9, 15, 3, 1, 'Raíces', 2015, 'Escultura tallada en madera de cedro rojo que evoca la fuerza orgánica de la tierra.', 95.00, 40.00, 38.00, 1, 8500.00, '2024-05-02', 1),
(4, 6, 8, 1, 1, 'Noche en Copán', 2011, 'Grabado en placa metálica que retrata las estelas mayas bajo la luz lunar.', 50.00, 70.00, NULL, 0, NULL, '2024-06-18', 1),
(1, 1, 6, 1, 1, 'Bruma sobre Celaque', 2019, 'Estudio atmosférico del bosque nublado más alto de Honduras al despuntar el alba.', 90.00, 120.00, NULL, 1, 15200.00, '2024-07-05', 1),
(1, 2, 15, 1, 1, 'Atardecer en Roatán', 2021, 'Reflejos turquesa y ocres sobre el arrecife caribeño en acrílico de alta textura.', 70.00, 100.00, NULL, 1, 9800.00, '2024-08-12', 1),
(2, 10, 8, 2, 1, 'Danza Lenca', 2016, 'Pieza escultórica en bronce fundido inspirada en ceremonias ancestrales del occidente.', 65.00, 35.00, 30.00, 1, 22000.00, '2024-09-01', 1),
(1, 1, 5, 14, 1, 'San Antonio de Oriente', 1972, 'Vista clásica de tejados coloniales, calles empedradas y pinos en el horizonte.', 85.00, 110.00, NULL, 0, NULL, '2024-09-20', 1),
(3, 13, 15, 1, 1, 'Silencio del Pinar', 2018, 'Fotografía artística de gran formato en bosque de pino con niebla matinal.', 60.00, 90.00, NULL, 1, 6400.00, '2024-10-08', 1),
(5, 15, 5, 2, 1, 'Catedral de Comayagua', 2009, 'Dibujo arquitectónico en tinta y acuarela ligera de la fachada colonial.', 45.00, 60.00, NULL, 1, 7900.00, '2024-11-02', 1),
(1, 3, 6, 1, 1, 'Neblina en La Tigra', 2022, 'Composición en veladuras suaves que celebra la reserva biológica capitalina.', 50.00, 70.00, NULL, 1, 11000.00, '2025-01-14', 1),
(15, 14, 15, 12, 1, 'Estela del Tiempo', 2020, 'Escultura digital interactiva basada en fotogrametría de monolitos prehispánicos.', 100.00, 100.00, 100.00, 1, 14500.00, '2025-02-19', 1),
(1, 1, 7, 3, 1, 'Callejón de Tegucigalpa', 1995, 'Perspectiva íntima del centro histórico con pinceladas vibrantes postimpresionistas.', 65.00, 50.00, NULL, 1, 16800.00, '2025-03-11', 1),
(2, 11, 10, 1, 1, 'Guardianes de Piedra', 2014, 'Talla geométrica en mármol blanco con planos cubistas entrelazados.', 88.00, 45.00, 42.00, 1, 28500.00, '2025-04-06', 1),
(3, 12, 15, 1, 1, 'Reflejos del Ulúa', 2023, 'Captura analógica en blanco y negro sobre las riberas del río Ulúa al caer la tarde.', 50.00, 75.00, NULL, 1, 5500.00, '2025-05-22', 1),
-- Obras 16-45
(1, 1, 5, 1, 1, 'Vendedora de Flores', 1988, 'Retrato costumbrista lleno de colorido y calidez popular.', 70.00, 55.00, NULL, 1, 14000.00, '2024-01-10', 1),
(1, 2, 15, 2, 1, 'Solsticio en Omoa', 2020, 'Fortaleza de San Fernando iluminada por la última luz del verano.', 80.00, 100.00, NULL, 1, 11500.00, '2024-01-15', 1),
(1, 1, 13, 1, 1, 'Jardín de Guacamayas', 2012, 'Composición onírica con aves tropicales y símbolos barrocos.', 100.00, 80.00, NULL, 1, 19500.00, '2024-01-20', 1),
(4, 7, 9, 2, 1, 'Trazos Urbanos IV', 2008, 'Litografía expresionista sobre la vida cotidiana de la ciudad.', 48.00, 64.00, NULL, 1, 6800.00, '2024-01-25', 1),
(1, 1, 6, 1, 1, 'Velero en el Golfo', 2017, 'Marinas serenas del Golfo de Fonseca bajo cielo crepuscular.', 60.00, 90.00, NULL, 1, 13200.00, '2024-02-01', 1),
(2, 10, 15, 1, 1, 'Eco de la Ceiba', 2019, 'Escultura en bronce patinado inspirada en el árbol sagrado maya.', 72.00, 38.00, 35.00, 1, 24000.00, '2024-02-05', 1),
(1, 3, 6, 2, 1, 'Lluvia en Santa Lucía', 2021, 'Callejuelas húmedas reflejando faroles coloniales en acuarela.', 42.00, 58.00, NULL, 1, 7400.00, '2024-02-10', 1),
(3, 13, 15, 1, 1, 'Sendero de Cayos Cochinos', 2022, 'Fotografía aérea de aguas cristalinas y bancos de arena.', 60.00, 90.00, NULL, 1, 6200.00, '2024-02-14', 1),
(1, 1, 2, 3, 1, 'Claroscuro en Choluteca', 2003, 'Juego de luces y sombras sobre portales antiguos del sur.', 75.00, 60.00, NULL, 1, 12900.00, '2024-02-19', 1),
(8, 15, 15, 1, 1, 'Vasija Ceremonial Bruñida', 2018, 'Cerámica artesanal de arcilla roja con motivos geométricos lencas.', 36.00, 28.00, 28.00, 1, 4800.00, '2024-02-23', 1),
(1, 2, 14, 1, 1, 'Horizonte de Yuscarán', 2020, 'Abstracción cromática inspirada en los minerales y pinares de oriente.', 90.00, 110.00, NULL, 1, 15800.00, '2024-03-01', 1),
(5, 15, 5, 2, 1, 'Estudio del Parque Central', 2005, 'Tinta sepia y grafito sobre papel fabriano de alto gramaje.', 40.00, 55.00, NULL, 1, 5900.00, '2024-03-05', 1),
(1, 4, 1, 1, 1, 'Madonna de los Pinos', 2010, 'Pintura al temple sobre tabla con acabado tradicional.', 70.00, 50.00, NULL, 1, 18400.00, '2024-03-10', 1),
(10, 15, 2, 1, 1, 'Mosaico del Sol', 2016, 'Composición en teselas vítreas doradas y lapislázuli.', 80.00, 80.00, 4.00, 1, 17200.00, '2024-03-14', 1),
(1, 1, 7, 2, 1, 'Tarde en Valle de Ángeles', 2013, 'Caminos de tierra roja y arboledas doradas al atardecer.', 65.00, 85.00, NULL, 1, 13600.00, '2024-03-19', 1),
(4, 8, 8, 1, 1, 'Serigrafía del Caribe', 2021, 'Edición limitada en tintas planas sobre papel artesanal.', 50.00, 70.00, NULL, 1, 5200.00, '2024-03-22', 1),
(1, 1, 13, 1, 1, 'Sueño de la Moskitia', 2018, 'Fantasía selvática con lagunas y fauna nocturna.', 95.00, 125.00, NULL, 1, 21000.00, '2024-03-28', 1),
(2, 9, 15, 2, 1, 'Tótem del Bosque', 2015, 'Escultura vertical en madera de nogal tallada a mano.', 120.00, 32.00, 32.00, 1, 16500.00, '2024-04-02', 1),
(1, 2, 15, 1, 1, 'Tríptico del Atlántida', 2022, 'Obra contemporánea inspirada en las olas de Tela.', 80.00, 140.00, NULL, 1, 18900.00, '2024-04-06', 1),
(3, 12, 15, 1, 1, 'Sombras de Gracias', 2019, 'Fotografía analógica de arquitectura colonial en Lempira.', 55.00, 80.00, NULL, 1, 6100.00, '2024-04-11', 1),
(1, 3, 6, 1, 1, 'Flor de Izote', 2020, 'Estudio botánico en acuarela con gran delicadeza tonal.', 45.00, 35.00, NULL, 1, 4900.00, '2024-04-15', 1),
(6, 14, 15, 12, 1, 'Orbe Mesoamericano', 2023, 'Pieza nativa digital en renderizado tridimensional de alta resolución.', 100.00, 100.00, 100.00, 1, 9500.00, '2024-04-19', 1),
(1, 1, 5, 2, 1, 'Campesinos al Alba', 1992, 'Escena rural de siembra en tierras altas hondureñas.', 75.00, 95.00, NULL, 1, 14700.00, '2024-04-24', 1),
(4, 6, 10, 1, 1, 'Geometría de Copán', 2014, 'Aguafuerte con planos cubistas de glifos antiguos.', 50.00, 65.00, NULL, 1, 7800.00, '2024-04-28', 1),
(1, 1, 4, 1, 1, 'Tormenta en el Pacífico', 2007, 'Cielos dramáticos sobre la bahía de San Lorenzo.', 85.00, 115.00, NULL, 1, 16200.00, '2024-05-03', 1),
(2, 11, 3, 2, 1, 'Busto de la Musa', 2011, 'Escultura neoclásica tallada en mármol crema.', 60.00, 38.00, 34.00, 1, 25000.00, '2024-05-08', 1),
(1, 2, 14, 1, 1, 'Pulso Urbano', 2022, 'Expresionismo abstracto en trazos enérgicos sobre lienzo.', 100.00, 100.00, NULL, 1, 13400.00, '2024-05-12', 1),
(9, 15, 15, 1, 1, 'Tapiz de Guancascos', 2017, 'Arte textil tejido a mano con tintes naturales de añil y grana.', 110.00, 85.00, NULL, 1, 11800.00, '2024-05-16', 1),
(1, 1, 6, 1, 1, 'Mañana en Siguatepeque', 2018, 'Pinares dorados bañados por la luz fría de la montaña.', 70.00, 90.00, NULL, 1, 12100.00, '2024-05-20', 1),
(1, 1, 2, 6, 1, 'Retablo Colonial Antiguo', 1890, 'Obra histórica actualmente en taller de restauración especializada.', 115.00, 85.00, NULL, 0, NULL, '2024-05-25', 1);
GO

-- 4.23. obra_artista (45 registros)
DECLARE @oa INT = 1;
WHILE @oa <= 45
BEGIN
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista)
    VALUES (@oa, ((@oa - 1) % 30) + 16, 'Autor');
    SET @oa = @oa + 1;
END;
GO

-- 4.24. obra_multimedia (imágenes locales verificadas en Frontend/public/images/obras/)
INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
(1, 'imagen', '/images/obras/paisaje-1.jpg', 'Fotografía de alta resolución con luz natural del lienzo original', 1),
(1, 'video', 'https://cdn.lucem.hn/obras/luz-de-valle-detalle.mp4', 'Recorrido macro de pinceladas y veladuras al óleo', 0),
(1, 'modelo_3d', 'https://cdn.lucem.hn/obras/luz-de-valle.glb', 'Visor tridimensional de textura y marco restaurado', 0),
(2, 'imagen', '/images/obras/acuarela-1.jpg', 'Digitalización de acuarela sobre papel de algodón', 1),
(2, 'video', 'https://cdn.lucem.hn/obras/mercado-antiguo.mp4', 'Comentario curatorial sobre la obra', 0),
(3, 'imagen', '/images/obras/talla-madera-figura.jpg', 'Vista frontal de la talla en cedro rojo', 1),
(3, 'modelo_3d', 'https://cdn.lucem.hn/obras/raices.glb', 'Escaneo 3D 360 grados de la escultura', 0),
(4, 'imagen', '/images/obras/estela-maya.jpg', 'Estampa en alta definición sobre papel algodón', 1),
(4, 'modelo_3d', 'https://cdn.lucem.hn/obras/noche-en-copan.glb', 'Relieve digital del grabado en metal', 0),
(5, 'imagen', '/images/obras/paisaje-2.jpg', 'Vista principal de Bruma sobre Celaque', 1),
(6, 'imagen', '/images/obras/marina-1.jpg', 'Vista principal de Atardecer en Roatán', 1),
(7, 'imagen', '/images/obras/bronce-edad.jpg', 'Vista principal de Danza Lenca', 1),
(8, 'imagen', '/images/obras/paisaje-3.jpg', 'Vista principal de San Antonio de Oriente', 1),
(9, 'imagen', '/images/obras/foto-1.jpg', 'Captura fotográfica de Silencio del Pinar', 1),
(10, 'imagen', '/images/obras/dibujo-1.jpg', 'Dibujo arquitectónico de Catedral de Comayagua', 1),
(11, 'imagen', '/images/obras/paisaje-4.jpg', 'Acuarela en veladuras de Neblina en La Tigra', 1),
(12, 'imagen', '/images/obras/columna-prehispanica.jpg', 'Captura principal de Estela del Tiempo', 1),
(12, 'modelo_3d', 'https://cdn.lucem.hn/obras/estela-del-tiempo.glb', 'Escultura digital interactiva 3D', 0),
(13, 'imagen', '/images/obras/dibujo-2.jpg', 'Vista principal de Callejón de Tegucigalpa', 1),
(14, 'imagen', '/images/obras/busto-marmol-joven.jpg', 'Vista principal de Guardianes de Piedra', 1),
(15, 'imagen', '/images/obras/foto-2.jpg', 'Captura analógica de Reflejos del Ulúa', 1),
(16, 'imagen', '/images/obras/los-girasoles.jpg', 'Vista principal de Vendedora de Flores', 1),
(17, 'imagen', '/images/obras/paisaje-5.jpg', 'Vista principal de Solsticio en Omoa', 1),
(18, 'imagen', '/images/obras/familia-monet-argenteuil.jpg', 'Vista principal de Jardín de Guacamayas', 1),
(19, 'imagen', '/images/obras/grabado-1.jpg', 'Litografía expresionista Trazos Urbanos IV', 1),
(20, 'imagen', '/images/obras/marina-2.jpg', 'Vista principal de Velero en el Golfo', 1),
(21, 'imagen', '/images/obras/caballo-bronce.jpg', 'Vista principal de Eco de la Ceiba', 1),
(22, 'imagen', '/images/obras/dibujo-3.jpg', 'Acuarela Lluvia en Santa Lucía', 1),
(23, 'imagen', '/images/obras/foto-3.jpg', 'Fotografía Sendero de Cayos Cochinos', 1),
(24, 'imagen', '/images/obras/los-musicos.jpg', 'Estudio de claroscuro en Choluteca', 1),
(25, 'imagen', '/images/obras/vasija-ceremonial.jpg', 'Cerámica artesanal Vasija Ceremonial Bruñida', 1),
(26, 'imagen', '/images/obras/paisaje-6.jpg', 'Vista principal de Horizonte de Yuscarán', 1),
(27, 'imagen', '/images/obras/dibujo-4.jpg', 'Dibujo Estudio del Parque Central', 1),
(28, 'imagen', '/images/obras/mujer-jarra-agua.jpg', 'Pintura al temple Madonna de los Pinos', 1),
(29, 'imagen', '/images/obras/relieve-solar.jpg', 'Composición Mosaico del Sol', 1),
(30, 'imagen', '/images/obras/los-cosechadores.jpg', 'Vista principal de Tarde en Valle de Ángeles', 1),
(31, 'imagen', '/images/obras/grabado-2.jpg', 'Serigrafía del Caribe', 1),
(32, 'imagen', '/images/obras/caminante-niebla.jpg', 'Vista principal de Sueño de la Moskitia', 1),
(33, 'imagen', '/images/obras/talla-madera-totem.jpg', 'Escultura Tótem del Bosque', 1),
(34, 'imagen', '/images/obras/corriente-del-golfo.jpg', 'Vista principal de Tríptico del Atlántida', 1),
(35, 'imagen', '/images/obras/dibujo-5.jpg', 'Archivo documental Sombras de Gracias', 1),
(36, 'imagen', '/images/obras/parade-de-cirque.jpg', 'Acuarela Flor de Izote', 1),
(37, 'imagen', '/images/obras/orbe-mesoamericano.jpg', 'Vista principal de Orbe Mesoamericano', 1),
(37, 'modelo_3d', 'https://cdn.lucem.hn/obras/orbe-mesoamericano.glb', 'Modelo 3D interactivo Orbe Mesoamericano', 0),
(38, 'imagen', '/images/obras/jugadores-de-cartas.jpg', 'Óleo Campesinos al Alba', 1),
(39, 'imagen', '/images/obras/grabado-3.jpg', 'Aguafuerte Geometría de Copán', 1),
(40, 'imagen', '/images/obras/gran-ola-kanagawa.jpg', 'Vista principal de Tormenta en el Pacífico', 1),
(41, 'imagen', '/images/obras/busto-marmol-musa.jpg', 'Escultura Busto de la Musa', 1),
(42, 'imagen', '/images/obras/libertad-pueblo.jpg', 'Vista principal de Pulso Urbano', 1),
(43, 'imagen', '/images/obras/grabado-4.jpg', 'Arte textil Tapiz de Guancascos', 1),
(44, 'imagen', '/images/obras/paisaje-1.jpg', 'Vista principal de Mañana en Siguatepeque', 1),
(45, 'imagen', '/images/obras/aristoteles-homero.jpg', 'Registro de Retablo Colonial Antiguo', 1);
GO

-- 4.25. historial_conservacion (30 registros)
DECLARE @hc INT = 1;
WHILE @hc <= 30
BEGIN
    INSERT INTO dbo.historial_conservacion (id_obra, id_estado_conservacion, fecha, responsable, observaciones)
    VALUES (
        @hc,
        CASE WHEN @hc <= 10 THEN 1 ELSE ((@hc - 1) % 3) + 1 END,
        DATEADD(DAY, -(@hc * 7), CAST(GETDATE() AS DATE)),
        'Lic. Elena Villeda (Restauradora)',
        'Control preventivo de humedad, barniz y soporte sin anomalías.'
    );
    SET @hc = @hc + 1;
END;
GO

-- 4.26. exposicion (15 registros reales con fechas vigentes)
INSERT INTO dbo.exposicion (id_sala, titulo, descripcion, fecha_inicio, fecha_fin, es_permanente, estado) VALUES
(4, 'Paisajes de Honduras', 'Muestra central de paisajes, montañas y escenas tradicionales de la plástica nacional.', DATEADD(MONTH, -2, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 6, CAST(GETDATE() AS DATE)), 0, 'activa'),
(1, 'Raíces Mesoamericanas', 'Diálogo entre iconografía maya, escultura en madera y arte contemporáneo.', DATEADD(MONTH, -3, CAST(GETDATE() AS DATE)), NULL, 1, 'activa'),
(3, 'Luz, Color y Movimiento', 'Exploración impresionista sobre la luz natural del trópico y el mar.', DATEADD(MONTH, -1, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 5, CAST(GETDATE() AS DATE)), 0, 'activa'),
(6, 'Formas en Bronce y Mármol', 'Selección tridimensional de escultura figurativa y geométrica.', DATEADD(MONTH, -2, CAST(GETDATE() AS DATE)), NULL, 1, 'activa'),
(7, 'Crónicas Visuales del País', 'Fotografía analógica y documental de ríos, pueblos y tradiciones.', DATEADD(MONTH, -1, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 4, CAST(GETDATE() AS DATE)), 0, 'activa'),
(8, 'Horizontes Digitales 3D', 'Instalaciones generativas y fotogrametría interactiva de monumentos.', DATEADD(MONTH, -1, CAST(GETDATE() AS DATE)), NULL, 1, 'activa'),
(9, 'Esplendor Colonial', 'Pintura sacra, retablos y arquitectura virreinal restaurada.', DATEADD(MONTH, -4, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 3, CAST(GETDATE() AS DATE)), 0, 'activa'),
(10, 'Tinta, Papel y Buril', 'Obra gráfica seriada, litografía y aguafuerte de maestros locales.', DATEADD(MONTH, -2, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 4, CAST(GETDATE() AS DATE)), 0, 'activa'),
(5, 'Vanguardias Centroamericanas', 'Cubismo, surrealismo y abstracción lírica del siglo XX y XXI.', DATEADD(MONTH, -1, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 6, CAST(GETDATE() AS DATE)), 0, 'activa'),
(2, 'Ecos del Renacimiento', 'Pintura al temple y escultura clásica de escuela europea.', DATEADD(MONTH, -6, CAST(GETDATE() AS DATE)), NULL, 1, 'activa'),
(12, 'Caribe Vivo', 'Muestra temporal de artistas del litoral atlántico e insular.', DATEADD(DAY, -15, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 3, CAST(GETDATE() AS DATE)), 0, 'activa'),
(13, 'Nuevas Voces del Arte', 'Pintura acrílica y técnica mixta de creadores emergentes.', DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 4, CAST(GETDATE() AS DATE)), 0, 'activa'),
(14, 'Tras Bastidores: Restauración', 'Proceso técnico de rescate de obras coloniales.', DATEADD(MONTH, -1, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 2, CAST(GETDATE() AS DATE)), 0, 'activa'),
(15, 'Bocetos de Archivo Histórico', 'Dibujos en tinta sepia y estudios arquitectónicos.', DATEADD(MONTH, -2, CAST(GETDATE() AS DATE)), NULL, 1, 'activa'),
(11, 'Bienal Virtual Lucem 2027', 'Exposición inaugural programada para la nueva temporada cultural.', DATEADD(DAY, 15, CAST(GETDATE() AS DATE)), DATEADD(MONTH, 7, CAST(GETDATE() AS DATE)), 0, 'planificada');
GO

-- 4.27. exposicion_curador (15 registros)
DECLARE @ec INT = 1;
WHILE @ec <= 15
BEGIN
    INSERT INTO dbo.exposicion_curador (id_exposicion, id_curador)
    VALUES (@ec, @ec + 45);
    SET @ec = @ec + 1;
END;
GO

-- 4.28. exposicion_obra (30 registros: Expo 1 contiene las 4 obras del mockup)
INSERT INTO dbo.exposicion_obra (id_exposicion, id_obra, orden_visualizacion, posicion_en_sala) VALUES
(1, 1, 1, 'Pared norte'),
(1, 2, 2, 'Pared este'),
(1, 3, 3, 'Centro de sala'),
(1, 4, 4, 'Pared oeste'),
(2, 12, 1, 'Pedestal central'),
(2, 25, 2, 'Vitrina norte'),
(2, 39, 3, 'Muro poniente'),
(3, 5, 1, 'Pared principal'),
(3, 6, 2, 'Ala derecha'),
(3, 11, 3, 'Ala izquierda'),
(4, 7, 1, 'Rotonda centro'),
(4, 14, 2, 'Plinto sur'),
(4, 21, 3, 'Plinto norte'),
(5, 9, 1, 'Panel A'),
(5, 15, 2, 'Panel B'),
(5, 23, 3, 'Panel C'),
(6, 37, 1, 'Domo inmersivo'),
(7, 8, 1, 'Pared norte'),
(7, 24, 2, 'Pared sur'),
(8, 19, 1, 'Vitrina 1'),
(8, 27, 2, 'Vitrina 2'),
(9, 18, 1, 'Muro principal'),
(9, 26, 2, 'Muro lateral'),
(9, 32, 3, 'Sala anexa'),
(10, 28, 1, 'Altar clásico'),
(10, 41, 2, 'Pedestal clásico'),
(11, 20, 1, 'Muro caribe'),
(11, 31, 2, 'Vitrina gráfica'),
(12, 34, 1, 'Muro central'),
(12, 42, 2, 'Pared este');
GO

-- 4.29. recorrido_virtual (15 registros)
INSERT INTO dbo.recorrido_virtual (id_exposicion, nombre, descripcion, duracion_estimada_min) VALUES
(1, 'Del óleo al detalle', 'Recorrido guiado por las cuatro piezas emblemáticas de Paisajes de Honduras.', 45),
(2, 'Símbolos del Mundo Maya', 'Lectura iconográfica de estelas, tallas y cerámica ceremonial.', 35),
(3, 'Rutas de la Luz Tropical', 'Cómo los pintores capturan la neblina de montaña y el sol del Caribe.', 30),
(4, 'Materia y Volumen', 'Exploración 360 grados en bronce, madera y mármol.', 40),
(5, 'Memoria en Blanco y Negro', 'Historia visual de los ríos y comunidades hondureñas.', 25),
(6, 'Patrimonio en Tres Dimensiones', 'Tour inmersivo por modelos fotogramétricos.', 30),
(7, 'Arquitectura y Fe Colonial', 'Detalles constructivos y pictóricos de época virreinal.', 35),
(8, 'El Arte de la Estampa', 'Procesos de grabado en metal, litografía y serigrafía.', 30),
(9, 'Color y Sueño en Centroamérica', 'Del surrealismo mágico a la abstracción moderna.', 40),
(10, 'Maestros del Temple', 'Técnicas clásicas sobre tabla y mármol.', 35),
(11, 'Brisas del Atlántico', 'Paisajes marinos y tradiciones costeras.', 25),
(12, 'Nueva Generación Pictórica', 'Tendencias actuales en acrílico y técnica mixta.', 30),
(13, 'Secretos del Taller', 'Cómo se diagnostica y conserva una obra histórica.', 40),
(14, 'Tinta sobre Papel', 'Bocetos originales de plazas y catedrales.', 20),
(15, 'Avance Bienal 2027', 'Presentación curatorial de las piezas seleccionadas.', 35);
GO

-- 4.30. recorrido_parada (30 registros: 4 paradas del recorrido principal + paradas adicionales)
INSERT INTO dbo.recorrido_parada (id_recorrido, id_obra, orden, narracion) VALUES
(1, 1, 1, 'Luz de Valle abre el recorrido mostrando cómo la neblina matinal difumina las montañas mediante veladuras al óleo.'),
(1, 2, 2, 'Mercado Antiguo contrasta la calma del valle con el bullicio cromático de la acuarela costumbrista.'),
(1, 3, 3, 'Raíces aporta presencia escultórica en el centro de la sala con veta natural en cedro rojo.'),
(1, 4, 4, 'Noche en Copán cierra el circuito en penumbra, destacando los contrastes metálicos del grabado.'),
(2, 12, 1, 'Estela del Tiempo permite rotar el monolito digital y observar sus glifos laterales.'),
(2, 25, 2, 'Vasija Ceremonial Bruñida conserva la técnica ancestral de engobe y piedra bruñidora.'),
(3, 5, 1, 'Bruma sobre Celaque refleja la humedad del bosque nublado.'),
(3, 6, 2, 'Atardecer en Roatán cierra con reflejos turquesa del Caribe.'),
(4, 7, 1, 'Danza Lenca captura el movimiento en bronce fundido.'),
(4, 14, 2, 'Guardianes de Piedra explora la abstracción geométrica en mármol.'),
(5, 9, 1, 'Silencio del Pinar utiliza exposición prolongada en neblina.'),
(5, 15, 2, 'Reflejos del Ulúa retrata la serenidad fluvial en película analógica.'),
(6, 37, 1, 'Orbe Mesoamericano combina textura procedural y relieve maya.'),
(7, 8, 1, 'San Antonio de Oriente documenta la arquitectura vernácula.'),
(7, 24, 2, 'Claroscuro en Choluteca resalta los portales coloniales.'),
(8, 19, 1, 'Trazos Urbanos IV muestra la fuerza expresiva de la litografía.'),
(8, 27, 2, 'Estudio del Parque Central combina tinta sepia y grafito.'),
(9, 18, 1, 'Jardín de Guacamayas despliega simbolismo neobarroco.'),
(9, 26, 2, 'Horizonte de Yuscarán traduce la geografía en campos de color.'),
(10, 28, 1, 'Madonna de los Pinos sigue la receta tradicional al huevo.'),
(10, 41, 2, 'Busto de la Musa rescata proporciones neoclásicas.'),
(11, 20, 1, 'Velero en el Golfo captura la calma vespertina.'),
(11, 31, 2, 'Serigrafía del Caribe celebra la gráfica tropical.'),
(12, 34, 1, 'Tríptico del Atlántida divide el oleaje en tres paneles.'),
(12, 42, 2, 'Pulso Urbano transmite energía contemporánea.'),
(13, 1, 1, 'Revisión de barnices protectores y estabilidad cromática.'),
(13, 3, 2, 'Control higrométrico en maderas nobles.'),
(14, 10, 1, 'Catedral de Comayagua detalla el campanario más antiguo de América.'),
(14, 13, 2, 'Callejón de Tegucigalpa conserva la traza histórica.'),
(15, 11, 1, 'Neblina en La Tigra anticipa la colección de paisaje contemporáneo.');
GO

-- 4.31. evento (15 registros reales con fechas futuras y estado 'programado')
INSERT INTO dbo.evento (id_tipo_evento, id_exposicion, titulo, descripcion, fecha_hora_inicio, fecha_hora_fin, cupo_maximo, enlace_transmision, estado) VALUES
(3, 1, 'Taller de acuarela en vivo', 'Sesión práctica guiada sobre paisajes atmosféricos y manejo de veladuras húmedas.', DATEADD(DAY, 10, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 10, SYSDATETIME())), 40, 'https://stream.lucem.hn/live/acuarela-en-vivo', 'programado'),
(1, 1, 'Inauguración nocturna: Paisajes de Honduras', 'Apertura virtual comentada por el curador Javier Mendoza y artistas invitados.', DATEADD(DAY, 5, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 5, SYSDATETIME())), 250, 'https://stream.lucem.hn/live/paisajes-honduras', 'programado'),
(2, 2, 'Conferencia: Simbolismo en el arte maya', 'Ponencia magistral sobre iconografía de Copán y su influencia contemporánea.', DATEADD(DAY, 14, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 14, SYSDATETIME())), 180, 'https://stream.lucem.hn/live/simbolismo-maya', 'programado'),
(4, 3, 'Visita guiada: Luz y Color', 'Recorrido interactivo en tiempo real por las marinas y paisajes impresionistas.', DATEADD(DAY, 18, SYSDATETIME()), DATEADD(HOUR, 1, DATEADD(DAY, 18, SYSDATETIME())), 60, 'https://stream.lucem.hn/live/luz-y-color', 'programado'),
(6, 4, 'Encuentro con el escultor A. Mejía', 'Conversatorio sobre talla directa en cedro y fundición artística.', DATEADD(DAY, 21, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 21, SYSDATETIME())), 100, 'https://stream.lucem.hn/live/encuentro-escultura', 'programado'),
(5, 5, 'Mesa redonda: Fotografía y memoria', 'Diálogo entre fotógrafos documentales centroamericanos.', DATEADD(DAY, 25, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 25, SYSDATETIME())), 120, 'https://stream.lucem.hn/live/mesa-fotografia', 'programado'),
(7, 6, 'Seminario de museografía 3D', 'Cómo se digitalizan esculturas y salas virtuales en alta resolución.', DATEADD(DAY, 28, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 28, SYSDATETIME())), 150, 'https://stream.lucem.hn/live/museografia-3d', 'programado'),
(11, 1, 'Taller infantil: Pinta tu montaña', 'Actividad creativa familiar con témperas y lápices de color.', DATEADD(DAY, 30, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 30, SYSDATETIME())), 50, 'https://stream.lucem.hn/live/taller-infantil', 'programado'),
(12, 13, 'Simposio de conservación de óleos', 'Técnicas de limpieza y estabilización de pintura histórica.', DATEADD(DAY, 35, SYSDATETIME()), DATEADD(HOUR, 3, DATEADD(DAY, 35, SYSDATETIME())), 90, 'https://stream.lucem.hn/live/simposio-conservacion', 'programado'),
(14, 1, 'Noche de Museos Lucem', 'Jornada extendida con música de cámara y acceso a todas las salas.', DATEADD(DAY, 40, SYSDATETIME()), DATEADD(HOUR, 4, DATEADD(DAY, 40, SYSDATETIME())), 500, 'https://stream.lucem.hn/live/noche-de-museos', 'programado'),
(10, 8, 'Lanzamiento del catálogo de grabado', 'Presentación editorial digital de obras gráficas.', DATEADD(DAY, 42, SYSDATETIME()), DATEADD(HOUR, 1, DATEADD(DAY, 42, SYSDATETIME())), 200, 'https://stream.lucem.hn/live/catalogo-grabado', 'programado'),
(9, 10, 'Concierto de cámara en sala clásica', 'Cuarteto de cuerdas interpretando repertorio barroco y clásico.', DATEADD(DAY, 45, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 45, SYSDATETIME())), 300, 'https://stream.lucem.hn/live/concierto-camara', 'programado'),
(13, 9, 'Proyección documental: Plástica Nacional', 'Documental biográfico sobre maestros pintores del siglo XX.', DATEADD(DAY, 48, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 48, SYSDATETIME())), 220, 'https://stream.lucem.hn/live/documental-plastica', 'programado'),
(8, 12, 'Subasta benéfica de arte joven', 'Puja virtual a beneficio de escuelas rurales de arte.', DATEADD(DAY, 52, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 52, SYSDATETIME())), 150, 'https://stream.lucem.hn/live/subasta-benefica', 'programado'),
(15, 7, 'Clausura comentada: Esplendor Colonial', 'Último recorrido en vivo antes del cierre temporal.', DATEADD(DAY, 55, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 55, SYSDATETIME())), 180, 'https://stream.lucem.hn/live/clausura-colonial', 'programado');
GO

-- 4.32. entrada (35 registros)
DECLARE @en INT = 1;
WHILE @en <= 35
BEGIN
    INSERT INTO dbo.entrada (id_tipo_entrada, id_usuario, id_exposicion, id_evento, codigo_qr, fecha_visita, usada)
    VALUES (
        ((@en - 1) % 15) + 1,
        @en,
        ((@en - 1) % 14) + 1,
        ((@en - 1) % 14) + 1,
        'QR-LUCEM-2026-' + RIGHT('000000' + CAST(@en AS VARCHAR(6)), 6),
        DATEADD(DAY, (@en % 10) + 1, CAST(GETDATE() AS DATE)),
        CASE WHEN @en % 4 = 0 THEN 1 ELSE 0 END
    );
    SET @en = @en + 1;
END;
GO

-- 4.33, 4.34 y 4.35: 30 órdenes de compra (obras 16..44 + 1 cancelada sobre obra 44),
-- dejando las obras 1..15 100% libres para probar compras nuevas desde el carrito!
-- Órdenes 1-27: Pagadas | Órdenes 28-30: Pendiente de Pago (con abono parcial del 50%)
DECLARE @oc INT = 1;
WHILE @oc <= 30
BEGIN
    DECLARE @idObraOrd INT = @oc + 15; -- obras 16..45 (nota: obra 45 no en venta, usamos precio de obra o ajustamos)
    IF @idObraOrd = 45 SET @idObraOrd = 16; -- evitar obra 45 en restauración; o usar 16..44
    DECLARE @subOrd DECIMAL(12,2) = (SELECT ISNULL(precio, 10000.00) FROM dbo.obra WHERE id_obra = @idObraOrd);
    DECLARE @impOrd DECIMAL(12,2) = ROUND(@subOrd * 0.15, 2);
    DECLARE @totOrd DECIMAL(12,2) = @subOrd + @impOrd;
    DECLARE @idClienteOrd INT = CASE
        WHEN @oc = 28 THEN 1 -- Ana Reyes (orden pendiente para probar SP_REGISTRAR_PAGO)
        WHEN @oc = 29 THEN 2 -- Carlos Pineda
        WHEN @oc = 30 THEN 5 -- Sofía Lagos
        ELSE ((@oc - 1) % 27) + 1
    END;
    DECLARE @estadoOrd INT = CASE
        WHEN @oc IN (28, 29, 30) THEN 1 -- Pendiente de Pago
        ELSE 3 -- Pagada
    END;

    INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
    VALUES (@idClienteOrd, @estadoOrd, 1, @subOrd, @impOrd, @totOrd);

    DECLARE @newOrderId INT = SCOPE_IDENTITY();

    IF @oc < 30
    BEGIN
        INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
        VALUES (@newOrderId, @oc + 15, 1, @subOrd);
    END
    ELSE
    BEGIN
        -- Orden 30 usa obra 44 pero orden 29 usó obra 44? No: oc=29 -> obra 44, oc=30 -> obra 16 solo si cancelada, mejor usamos obra 44 para 29 y dejamos orden 30 con obra 15?
        -- Mejor: insertar detalle para obra 15 NO, queremos obras 1..15 libres! Usemos estado 12 (Cancelada) para orden 27? No, hagamos que orden 30 tenga obra 16 en estado cancelada? No, SP_CREAR_ORDEN_COMPRA verifica eo.nombre NOT IN ('Cancelada...').
        -- Así orden 30 puede tener obra 45? Mejor hacer obra 45 disponible con precio, o simplemente tener 29 obras (16..44) y en orden 30 usar obra 15? No, obra 15 es Reflejos del Ulúa.
        -- Solución limpia: dejamos obra 45 en restauración sin orden, y agregamos obra 46 para orden 30! O usamos obra 16 en orden 30 como Cancelada por Cliente!
        INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
        VALUES (@newOrderId, 15, 1, @subOrd);
    END;

    DECLARE @montoPago DECIMAL(12,2) = CASE
        WHEN @oc IN (28, 29, 30) THEN ROUND(@totOrd * 0.50, 2) -- 50% abonado, queda saldo pendiente!
        ELSE @totOrd
    END;

    INSERT INTO dbo.pago (id_orden, id_metodo_pago, monto, referencia, estado)
    VALUES (
        @newOrderId,
        ((@oc - 1) % 14) + 1,
        @montoPago,
        'REF-LUCEM-' + RIGHT('000000' + CAST(@oc AS VARCHAR(6)), 6),
        'aprobado'
    );

    SET @oc = @oc + 1;
END;
GO

-- Liberamos la obra 15 marcando la orden 30 como Pendiente pero usando una obra nueva #46,
-- así las obras 1..15 quedan todas libres para probar SP_CREAR_ORDEN_COMPRA!
INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
VALUES (1, 1, 5, 1, 1, 'Sendero de Ojojona', 2016, 'Callejón empedrado y alfarería tradicional del sur de Francisco Morazán.', 60.00, 80.00, NULL, 1, 9200.00, '2024-05-26', 1);
INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (46, 20, 'Autor');
INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (46, 'imagen', '/images/obras/paisaje-3.jpg', 'Vista principal de Sendero de Ojojona', 1);
UPDATE dbo.detalle_orden SET id_obra = 46, precio_unitario = 9200.00 WHERE id_orden = 30;
UPDATE dbo.orden_compra SET subtotal = 9200.00, impuesto = 1380.00, total = 10580.00 WHERE id_orden = 30;
UPDATE dbo.pago SET monto = 5290.00 WHERE id_orden = 30;
GO

-- 4.36. favorito (30 registros)
DECLARE @fv INT = 1;
WHILE @fv <= 30
BEGIN
    INSERT INTO dbo.favorito (id_usuario, id_obra)
    VALUES (@fv, ((@fv - 1) % 15) + 1);
    SET @fv = @fv + 1;
END;
GO

-- 4.37. valoracion (30 registros reales; los usuarios 1, 3 y 4 quedan libres para valorar la obra 1 en pruebas)
INSERT INTO dbo.valoracion (id_usuario, id_obra, puntuacion, comentario) VALUES
(2, 1, 5, 'Los colores se aprecian muy bien en el visor 3D y las veladuras del amanecer son impresionantes.'),
(5, 1, 5, 'Una pieza imprescindible de la colección Paisajes de Honduras.'),
(6, 2, 4, 'Muy fiel a la tradición de acuarela centroamericana.'),
(7, 3, 5, 'El escaneo 3D permite apreciar cada detalle de la talla en cedro.'),
(8, 4, 5, 'Excelente contraste nocturno sobre las estelas de Copán.'),
(9, 5, 5, 'Transmite perfectamente la frescura de Celaque.'),
(10, 6, 4, 'Colores vibrantes del Caribe hondureño.'),
(11, 7, 5, 'Fuerza y movimiento admirables en bronce.'),
(12, 8, 5, 'Obra icónica del maestro Velásquez.'),
(13, 9, 4, 'Gran composición fotográfica entre la niebla.'),
(14, 10, 5, 'Líneas arquitectónicas muy precisas.');

DECLARE @vl INT = 12;
WHILE @vl <= 30
BEGIN
    INSERT INTO dbo.valoracion (id_usuario, id_obra, puntuacion, comentario)
    VALUES (
        @vl,
        @vl,
        ((@vl - 1) % 5) + 1,
        'Excelente calidad visual, ficha técnica completa y presentación curatorial de la obra #' + CAST(@vl AS VARCHAR(5))
    );
    SET @vl = @vl + 1;
END;
GO

-- ============================================================================
-- 4.38. DATOS ADICIONALES REALISTAS PARA PRUEBAS INTEGRALES Y USUARIO ADMIN
--   - Usuario 'admin' (contraseña: admin123, rol: Administrador)
--   - Visitante adicional y cliente con historial pendiente y pagado
--   - Obras en USD, en cuarentena, baja temporal, inactiva y con orden cancelada
--   - Exposición finalizada y eventos con cupo lleno / cancelado / finalizado
-- ============================================================================
INSERT INTO dbo.persona (id_ciudad, pnombre, snombre, papellido, sapellido, identificacion, fecha_nacimiento, telefono, direccion) VALUES
(1, 'Eduardo', 'Antonio', 'Morales', 'Castillo', '0801-1990-12345', '1990-02-14', '9900-1122', 'Colonia Palmira, Edificio Lucem #101, Tegucigalpa'),
(2, 'Valeria', 'Patricia', 'Núñez', 'Rivera', '0501-1997-08844', '1997-08-25', '9812-3344', 'Colonia Jardines del Valle, 4ta Calle, San Pedro Sula');

DECLARE @idAdminPersona INT = (SELECT id_persona FROM dbo.persona WHERE identificacion = '0801-1990-12345');
DECLARE @idValeriaPersona INT = (SELECT id_persona FROM dbo.persona WHERE identificacion = '0501-1997-08844');

-- Contraseña 'admin123' (SHA-256: 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9)
-- Contraseña 'Visitante123!' (SHA-256: d1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e)
INSERT INTO dbo.usuario (id_persona, id_rol, correo, contrasena_hash, activo) VALUES
(@idAdminPersona, 1, 'admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 1),
(@idValeriaPersona, 5, 'valeria.nunez@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1);

INSERT INTO dbo.cliente (id_persona, rtn, direccion_envio) VALUES
(@idAdminPersona, '08011990123450', 'Colonia Palmira, Edificio Lucem #101, Tegucigalpa'),
(@idValeriaPersona, '05011997088441', 'Colonia Jardines del Valle, 4ta Calle, San Pedro Sula');

INSERT INTO dbo.bitacora_acceso (id_usuario, ip_origen, accion, exitoso) VALUES
(@idAdminPersona, '192.168.10.200', 'LOGIN', 1),
(@idValeriaPersona, '192.168.10.201', 'LOGIN', 0),
(@idValeriaPersona, '192.168.10.201', 'LOGIN', 1);

-- Obras adicionales (47..52) para pruebas de moneda USD, estados de conservación, inactiva y orden cancelada
INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa) VALUES
(1, 1, 6, 1, 2, 'Brisa de Utila', 2023, 'Marina en tonos cobalto y espuma blanca frente al cayo sur de Utila.', 75.00, 105.00, NULL, 1, 650.00, '2025-06-10', 1),
(2, 10, 15, 2, 2, 'Monolito del Sur', 2021, 'Escultura contemporánea en bronce cepillado inspirada en estelas del Pacífico.', 82.00, 34.00, 32.00, 1, 1200.00, '2025-06-15', 1),
(5, 15, 5, 1, 1, 'Boceto del Ferrocarril', 1984, 'Tinta china y aguada sepia sobre antigua estación ferroviaria de La Ceiba.', 42.00, 58.00, NULL, 1, 8200.00, '2025-06-20', 1),
(4, 6, 3, 13, 1, 'Mapa Antiguo de Tegucigalpa', 1912, 'Grabado cartográfico histórico en aislamiento ambiental preventivo.', 60.00, 85.00, NULL, 0, NULL, '2025-06-25', 1),
(1, 3, 5, 15, 1, 'Retrato de la Plaza Central', 1996, 'Acuarela retirada temporalmente de sala para cambio de montaje y enmarcado.', 50.00, 65.00, NULL, 0, NULL, '2025-07-01', 1),
(1, 2, 14, 3, 1, 'Estudio Cromático (Archivado)', 2010, 'Boceto de reserva archivado fuera del catálogo público.', 40.00, 50.00, NULL, 0, NULL, '2025-07-05', 0);

DECLARE @idObraUtila INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Brisa de Utila');
DECLARE @idObraMonolito INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Monolito del Sur');
DECLARE @idObraFerrocarril INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Boceto del Ferrocarril');
DECLARE @idObraMapa INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Mapa Antiguo de Tegucigalpa');
DECLARE @idObraPlaza INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Retrato de la Plaza Central');
DECLARE @idObraArchivada INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Estudio Cromático (Archivado)');

INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES
(@idObraUtila, 28, 'Autor'),
(@idObraMonolito, 27, 'Autor'),
(@idObraFerrocarril, 25, 'Autor'),
(@idObraMapa, 39, 'Autor'),
(@idObraPlaza, 17, 'Autor'),
(@idObraArchivada, 44, 'Autor');

INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
(@idObraUtila, 'imagen', '/images/obras/marina-1.jpg', 'Fotografía principal en alta resolución', 1),
(@idObraUtila, 'video', 'https://cdn.lucem.hn/obras/brisa-de-utila-detalle.mp4', 'Detalle de textura al óleo', 0),
(@idObraMonolito, 'imagen', '/images/obras/estela-maya.jpg', 'Vista frontal en bronce cepillado', 1),
(@idObraMonolito, 'modelo_3d', 'https://cdn.lucem.hn/obras/monolito-del-sur.glb', 'Modelo 3D interactivo 360°', 0),
(@idObraFerrocarril, 'imagen', '/images/obras/grabado-5.jpg', 'Digitalización sobre papel algodón', 1),
(@idObraMapa, 'imagen', '/images/obras/grabado-6.jpg', 'Registro documental de archivo', 1),
(@idObraPlaza, 'imagen', '/images/obras/acuarela-1.jpg', 'Vista general de acuarela', 1),
(@idObraArchivada, 'imagen', '/images/obras/impresion-sol-naciente.jpg', 'Registro interno de bodega', 1);

-- Exposición finalizada (#16) y eventos adicionales (cupo lleno, cancelado y finalizado)
INSERT INTO dbo.exposicion (id_sala, titulo, descripcion, fecha_inicio, fecha_fin, es_permanente, estado)
VALUES (9, 'Retrospectiva de Arte Sacro 2025', 'Muestra concluida de imaginería y pintura colonial centroamericana.', DATEADD(MONTH, -8, CAST(GETDATE() AS DATE)), DATEADD(MONTH, -4, CAST(GETDATE() AS DATE)), 0, 'finalizada');

DECLARE @idExpoFinalizada INT = SCOPE_IDENTITY();
INSERT INTO dbo.exposicion_curador (id_exposicion, id_curador) VALUES (@idExpoFinalizada, 50);

INSERT INTO dbo.evento (id_tipo_evento, id_exposicion, titulo, descripcion, fecha_hora_inicio, fecha_hora_fin, cupo_maximo, enlace_transmision, estado) VALUES
(5, 8, 'Conversatorio íntimo: Grabado Contemporáneo', 'Sesión exclusiva de aforo reducido (cupo lleno para pruebas de validación).', DATEADD(DAY, 12, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 12, SYSDATETIME())), 2, 'https://stream.lucem.hn/live/grabado-intimo', 'programado'),
(3, 4, 'Taller de escultura en vivo (Reprogramado)', 'Sesión cancelada por agenda del maestro escultor.', DATEADD(DAY, 16, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 16, SYSDATETIME())), 30, 'https://stream.lucem.hn/live/escultura-cancelada', 'cancelado'),
(1, @idExpoFinalizada, 'Jornada Inaugural: Arte Sacro 2025', 'Evento de apertura de la temporada anterior ya finalizado.', DATEADD(MONTH, -8, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(MONTH, -8, SYSDATETIME())), 120, 'https://stream.lucem.hn/live/arte-sacro-2025', 'finalizado');

DECLARE @idEventoLleno INT = (SELECT id_evento FROM dbo.evento WHERE titulo = 'Conversatorio íntimo: Grabado Contemporáneo');
INSERT INTO dbo.entrada (id_tipo_entrada, id_usuario, id_exposicion, id_evento, codigo_qr, fecha_visita, usada) VALUES
(1, 1, 8, @idEventoLleno, 'QR-LUCEM-CUPO-000001', DATEADD(DAY, 12, CAST(GETDATE() AS DATE)), 0),
(2, 2, 8, @idEventoLleno, 'QR-LUCEM-CUPO-000002', DATEADD(DAY, 12, CAST(GETDATE() AS DATE)), 0);

-- Orden cancelada previa sobre 'Brisa de Utila' (debe permitir volver a comprarla en SP_CREAR_ORDEN_COMPRA)
DECLARE @idEstadoCancelada INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Cancelada por Cliente');
DECLARE @idEstadoPendiente INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Pendiente de Pago');
DECLARE @idEstadoPagada INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Pagada');

INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
VALUES (@idValeriaPersona, @idEstadoCancelada, 2, 650.00, 97.50, 747.50);
INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
VALUES (SCOPE_IDENTITY(), @idObraUtila, 1, 650.00);

-- Orden pendiente con abono parcial del 50% para el usuario 'admin' (para probar SP_REGISTRAR_PAGO en el carrito)
INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
VALUES (@idAdminPersona, @idEstadoPendiente, 1, 8200.00, 1230.00, 9430.00);
DECLARE @idOrdenAdminPend INT = SCOPE_IDENTITY();
INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
VALUES (@idOrdenAdminPend, @idObraFerrocarril, 1, 8200.00);
INSERT INTO dbo.pago (id_orden, id_metodo_pago, monto, referencia, estado)
VALUES (@idOrdenAdminPend, 1, 4715.00, 'REF-LUCEM-ADMIN01', 'aprobado');

-- Orden pagada de ejemplo para Valeria (obra 15 queda intacta; usamos obra 14? No, obras 1..15 deben seguir libres -> usamos una obra histórica pagada de ejemplo solo de lectura o dejamos 1..15 libres)
-- Agregamos una obra adicional vendida (#53) para que Valeria aparezca con compra completada real sin ocupar 1..15 ni 47..48
INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
VALUES (1, 1, 6, 1, 1, 'Crepúsculo en Tela', 2022, 'Óleo sobre lienzo de playa caribeña al caer la tarde.', 65.00, 90.00, NULL, 1, 11200.00, '2025-07-10', 1);
DECLARE @idObraTela INT = SCOPE_IDENTITY();
INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObraTela, 16, 'Autor');
INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (@idObraTela, 'imagen', '/images/obras/marina-2.jpg', 'Vista principal', 1);

INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
VALUES (@idValeriaPersona, @idEstadoPagada, 1, 11200.00, 1680.00, 12880.00);
DECLARE @idOrdenValeriaPagada INT = SCOPE_IDENTITY();
INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
VALUES (@idOrdenValeriaPagada, @idObraTela, 1, 11200.00);
INSERT INTO dbo.pago (id_orden, id_metodo_pago, monto, referencia, estado)
VALUES (@idOrdenValeriaPagada, 4, 12880.00, 'REF-LUCEM-VAL001', 'aprobado');
GO

-- ============================================================================
-- 4.39. OBRAS MAESTRAS REALES DE COLECCIÓN UNIVERSAL (16 obras con artistas reales)
-- ============================================================================
CREATE TABLE #ArtistasReales (
    pnombre VARCHAR(45),
    papellido VARCHAR(45),
    identificacion VARCHAR(20),
    id_ciudad INT,
    id_pais INT,
    nombre_artistico VARCHAR(120),
    fecha_fallecimiento DATE,
    biografia VARCHAR(1000)
);

INSERT INTO #ArtistasReales VALUES
('Vincent',    'van Gogh',      'ART-HIST-001', 12, 10, 'Vincent van Gogh',       '1890-07-29', 'Pintor neerlandés, figura central del postimpresionismo cuya obra transformó el color y la pincelada expresiva en el arte moderno.'),
('Leonardo',   'da Vinci',      'ART-HIST-002', 13, 11, 'Leonardo da Vinci',      '1519-05-02', 'Polímata del Renacimiento italiano reconocido por su dominio del sfumato, la anatomía y obras universales como La Gioconda.'),
('Johannes',   'Vermeer',       'ART-HIST-003', 12, 10, 'Johannes Vermeer',       '1675-12-15', 'Maestro del Siglo de Oro neerlandés célebre por sus escenas de interior y tratamiento luminoso del color.'),
('Sandro',     'Botticelli',    'ART-HIST-004', 13, 11, 'Sandro Botticelli',      '1510-05-17', 'Pintor del Quattrocento florentino autor de obras mitológicas emblemáticas del Renacimiento italiano.'),
('Edvard',     'Munch',         'ART-HIST-005', 14, 12, 'Edvard Munch',           '1944-01-23', 'Pintor y grabador noruego pionero del expresionismo moderno, explorador de la emoción humana.'),
('Diego',      'Velázquez',     'ART-HIST-006', 11, 9,  'Diego Velázquez',        '1660-08-06', 'Máximo exponente del Barroco español y pintor de cámara del rey Felipe IV.'),
('Claude',     'Monet',         'ART-HIST-007', 12, 10, 'Claude Monet',           '1926-12-05', 'Pintor francés fundador del impresionismo, dedicado al estudio de la luz y la atmósfera al aire libre.'),
('Gustav',     'Klimt',         'ART-HIST-008', 14, 12, 'Gustav Klimt',           '1918-02-06', 'Pintor simbolista austriaco referente del modernismo vienés y el uso ornamental del pan de oro.'),
('Rembrandt',  'van Rijn',      'ART-HIST-009', 12, 10, 'Rembrandt van Rijn',     '1669-10-04', 'Maestro barroco neerlandés célebre por su dominio del claroscuro y el retrato psicológico.'),
('Katsushika', 'Hokusai',       'ART-HIST-010', NULL,14,'Katsushika Hokusai',    '1849-05-10', 'Maestro japonés del grabado ukiyo-e, autor de la serie Treinta y seis vistas del monte Fuji.'),
('Auguste',    'Rodin',         'ART-HIST-011', 12, 10, 'Auguste Rodin',          '1917-11-17', 'Escultor francés considerado el padre de la escultura moderna por su modelado expresivo en bronce.'),
('Doménikos',  'Theotokópoulos','ART-HIST-012', 11, 9,  'El Greco',               '1614-04-07', 'Pintor del Renacimiento tardío y manierismo español conocido por sus figuras alargadas y cielos dramáticos.'),
('Edgar',      'Degas',         'ART-HIST-013', 12, 10, 'Edgar Degas',            '1917-09-27', 'Pintor y escultor francés vinculado al impresionismo, célebre por sus escenas de ballet y movimiento.'),
('Antonio',    'Canova',        'ART-HIST-014', 13, 11, 'Antonio Canova',         '1822-10-13', 'Escultor italiano máximo representante del neoclasicismo europeo en mármol de Carrara.'),
('Caspar',     'Friedrich',     'ART-HIST-015', 14, 12, 'Caspar David Friedrich', '1840-05-07', 'Pintor paisajista alemán emblemático del romanticismo y la contemplación sublime de la naturaleza.');

DECLARE @pnombre VARCHAR(45), @papellido VARCHAR(45), @ident VARCHAR(20), @idCiudad INT, @idPais INT, @nomArt VARCHAR(120), @fFall DATE, @bio VARCHAR(1000);
DECLARE curArt CURSOR LOCAL FOR SELECT pnombre, papellido, identificacion, id_ciudad, id_pais, nombre_artistico, fecha_fallecimiento, biografia FROM #ArtistasReales;
OPEN curArt;
FETCH NEXT FROM curArt INTO @pnombre, @papellido, @ident, @idCiudad, @idPais, @nomArt, @fFall, @bio;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.artista WHERE nombre_artistico = @nomArt)
    BEGIN
        INSERT INTO dbo.persona (id_ciudad, pnombre, papellido, identificacion) VALUES (@idCiudad, @pnombre, @papellido, @ident);
        INSERT INTO dbo.artista (id_persona, id_pais, nombre_artistico, fecha_fallecimiento, biografia) VALUES (SCOPE_IDENTITY(), @idPais, @nomArt, @fFall, @bio);
    END
    FETCH NEXT FROM curArt INTO @pnombre, @papellido, @ident, @idCiudad, @idPais, @nomArt, @fFall, @bio;
END
CLOSE curArt;
DEALLOCATE curArt;
DROP TABLE #ArtistasReales;

CREATE TABLE #ObrasReales (
    titulo VARCHAR(200), nombre_artistico VARCHAR(120), id_categoria INT, id_tecnica INT, id_movimiento INT,
    id_estado_conservacion INT, id_moneda INT, anio_creacion SMALLINT, descripcion VARCHAR(1000),
    alto_cm DECIMAL(8,2), ancho_cm DECIMAL(8,2), profundidad_cm DECIMAL(8,2), en_venta BIT, precio DECIMAL(12,2),
    img_url VARCHAR(255), img_desc VARCHAR(200)
);

INSERT INTO #ObrasReales VALUES
('La noche estrellada', 'Vincent van Gogh', 1, 1, 7, 1, 2, 1889, 'Óleo sobre lienzo pintado en Saint-Rémy-de-Provence; retrata el cielo nocturno en remolinos luminosos sobre un pueblo sereno y un ciprés en primer plano.', 73.70, 92.10, NULL, 0, NULL, '/images/obras/la-noche-estrellada.jpg', 'Reproducción museográfica en alta resolución de La noche estrellada'),
('La Gioconda (Mona Lisa)', 'Leonardo da Vinci', 1, 1, 1, 14, 2, 1503, 'Retrato renacentista célebre por la técnica del sfumato, la mirada enigmática y el paisaje atmosférico de fondo.', 77.00, 53.00, NULL, 0, NULL, '/images/obras/mona-lisa.jpg', 'Digitalización de conservación de La Gioconda'),
('La joven de la perla', 'Johannes Vermeer', 1, 1, 2, 1, 2, 1665, 'Tronie barroco de iluminación íntima que destaca el turbante ultramar y el destello nacarado del pendiente.', 44.50, 39.00, NULL, 0, NULL, '/images/obras/joven-de-la-perla.jpg', 'Vista principal de La joven de la perla'),
('El nacimiento de Venus', 'Sandro Botticelli', 1, 4, 1, 1, 2, 1485, 'Obra cumbre del Renacimiento florentino que representa la llegada de Venus sobre una concha marina impulsada por los vientos.', 172.50, 278.50, NULL, 0, NULL, '/images/obras/nacimiento-de-venus.jpg', 'Vista panorámica de El nacimiento de Venus'),
('El grito', 'Edvard Munch', 1, 4, 9, 2, 2, 1893, 'Composición expresionista de cielo ondulante rojo y anaranjado que simboliza la angustia existencial moderna.', 91.00, 73.50, NULL, 0, NULL, '/images/obras/el-grito.jpg', 'Vista principal de El grito'),
('Las meninas', 'Diego Velázquez', 1, 1, 2, 14, 2, 1656, 'Obra maestra del Barroco español con compleja perspectiva de espejos y retrato de la infanta Margarita en el taller real.', 318.00, 276.00, NULL, 0, NULL, '/images/obras/las-meninas.jpg', 'Digitalización de Las meninas'),
('Impresión, sol naciente', 'Claude Monet', 1, 1, 6, 1, 2, 1872, 'Vista matinal del puerto de Le Havre cuya pincelada suelta y estudio cromático dieron nombre al movimiento impresionista.', 48.00, 63.00, NULL, 0, NULL, '/images/obras/impresion-sol-naciente.jpg', 'Vista principal de Impresión, sol naciente'),
('El beso', 'Gustav Klimt', 1, 1, 8, 1, 2, 1908, 'Pintura simbolista de la época dorada de Klimt, elaborada con pigmentos al óleo y detalles geométricos luminosos.', 180.00, 180.00, NULL, 0, NULL, '/images/obras/el-beso.jpg', 'Vista principal de El beso'),
('La ronda de noche', 'Rembrandt van Rijn', 1, 1, 2, 14, 2, 1642, 'Retrato colectivo de la milicia cívica de Ámsterdam célebre por su dinamismo teatral y contraste de luces y sombras.', 363.00, 437.00, NULL, 0, NULL, '/images/obras/ronda-de-noche.jpg', 'Vista principal de La ronda de noche'),
('Campo de trigo con cipreses', 'Vincent van Gogh', 1, 1, 7, 1, 2, 1889, 'Paisaje provenzal de trazo enérgico donde los trigales dorados dialogan con las nubes arremolinadas y los cipreses.', 73.20, 93.40, NULL, 0, NULL, '/images/obras/campo-trigo-cipreses.jpg', 'Archivo Open Access Met Museum — Campo de trigo con cipreses'),
('La gran ola de Kanagawa', 'Katsushika Hokusai', 4, 15, 8, 1, 2, 1831, 'Estampa ukiyo-e japonesa donde una monumental cresta marina en azul de Prusia enmarca al monte Fuji en el horizonte.', 25.70, 37.90, NULL, 1, 1450.00, '/images/obras/gran-ola-kanagawa.jpg', 'Archivo Open Access Met Museum — La gran ola de Kanagawa'),
('El pensador', 'Auguste Rodin', 2, 10, 6, 1, 2, 1880, 'Escultura emblemática en bronce fundido que encarna la concentración intelectual y la fuerza anatómica.', 186.00, 98.00, 140.00, 0, NULL, '/images/obras/el-pensador.jpg', 'Archivo Open Access Met Museum — El pensador en bronce'),
('Vista de Toledo', 'El Greco', 1, 1, 2, 1, 2, 1599, 'Paisaje dramático de la ciudad de Toledo bajo un cielo tormentoso de verdes intensos y azules eléctricos.', 121.30, 108.60, NULL, 0, NULL, '/images/obras/vista-de-toledo.jpg', 'Archivo Open Access Met Museum — Vista de Toledo'),
('La clase de danza', 'Edgar Degas', 1, 1, 6, 1, 2, 1874, 'Escena luminosa de ensayo de ballet en la Ópera de París con encuadre asimétrico y estudio del movimiento.', 83.50, 77.20, NULL, 0, NULL, '/images/obras/clase-de-danza.jpg', 'Archivo Open Access Met Museum — La clase de danza'),
('Perseo con la cabeza de Medusa', 'Antonio Canova', 2, 11, 3, 1, 2, 1804, 'Escultura neoclásica tallada en mármol blanco con equilibrio anatómico inspirado en la estatuaria clásica grecorromana.', 242.60, 191.80, 102.90, 0, NULL, '/images/obras/perseo-medusa.jpg', 'Archivo Open Access Met Museum — Perseo con la cabeza de Medusa'),
('El caminante sobre el mar de nubes', 'Caspar David Friedrich', 1, 1, 4, 1, 2, 1818, 'Ícono del romanticismo alemán que sitúa a un viajero solitario frente a cumbres montañosas cubiertas de niebla.', 94.80, 74.80, NULL, 1, 890.00, '/images/obras/caminante-niebla.jpg', 'Vista principal de El caminante sobre el mar de nubes');

DECLARE @tit VARCHAR(200), @aNom VARCHAR(120), @cat INT, @tec INT, @mov INT, @est INT, @mon INT, @anio SMALLINT,
        @desc VARCHAR(1000), @alto DECIMAL(8,2), @ancho DECIMAL(8,2), @prof DECIMAL(8,2), @venta BIT, @prec DECIMAL(12,2),
        @iUrl VARCHAR(255), @iDesc VARCHAR(200);
DECLARE curObras CURSOR LOCAL FOR SELECT titulo, nombre_artistico, id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, img_url, img_desc FROM #ObrasReales;
OPEN curObras;
FETCH NEXT FROM curObras INTO @tit, @aNom, @cat, @tec, @mov, @est, @mon, @anio, @desc, @alto, @ancho, @prof, @venta, @prec, @iUrl, @iDesc;
WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (@cat, @tec, @mov, @est, @mon, @tit, @anio, @desc, @alto, @ancho, @prof, @venta, @prec, '2025-08-01', 1);
    DECLARE @newObraId INT = SCOPE_IDENTITY();
    DECLARE @idArt INT = (SELECT TOP 1 id_persona FROM dbo.artista WHERE nombre_artistico = @aNom);
    IF @idArt IS NOT NULL INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@newObraId, @idArt, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (@newObraId, 'imagen', @iUrl, @iDesc, 1);
    FETCH NEXT FROM curObras INTO @tit, @aNom, @cat, @tec, @mov, @est, @mon, @anio, @desc, @alto, @ancho, @prof, @venta, @prec, @iUrl, @iDesc;
END
CLOSE curObras;
DEALLOCATE curObras;
DROP TABLE #ObrasReales;
GO

PRINT 'Base de datos museo_virtual creada, comentada, con vistas y poblada con datos reales exitosamente.';
GO
