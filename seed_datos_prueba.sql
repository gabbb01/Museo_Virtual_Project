-- ============================================================================
-- SCRIPT IDEMPOTENTE DE DATOS DE PRUEBA REALISTAS - MUSEO VIRTUAL
-- Ejecutar sobre una base de datos [museo_virtual] ya creada (no elimina datos)
-- Incluye:
--   - Usuario administrador: correo/usuario = 'admin', contraseña = 'admin123'
--   - Visitante/cliente adicional: 'valeria.nunez@correo.com' ('Visitante123!')
--   - Obras de prueba en USD, en cuarentena, baja temporal, inactiva y vendida
--   - Exposición finalizada y eventos con cupo lleno / cancelado / finalizado
--   - Orden cancelada previa y orden pendiente con pago parcial para probar SPs
-- ============================================================================
USE [museo_virtual];
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
SET NOCOUNT ON;

-- 1. Usuario admin (contraseña: admin123) y visitante Valeria
IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE correo = 'admin')
BEGIN
    DECLARE @idAdminPersona INT;
    SELECT @idAdminPersona = id_persona FROM dbo.persona WHERE identificacion = '0801-1990-12345';

    IF @idAdminPersona IS NULL
    BEGIN
        INSERT INTO dbo.persona (id_ciudad, pnombre, snombre, papellido, sapellido, identificacion, fecha_nacimiento, telefono, direccion)
        VALUES (1, 'Eduardo', 'Antonio', 'Morales', 'Castillo', '0801-1990-12345', '1990-02-14', '9900-1122', 'Colonia Palmira, Edificio Lucem #101, Tegucigalpa');
        SET @idAdminPersona = SCOPE_IDENTITY();
    END

    INSERT INTO dbo.usuario (id_persona, id_rol, correo, contrasena_hash, activo)
    VALUES (@idAdminPersona, 1, 'admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.cliente WHERE id_persona = @idAdminPersona)
    BEGIN
        INSERT INTO dbo.cliente (id_persona, rtn, direccion_envio)
        VALUES (@idAdminPersona, '08011990123450', 'Colonia Palmira, Edificio Lucem #101, Tegucigalpa');
    END

    INSERT INTO dbo.bitacora_acceso (id_usuario, ip_origen, accion, exitoso)
    VALUES (@idAdminPersona, '192.168.10.200', 'LOGIN', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE correo = 'valeria.nunez@correo.com')
BEGIN
    DECLARE @idValeriaPersona INT;
    SELECT @idValeriaPersona = id_persona FROM dbo.persona WHERE identificacion = '0501-1997-08844';

    IF @idValeriaPersona IS NULL
    BEGIN
        INSERT INTO dbo.persona (id_ciudad, pnombre, snombre, papellido, sapellido, identificacion, fecha_nacimiento, telefono, direccion)
        VALUES (2, 'Valeria', 'Patricia', 'Núñez', 'Rivera', '0501-1997-08844', '1997-08-25', '9812-3344', 'Colonia Jardines del Valle, 4ta Calle, San Pedro Sula');
        SET @idValeriaPersona = SCOPE_IDENTITY();
    END

    INSERT INTO dbo.usuario (id_persona, id_rol, correo, contrasena_hash, activo)
    VALUES (@idValeriaPersona, 5, 'valeria.nunez@correo.com', 'd1aef26a400e3633e304cca154fb7d16b8236ea986a4276056a7d21a1cee533e', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.cliente WHERE id_persona = @idValeriaPersona)
    BEGIN
        INSERT INTO dbo.cliente (id_persona, rtn, direccion_envio)
        VALUES (@idValeriaPersona, '05011997088441', 'Colonia Jardines del Valle, 4ta Calle, San Pedro Sula');
    END

    INSERT INTO dbo.bitacora_acceso (id_usuario, ip_origen, accion, exitoso)
    VALUES (@idValeriaPersona, '192.168.10.201', 'LOGIN', 0),
           (@idValeriaPersona, '192.168.10.201', 'LOGIN', 1);
END
GO

-- 2. Obras adicionales realistas
IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Brisa de Utila')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 1, 6, 1, 2, 'Brisa de Utila', 2023, 'Marina en tonos cobalto y espuma blanca frente al cayo sur de Utila.', 75.00, 105.00, NULL, 1, 650.00, '2025-06-10', 1);
    DECLARE @idObra1 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra1, 28, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra1, 'imagen', 'https://cdn.lucem.hn/obras/brisa-de-utila-hd.jpg', 'Fotografía principal en alta resolución', 1),
    (@idObra1, 'video', 'https://cdn.lucem.hn/obras/brisa-de-utila-detalle.mp4', 'Detalle de textura al óleo', 0);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Monolito del Sur')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (2, 10, 15, 2, 2, 'Monolito del Sur', 2021, 'Escultura contemporánea en bronce cepillado inspirada en estelas del Pacífico.', 82.00, 34.00, 32.00, 1, 1200.00, '2025-06-15', 1);
    DECLARE @idObra2 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra2, 27, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra2, 'imagen', 'https://cdn.lucem.hn/obras/monolito-del-sur-hd.jpg', 'Vista frontal en bronce cepillado', 1),
    (@idObra2, 'modelo_3d', 'https://cdn.lucem.hn/obras/monolito-del-sur.glb', 'Modelo 3D interactivo 360°', 0);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Boceto del Ferrocarril')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (5, 15, 5, 1, 1, 'Boceto del Ferrocarril', 1984, 'Tinta china y aguada sepia sobre antigua estación ferroviaria de La Ceiba.', 42.00, 58.00, NULL, 1, 8200.00, '2025-06-20', 1);
    DECLARE @idObra3 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra3, 25, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra3, 'imagen', 'https://cdn.lucem.hn/obras/boceto-ferrocarril-hd.jpg', 'Digitalización sobre papel algodón', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Mapa Antiguo de Tegucigalpa')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (4, 6, 3, 13, 1, 'Mapa Antiguo de Tegucigalpa', 1912, 'Grabado cartográfico histórico en aislamiento ambiental preventivo.', 60.00, 85.00, NULL, 0, NULL, '2025-06-25', 1);
    DECLARE @idObra4 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra4, 39, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra4, 'imagen', 'https://cdn.lucem.hn/obras/mapa-tegucigalpa-1912.jpg', 'Registro documental de archivo', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Retrato de la Plaza Central')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 3, 5, 15, 1, 'Retrato de la Plaza Central', 1996, 'Acuarela retirada temporalmente de sala para cambio de montaje y enmarcado.', 50.00, 65.00, NULL, 0, NULL, '2025-07-01', 1);
    DECLARE @idObra5 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra5, 17, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra5, 'imagen', 'https://cdn.lucem.hn/obras/plaza-central-hd.jpg', 'Vista general de acuarela', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Estudio Cromático (Archivado)')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 2, 14, 3, 1, 'Estudio Cromático (Archivado)', 2010, 'Boceto de reserva archivado fuera del catálogo público.', 40.00, 50.00, NULL, 0, NULL, '2025-07-05', 0);
    DECLARE @idObra6 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra6, 44, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra6, 'imagen', 'https://cdn.lucem.hn/obras/estudio-cromatico.jpg', 'Registro interno de bodega', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Crepúsculo en Tela')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 1, 6, 1, 1, 'Crepúsculo en Tela', 2022, 'Óleo sobre lienzo de playa caribeña al caer la tarde.', 65.00, 90.00, NULL, 1, 11200.00, '2025-07-10', 1);
    DECLARE @idObra7 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra7, 16, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra7, 'imagen', 'https://cdn.lucem.hn/obras/crepusculo-en-tela-hd.jpg', 'Vista principal', 1);
