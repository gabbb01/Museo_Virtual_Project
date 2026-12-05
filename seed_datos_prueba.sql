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
    (@idObra1, 'imagen', '/images/obras/marina-1.jpg', 'Fotografía principal en alta resolución', 1),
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
    (@idObra2, 'imagen', '/images/obras/estela-maya.jpg', 'Vista frontal en bronce cepillado', 1),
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
    (@idObra3, 'imagen', '/images/obras/grabado-5.jpg', 'Digitalización sobre papel algodón', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Mapa Antiguo de Tegucigalpa')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (4, 6, 3, 13, 1, 'Mapa Antiguo de Tegucigalpa', 1912, 'Grabado cartográfico histórico en aislamiento ambiental preventivo.', 60.00, 85.00, NULL, 0, NULL, '2025-06-25', 1);
    DECLARE @idObra4 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra4, 39, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra4, 'imagen', '/images/obras/grabado-6.jpg', 'Registro documental de archivo', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Retrato de la Plaza Central')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 3, 5, 15, 1, 'Retrato de la Plaza Central', 1996, 'Acuarela retirada temporalmente de sala para cambio de montaje y enmarcado.', 50.00, 65.00, NULL, 0, NULL, '2025-07-01', 1);
    DECLARE @idObra5 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra5, 17, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra5, 'imagen', '/images/obras/acuarela-1.jpg', 'Vista general de acuarela', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Estudio Cromático (Archivado)')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 2, 14, 3, 1, 'Estudio Cromático (Archivado)', 2010, 'Boceto de reserva archivado fuera del catálogo público.', 40.00, 50.00, NULL, 0, NULL, '2025-07-05', 0);
    DECLARE @idObra6 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra6, 44, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra6, 'imagen', '/images/obras/impresion-sol-naciente.jpg', 'Registro interno de bodega', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = 'Crepúsculo en Tela')
BEGIN
    INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
    VALUES (1, 1, 6, 1, 1, 'Crepúsculo en Tela', 2022, 'Óleo sobre lienzo de playa caribeña al caer la tarde.', 65.00, 90.00, NULL, 1, 11200.00, '2025-07-10', 1);
    DECLARE @idObra7 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@idObra7, 16, 'Autor');
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES
    (@idObra7, 'imagen', '/images/obras/marina-2.jpg', 'Vista principal', 1);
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

-- 5. Reemplazar URLs de ejemplo de cdn.lucem.hn por imágenes reales locales y asegurar 16 obras maestras reales
UPDATE dbo.obra_multimedia SET url = '/images/obras/paisaje-1.jpg' WHERE id_obra = 1 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/acuarela-1.jpg' WHERE id_obra = 2 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/talla-madera-figura.jpg' WHERE id_obra = 3 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/estela-maya.jpg' WHERE id_obra = 4 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/paisaje-2.jpg' WHERE id_obra = 5 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/marina-1.jpg' WHERE id_obra = 6 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/bronce-edad.jpg' WHERE id_obra = 7 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/paisaje-3.jpg' WHERE id_obra = 8 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/foto-1.jpg' WHERE id_obra = 9 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/dibujo-1.jpg' WHERE id_obra = 10 AND tipo = 'imagen';
UPDATE dbo.obra_multimedia SET url = '/images/obras/paisaje-4.jpg' WHERE id_obra = 11 AND tipo = 'imagen';
IF NOT EXISTS (SELECT 1 FROM dbo.obra_multimedia WHERE id_obra = 12 AND tipo = 'imagen') AND EXISTS (SELECT 1 FROM dbo.obra WHERE id_obra = 12)
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (12, 'imagen', '/images/obras/columna-prehispanica.jpg', 'Captura principal de Estela del Tiempo', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.obra_multimedia WHERE id_obra = 37 AND tipo = 'imagen') AND EXISTS (SELECT 1 FROM dbo.obra WHERE id_obra = 37)
    INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (37, 'imagen', '/images/obras/orbe-mesoamericano.jpg', 'Vista principal de Orbe Mesoamericano', 1);
GO

CREATE TABLE #ArtistasRealesSeed (
    pnombre VARCHAR(45), papellido VARCHAR(45), identificacion VARCHAR(20), id_ciudad INT, id_pais INT,
    nombre_artistico VARCHAR(120), fecha_fallecimiento DATE, biografia VARCHAR(1000)
);
INSERT INTO #ArtistasRealesSeed VALUES
('Vincent',    'van Gogh',      'ART-HIST-001', 12, 10, 'Vincent van Gogh',       '1890-07-29', 'Pintor neerlandés, figura central del postimpresionismo.'),
('Leonardo',   'da Vinci',      'ART-HIST-002', 13, 11, 'Leonardo da Vinci',      '1519-05-02', 'Polímata del Renacimiento italiano autor de La Gioconda.'),
('Johannes',   'Vermeer',       'ART-HIST-003', 12, 10, 'Johannes Vermeer',       '1675-12-15', 'Maestro del Siglo de Oro neerlandés célebre por sus escenas de interior.'),
('Sandro',     'Botticelli',    'ART-HIST-004', 13, 11, 'Sandro Botticelli',      '1510-05-17', 'Pintor del Quattrocento florentino autor de obras mitológicas emblemáticas.'),
('Edvard',     'Munch',         'ART-HIST-005', 14, 12, 'Edvard Munch',           '1944-01-23', 'Pintor y grabador noruego pionero del expresionismo moderno.'),
('Diego',      'Velázquez',     'ART-HIST-006', 11, 9,  'Diego Velázquez',        '1660-08-06', 'Máximo exponente del Barroco español.'),
('Claude',     'Monet',         'ART-HIST-007', 12, 10, 'Claude Monet',           '1926-12-05', 'Pintor francés fundador del impresionismo.'),
('Gustav',     'Klimt',         'ART-HIST-008', 14, 12, 'Gustav Klimt',           '1918-02-06', 'Pintor simbolista austriaco referente del modernismo vienés.'),
('Rembrandt',  'van Rijn',      'ART-HIST-009', 12, 10, 'Rembrandt van Rijn',     '1669-10-04', 'Maestro barroco neerlandés del claroscuro.'),
('Katsushika', 'Hokusai',       'ART-HIST-010', NULL,14,'Katsushika Hokusai',    '1849-05-10', 'Maestro japonés del grabado ukiyo-e.'),
('Auguste',    'Rodin',         'ART-HIST-011', 12, 10, 'Auguste Rodin',          '1917-11-17', 'Escultor francés considerado el padre de la escultura moderna.'),
('Doménikos',  'Theotokópoulos','ART-HIST-012', 11, 9,  'El Greco',               '1614-04-07', 'Pintor del Renacimiento tardío y manierismo español.'),
('Edgar',      'Degas',         'ART-HIST-013', 12, 10, 'Edgar Degas',            '1917-09-27', 'Pintor y escultor francés vinculado al impresionismo.'),
('Antonio',    'Canova',        'ART-HIST-014', 13, 11, 'Antonio Canova',         '1822-10-13', 'Escultor italiano máximo representante del neoclasicismo europeo.'),
('Caspar',     'Friedrich',     'ART-HIST-015', 14, 12, 'Caspar David Friedrich', '1840-05-07', 'Pintor paisajista alemán emblemático del romanticismo.');