END
GO

-- 3. Exposición finalizada y eventos de prueba (cupo lleno, cancelado, finalizado)
IF NOT EXISTS (SELECT 1 FROM dbo.exposicion WHERE titulo = 'Retrospectiva de Arte Sacro 2025')
BEGIN
    INSERT INTO dbo.exposicion (id_sala, titulo, descripcion, fecha_inicio, fecha_fin, es_permanente, estado)
    VALUES (9, 'Retrospectiva de Arte Sacro 2025', 'Muestra concluida de imaginería y pintura colonial centroamericana.', DATEADD(MONTH, -8, CAST(GETDATE() AS DATE)), DATEADD(MONTH, -4, CAST(GETDATE() AS DATE)), 0, 'finalizada');
    DECLARE @idExpoFin INT = SCOPE_IDENTITY();
    INSERT INTO dbo.exposicion_curador (id_exposicion, id_curador) VALUES (@idExpoFin, 50);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.evento WHERE titulo = 'Conversatorio íntimo: Grabado Contemporáneo')
BEGIN
    INSERT INTO dbo.evento (id_tipo_evento, id_exposicion, titulo, descripcion, fecha_hora_inicio, fecha_hora_fin, cupo_maximo, enlace_transmision, estado)
    VALUES (5, 8, 'Conversatorio íntimo: Grabado Contemporáneo', 'Sesión exclusiva de aforo reducido (cupo lleno para pruebas de validación).', DATEADD(DAY, 12, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 12, SYSDATETIME())), 2, 'https://stream.lucem.hn/live/grabado-intimo', 'programado');
    DECLARE @idEvLleno INT = SCOPE_IDENTITY();

    IF NOT EXISTS (SELECT 1 FROM dbo.entrada WHERE codigo_qr = 'QR-LUCEM-CUPO-000001')
        INSERT INTO dbo.entrada (id_tipo_entrada, id_usuario, id_exposicion, id_evento, codigo_qr, fecha_visita, usada)
        VALUES (1, 1, 8, @idEvLleno, 'QR-LUCEM-CUPO-000001', DATEADD(DAY, 12, CAST(GETDATE() AS DATE)), 0);

    IF NOT EXISTS (SELECT 1 FROM dbo.entrada WHERE codigo_qr = 'QR-LUCEM-CUPO-000002')
        INSERT INTO dbo.entrada (id_tipo_entrada, id_usuario, id_exposicion, id_evento, codigo_qr, fecha_visita, usada)
        VALUES (2, 2, 8, @idEvLleno, 'QR-LUCEM-CUPO-000002', DATEADD(DAY, 12, CAST(GETDATE() AS DATE)), 0);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.evento WHERE titulo = 'Taller de escultura en vivo (Reprogramado)')