DECLARE @pn VARCHAR(45), @pa VARCHAR(45), @id VARCHAR(20), @ic INT, @ip INT, @na VARCHAR(120), @ff DATE, @bi VARCHAR(1000);
DECLARE curA CURSOR LOCAL FOR SELECT pnombre, papellido, identificacion, id_ciudad, id_pais, nombre_artistico, fecha_fallecimiento, biografia FROM #ArtistasRealesSeed;
OPEN curA;
FETCH NEXT FROM curA INTO @pn, @pa, @id, @ic, @ip, @na, @ff, @bi;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.artista WHERE nombre_artistico = @na)
    BEGIN
        DECLARE @idP INT = (SELECT id_persona FROM dbo.persona WHERE identificacion = @id);
        IF @idP IS NULL BEGIN INSERT INTO dbo.persona (id_ciudad, pnombre, papellido, identificacion) VALUES (@ic, @pn, @pa, @id); SET @idP = SCOPE_IDENTITY(); END
        INSERT INTO dbo.artista (id_persona, id_pais, nombre_artistico, fecha_fallecimiento, biografia) VALUES (@idP, @ip, @na, @ff, @bi);
    END
    FETCH NEXT FROM curA INTO @pn, @pa, @id, @ic, @ip, @na, @ff, @bi;
END
CLOSE curA;
DEALLOCATE curA;
DROP TABLE #ArtistasRealesSeed;

CREATE TABLE #ObrasRealesSeed (
    titulo VARCHAR(200), nombre_artistico VARCHAR(120), id_categoria INT, id_tecnica INT, id_movimiento INT,
    id_estado_conservacion INT, id_moneda INT, anio_creacion SMALLINT, descripcion VARCHAR(1000),
    alto_cm DECIMAL(8,2), ancho_cm DECIMAL(8,2), profundidad_cm DECIMAL(8,2), en_venta BIT, precio DECIMAL(12,2),
    img_url VARCHAR(255), img_desc VARCHAR(200)
);
INSERT INTO #ObrasRealesSeed VALUES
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

DECLARE @t VARCHAR(200), @an VARCHAR(120), @c INT, @te INT, @m INT, @es INT, @mo INT, @ani SMALLINT, @de VARCHAR(1000), @al DECIMAL(8,2), @anc DECIMAL(8,2), @pr DECIMAL(8,2), @ev BIT, @pre DECIMAL(12,2), @iu VARCHAR(255), @idsc VARCHAR(200);
DECLARE curO CURSOR LOCAL FOR SELECT titulo, nombre_artistico, id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, img_url, img_desc FROM #ObrasRealesSeed;
OPEN curO;
FETCH NEXT FROM curO INTO @t, @an, @c, @te, @m, @es, @mo, @ani, @de, @al, @anc, @pr, @ev, @pre, @iu, @idsc;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.obra WHERE titulo = @t)
    BEGIN
        INSERT INTO dbo.obra (id_categoria, id_tecnica, id_movimiento, id_estado_conservacion, id_moneda, titulo, anio_creacion, descripcion, alto_cm, ancho_cm, profundidad_cm, en_venta, precio, fecha_ingreso, activa)
        VALUES (@c, @te, @m, @es, @mo, @t, @ani, @de, @al, @anc, @pr, @ev, @pre, '2025-08-01', 1);
        DECLARE @newId INT = SCOPE_IDENTITY();
        DECLARE @aid INT = (SELECT TOP 1 id_persona FROM dbo.artista WHERE nombre_artistico = @an);
        IF @aid IS NOT NULL INSERT INTO dbo.obra_artista (id_obra, id_artista, rol_artista) VALUES (@newId, @aid, 'Autor');
        INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) VALUES (@newId, 'imagen', @iu, @idsc, 1);
    END
    FETCH NEXT FROM curO INTO @t, @an, @c, @te, @m, @es, @mo, @ani, @de, @al, @anc, @pr, @ev, @pre, @iu, @idsc;
END
CLOSE curO;
DEALLOCATE curO;
DROP TABLE #ObrasRealesSeed;
GO

PRINT 'Datos de prueba realistas y usuario admin (contraseña: admin123) aplicados correctamente.';
GO