BEGIN
    INSERT INTO dbo.evento (id_tipo_evento, id_exposicion, titulo, descripcion, fecha_hora_inicio, fecha_hora_fin, cupo_maximo, enlace_transmision, estado)
    VALUES (3, 4, 'Taller de escultura en vivo (Reprogramado)', 'Sesión cancelada por agenda del maestro escultor.', DATEADD(DAY, 16, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(DAY, 16, SYSDATETIME())), 30, 'https://stream.lucem.hn/live/escultura-cancelada', 'cancelado');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.evento WHERE titulo = 'Jornada Inaugural: Arte Sacro 2025')
BEGIN
    DECLARE @idExpoSacro INT = (SELECT TOP 1 id_exposicion FROM dbo.exposicion WHERE titulo = 'Retrospectiva de Arte Sacro 2025');
    INSERT INTO dbo.evento (id_tipo_evento, id_exposicion, titulo, descripcion, fecha_hora_inicio, fecha_hora_fin, cupo_maximo, enlace_transmision, estado)
    VALUES (1, @idExpoSacro, 'Jornada Inaugural: Arte Sacro 2025', 'Evento de apertura de la temporada anterior ya finalizado.', DATEADD(MONTH, -8, SYSDATETIME()), DATEADD(HOUR, 2, DATEADD(MONTH, -8, SYSDATETIME())), 120, 'https://stream.lucem.hn/live/arte-sacro-2025', 'finalizado');
END
GO

-- 4. Órdenes de prueba para 'admin' y 'Valeria'
DECLARE @idAdmin INT = (SELECT id_persona FROM dbo.usuario WHERE correo = 'admin');
DECLARE @idValeria INT = (SELECT id_persona FROM dbo.usuario WHERE correo = 'valeria.nunez@correo.com');
DECLARE @idObraUtila INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Brisa de Utila');
DECLARE @idObraFerro INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Boceto del Ferrocarril');
DECLARE @idObraTela INT = (SELECT id_obra FROM dbo.obra WHERE titulo = 'Crepúsculo en Tela');
DECLARE @idEstCancelada INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Cancelada por Cliente');
DECLARE @idEstPendiente INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Pendiente de Pago');
DECLARE @idEstPagada INT = (SELECT id_estado_orden FROM dbo.estado_orden WHERE nombre = 'Pagada');

IF @idValeria IS NOT NULL AND @idObraUtila IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.detalle_orden d INNER JOIN dbo.orden_compra o ON d.id_orden = o.id_orden WHERE d.id_obra = @idObraUtila AND o.id_cliente = @idValeria)
BEGIN
    INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
    VALUES (@idValeria, @idEstCancelada, 2, 650.00, 97.50, 747.50);
    INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
    VALUES (SCOPE_IDENTITY(), @idObraUtila, 1, 650.00);
END

IF @idAdmin IS NOT NULL AND @idObraFerro IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.detalle_orden d INNER JOIN dbo.orden_compra o ON d.id_orden = o.id_orden WHERE d.id_obra = @idObraFerro AND o.id_cliente = @idAdmin)
BEGIN
    INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
    VALUES (@idAdmin, @idEstPendiente, 1, 8200.00, 1230.00, 9430.00);
    DECLARE @idOrdAdmin INT = SCOPE_IDENTITY();
    INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
    VALUES (@idOrdAdmin, @idObraFerro, 1, 8200.00);
    INSERT INTO dbo.pago (id_orden, id_metodo_pago, monto, referencia, estado)
    VALUES (@idOrdAdmin, 1, 4715.00, 'REF-LUCEM-ADMIN01', 'aprobado');
END

IF @idValeria IS NOT NULL AND @idObraTela IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.detalle_orden d INNER JOIN dbo.orden_compra o ON d.id_orden = o.id_orden WHERE d.id_obra = @idObraTela AND o.id_cliente = @idValeria)
BEGIN
    INSERT INTO dbo.orden_compra (id_cliente, id_estado_orden, id_moneda, subtotal, impuesto, total)
    VALUES (@idValeria, @idEstPagada, 1, 11200.00, 1680.00, 12880.00);
    DECLARE @idOrdVal INT = SCOPE_IDENTITY();
    INSERT INTO dbo.detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
    VALUES (@idOrdVal, @idObraTela, 1, 11200.00);
    INSERT INTO dbo.pago (id_orden, id_metodo_pago, monto, referencia, estado)
    VALUES (@idOrdVal, 4, 12880.00, 'REF-LUCEM-VAL001', 'aprobado');
END
GO

PRINT 'Datos de prueba realistas y usuario admin (contraseña: admin123) aplicados correctamente.';
GO
