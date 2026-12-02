USE [museo_virtual]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ============================================================================
-- PROCEDIMIENTOS ALMACENADOS - MUSEO VIRTUAL
-- Estilo basado en SP_MATRICULA_3PAC26 (24 de noviembre)
--
-- PARAMETRO  = p   (pn = numérico, pc = texto, pd = fecha)
-- VARIABLES  = v   (vn = numérico, vc = texto, vd = fecha)
--
-- Convención de salida (igual que el ejemplo):
--   @pnTipoMensaje = 0  -> operación exitosa
--   @pnTipoMensaje = 1  -> ocurrió un error de validación
--   @pcMensaje          -> descripción del resultado
--
-- LISTA DE PROCEDIMIENTOS
--   1. SP_COMPRAR_ENTRADA
--   2. SP_REGISTRAR_VALORACION
--   3. SP_AGREGAR_OBRA_EXPOSICION
--   4. SP_CREAR_ORDEN_COMPRA
--   5. SP_REGISTRAR_PAGO
-- ============================================================================


-- ============================================================================
-- 1. SP_COMPRAR_ENTRADA
-- Un usuario compra una entrada para una exposición (y opcionalmente un evento).
--
-- VALIDACIONES
--   1. Validar que el usuario exista y esté activo.
--   2. Validar que el tipo de entrada exista.
--   3. Validar que la exposición exista y no esté finalizada.
--   4. Validar la fecha de visita (no pasada y dentro del rango de la exposición).
--   5. Validar el evento (si se indica): pertenece a la exposición y está programado.
--   6. Validar el cupo del evento.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[SP_COMPRAR_ENTRADA]
	@pnIdUsuario		INT,
	@pnIdTipoEntrada	INT,
	@pnIdExposicion		INT,
	@pnIdEvento			INT,			-- enviar NULL si no aplica
	@pdFechaVisita		DATE,
	@pnIdEntrada		INT OUTPUT,
	@pnTipoMensaje		INT OUTPUT,
	@pcMensaje			VARCHAR(100) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vnConteo INT;
	DECLARE @vcEstadoExpo VARCHAR(20);
	DECLARE @vdInicioExpo DATE;
	DECLARE @vdFinExpo DATE;
	DECLARE @vbPermanente BIT;
	DECLARE @vnIdExpoEvento INT;
	DECLARE @vcEstadoEvento VARCHAR(20);
	DECLARE @vnCupoMaximo INT;
	DECLARE @vnEntradasVendidas INT;

	SET @pnIdEntrada = NULL;

	--1. Validar usuario activo
	SELECT @vnConteo = COUNT(*) FROM usuario
	WHERE id_persona = @pnIdUsuario
	AND activo = 1;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;--OCURRIÓ ERROR
		SET @pcMensaje = 'Usuario no existe o está inactivo';
		RETURN;
	END

	--2. Validar tipo de entrada
	SELECT @vnConteo = COUNT(*) FROM tipo_entrada
	WHERE id_tipo_entrada = @pnIdTipoEntrada;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'El tipo de entrada no existe';
		RETURN;
	END

	--3. Validar exposición
	SELECT @vcEstadoExpo = estado,
		   @vdInicioExpo = fecha_inicio,
		   @vdFinExpo = fecha_fin,
		   @vbPermanente = es_permanente
	FROM exposicion
	WHERE id_exposicion = @pnIdExposicion;

	IF @vcEstadoExpo IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La exposición no existe';
		RETURN;
	END

	IF @vcEstadoExpo = 'finalizada'
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La exposición ya finalizó';
		RETURN;
	END

	--4. Validar fecha de visita
	IF @pdFechaVisita IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La fecha de visita es obligatoria';
		RETURN;
	END

	IF @pdFechaVisita < CAST(GETDATE() AS DATE)
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La fecha de visita no puede ser anterior a hoy';
		RETURN;
	END

	IF @pdFechaVisita < @vdInicioExpo
	OR (@vbPermanente = 0 AND @vdFinExpo IS NOT NULL AND @pdFechaVisita > @vdFinExpo)
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La fecha está fuera del rango de la exposición';
		RETURN;
	END

	--5 y 6. Validar evento y cupo (solo si se envió un evento)
	IF @pnIdEvento IS NOT NULL
	BEGIN
		SELECT @vnIdExpoEvento = id_exposicion,
			   @vcEstadoEvento = estado,
			   @vnCupoMaximo = cupo_maximo
		FROM evento
		WHERE id_evento = @pnIdEvento;

		IF @vcEstadoEvento IS NULL
		BEGIN
			SET @pnTipoMensaje = 1;
			SET @pcMensaje = 'El evento no existe';
			RETURN;
		END

		IF @vnIdExpoEvento IS NOT NULL AND @vnIdExpoEvento <> @pnIdExposicion
		BEGIN
			SET @pnTipoMensaje = 1;
			SET @pcMensaje = 'El evento no pertenece a la exposición';
			RETURN;
		END

		IF @vcEstadoEvento <> 'programado'
		BEGIN
			SET @pnTipoMensaje = 1;
			SET @pcMensaje = 'El evento no está disponible para la venta';
			RETURN;
		END

		SELECT @vnEntradasVendidas = COUNT(*) FROM entrada
		WHERE id_evento = @pnIdEvento;

		IF @vnCupoMaximo IS NOT NULL AND @vnEntradasVendidas >= @vnCupoMaximo
		BEGIN
			SET @pnTipoMensaje = 1;
			SET @pcMensaje = 'No hay cupos disponibles en el evento';
			RETURN;
		END
	END

	---terminar validaciones

	INSERT INTO entrada (id_tipo_entrada, id_usuario, id_exposicion, id_evento, codigo_qr, fecha_compra, fecha_visita, usada)
	VALUES (@pnIdTipoEntrada, @pnIdUsuario, @pnIdExposicion, @pnIdEvento,
			REPLACE(CAST(NEWID() AS VARCHAR(36)), '-', ''), SYSDATETIME(), @pdFechaVisita, 0);

	SET @pnIdEntrada = SCOPE_IDENTITY();
	SET @pnTipoMensaje = 0;
	SET @pcMensaje = 'Entrada generada correctamente';
END
GO

/* PRUEBA
DECLARE @id INT, @tipo INT, @msg VARCHAR(100);
EXEC SP_COMPRAR_ENTRADA 1, 1, 1, NULL, '2026-12-10', @id OUTPUT, @tipo OUTPUT, @msg OUTPUT;
SELECT @id AS IdEntrada, @tipo AS TipoMensaje, @msg AS Mensaje;
*/


-- ============================================================================
-- 2. SP_REGISTRAR_VALORACION
-- Un usuario califica (1 a 5) y comenta una obra.
--
-- VALIDACIONES
--   1. Validar que el usuario exista y esté activo.
--   2. Validar que la obra exista y esté activa.
--   3. Validar que la puntuación esté entre 1 y 5.
--   4. Validar que el usuario no haya valorado ya esa obra.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[SP_REGISTRAR_VALORACION]
	@pnIdUsuario	INT,
	@pnIdObra		INT,
	@pnPuntuacion	INT,
	@pcComentario	VARCHAR(1000),
	@pnTipoMensaje	INT OUTPUT,
	@pcMensaje		VARCHAR(100) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vnConteo INT;

	--1. Validar usuario activo
	SELECT @vnConteo = COUNT(*) FROM usuario
	WHERE id_persona = @pnIdUsuario
	AND activo = 1;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;--OCURRIÓ ERROR
		SET @pcMensaje = 'Usuario no existe o está inactivo';
		RETURN;
	END

	--2. Validar obra activa
	SELECT @vnConteo = COUNT(*) FROM obra
	WHERE id_obra = @pnIdObra
	AND activa = 1;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra no existe o está inactiva';
		RETURN;
	END

	--3. Validar puntuación
	IF @pnPuntuacion IS NULL OR @pnPuntuacion NOT BETWEEN 1 AND 5
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La puntuación debe estar entre 1 y 5';
		RETURN;
	END

	--4. Validar valoración duplicada
	SELECT @vnConteo = COUNT(*) FROM valoracion
	WHERE id_usuario = @pnIdUsuario
	AND id_obra = @pnIdObra;

	IF @vnConteo > 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'El usuario ya valoró esta obra';
		RETURN;
	END

	---terminar validaciones

	INSERT INTO valoracion (id_usuario, id_obra, puntuacion, comentario, fecha)
	VALUES (@pnIdUsuario, @pnIdObra, @pnPuntuacion, @pcComentario, SYSDATETIME());

	SET @pnTipoMensaje = 0;
	SET @pcMensaje = 'Valoración registrada correctamente';
END
GO

/* PRUEBA
DECLARE @tipo INT, @msg VARCHAR(100);
EXEC SP_REGISTRAR_VALORACION 1, 1, 5, 'Excelente obra', @tipo OUTPUT, @msg OUTPUT;
SELECT @tipo AS TipoMensaje, @msg AS Mensaje;
*/


-- ============================================================================
-- 3. SP_AGREGAR_OBRA_EXPOSICION
-- Un curador agrega una obra a una exposición.
--
-- VALIDACIONES
--   1. Validar que la exposición exista y no esté finalizada.
--   2. Validar que la obra exista y esté activa.
--   3. Validar que la obra no esté ya en la exposición.
--   4. Validar que el estado de conservación permita exhibirla.
--   5. Calcular el orden de visualización (siguiente disponible).
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[SP_AGREGAR_OBRA_EXPOSICION]
	@pnIdExposicion		INT,
	@pnIdObra			INT,
	@pcPosicionEnSala	VARCHAR(50),
	@pnTipoMensaje		INT OUTPUT,
	@pcMensaje			VARCHAR(100) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vnConteo INT;
	DECLARE @vcEstadoExpo VARCHAR(20);
	DECLARE @vcEstadoConservacion VARCHAR(50);
	DECLARE @vnOrden INT;

	--1. Validar exposición
	SELECT @vcEstadoExpo = estado FROM exposicion
	WHERE id_exposicion = @pnIdExposicion;

	IF @vcEstadoExpo IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;--OCURRIÓ ERROR
		SET @pcMensaje = 'La exposición no existe';
		RETURN;
	END

	IF @vcEstadoExpo = 'finalizada'
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'No se pueden agregar obras a una exposición finalizada';
		RETURN;
	END

	--2. Validar obra activa
	SELECT @vcEstadoConservacion = ec.nombre
	FROM obra o
	INNER JOIN estado_conservacion ec ON o.id_estado_conservacion = ec.id_estado_conservacion
	WHERE o.id_obra = @pnIdObra
	AND o.activa = 1;

	IF @vcEstadoConservacion IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra no existe o está inactiva';
		RETURN;
	END

	--3. Validar que no esté repetida
	SELECT @vnConteo = COUNT(*) FROM exposicion_obra
	WHERE id_exposicion = @pnIdExposicion
	AND id_obra = @pnIdObra;

	IF @vnConteo > 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra ya está en la exposición';
		RETURN;
	END

	--4. Validar estado de conservación
	IF @vcEstadoConservacion IN ('En Restauración', 'En Cuarentena', 'Baja Temporal')
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra no puede exhibirse: ' + @vcEstadoConservacion;
		RETURN;
	END

	--5. Siguiente orden de visualización
	SELECT @vnOrden = ISNULL(MAX(orden_visualizacion), 0) + 1
	FROM exposicion_obra
	WHERE id_exposicion = @pnIdExposicion;

	---terminar validaciones

	INSERT INTO exposicion_obra (id_exposicion, id_obra, orden_visualizacion, posicion_en_sala)
	VALUES (@pnIdExposicion, @pnIdObra, @vnOrden, @pcPosicionEnSala);

	SET @pnTipoMensaje = 0;
	SET @pcMensaje = 'Obra agregada en la posición de orden ' + CAST(@vnOrden AS VARCHAR(10));
END
GO

/* PRUEBA
DECLARE @tipo INT, @msg VARCHAR(100);
EXEC SP_AGREGAR_OBRA_EXPOSICION 1, 5, 'Pared norte', @tipo OUTPUT, @msg OUTPUT;
SELECT @tipo AS TipoMensaje, @msg AS Mensaje;
*/


-- ============================================================================
-- 4. SP_CREAR_ORDEN_COMPRA
-- Un cliente compra una obra que está en venta. Crea la orden y su detalle.
--
-- VALIDACIONES
--   1. Validar que el cliente exista.
--   2. Validar que la obra exista, esté activa y en venta con precio y moneda.
--   3. Validar que la obra no esté ya en otra orden vigente.
--   4. Calcular subtotal, impuesto (ISV 15%) y total.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[SP_CREAR_ORDEN_COMPRA]
	@pnIdCliente	INT,
	@pnIdObra		INT,
	@pnIdOrden		INT OUTPUT,
	@pnTipoMensaje	INT OUTPUT,
	@pcMensaje		VARCHAR(100) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vnConteo INT;
	DECLARE @vnPrecio DECIMAL(12,2);
	DECLARE @vnIdMoneda INT;
	DECLARE @vbEnVenta BIT;
	DECLARE @vnIdEstadoPendiente INT;
	DECLARE @vnTasaISV DECIMAL(5,4) = 0.15;
	DECLARE @vnImpuesto DECIMAL(12,2);
	DECLARE @vnTotal DECIMAL(12,2);

	SET @pnIdOrden = NULL;

	--1. Validar cliente
	SELECT @vnConteo = COUNT(*) FROM cliente
	WHERE id_persona = @pnIdCliente;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;--OCURRIÓ ERROR
		SET @pcMensaje = 'El cliente no existe';
		RETURN;
	END

	--2. Validar obra
	SELECT @vnPrecio = precio,
		   @vnIdMoneda = id_moneda,
		   @vbEnVenta = en_venta
	FROM obra
	WHERE id_obra = @pnIdObra
	AND activa = 1;

	IF @vbEnVenta IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra no existe o está inactiva';
		RETURN;
	END

	IF @vbEnVenta = 0 OR @vnPrecio IS NULL OR @vnIdMoneda IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra no está disponible para la venta';
		RETURN;
	END

	--3. Validar que no esté en otra orden vigente
	SELECT @vnConteo = COUNT(*)
	FROM detalle_orden d
	INNER JOIN orden_compra o ON d.id_orden = o.id_orden
	INNER JOIN estado_orden eo ON o.id_estado_orden = eo.id_estado_orden
	WHERE d.id_obra = @pnIdObra
	AND eo.nombre NOT IN ('Cancelada por Cliente', 'Cancelada por Falta de Pago', 'Reembolsada');

	IF @vnConteo > 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La obra ya está incluida en otra orden vigente';
		RETURN;
	END

	SELECT @vnIdEstadoPendiente = id_estado_orden FROM estado_orden
	WHERE nombre = 'Pendiente de Pago';

	IF @vnIdEstadoPendiente IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'No existe el estado Pendiente de Pago en estado_orden';
		RETURN;
	END

	--4. Cálculo de montos
	SET @vnImpuesto = ROUND(@vnPrecio * @vnTasaISV, 2);
	SET @vnTotal = @vnPrecio + @vnImpuesto;

	---terminar validaciones

	BEGIN TRY
		BEGIN TRANSACTION;

		INSERT INTO orden_compra (id_cliente, id_estado_orden, id_moneda, fecha_orden, subtotal, impuesto, total)
		VALUES (@pnIdCliente, @vnIdEstadoPendiente, @vnIdMoneda, SYSDATETIME(), @vnPrecio, @vnImpuesto, @vnTotal);

		SET @pnIdOrden = SCOPE_IDENTITY();

		INSERT INTO detalle_orden (id_orden, id_obra, cantidad, precio_unitario)
		VALUES (@pnIdOrden, @pnIdObra, 1, @vnPrecio);

		COMMIT TRANSACTION;

		SET @pnTipoMensaje = 0;
		SET @pcMensaje = 'Orden creada correctamente';
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
		SET @pnIdOrden = NULL;
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = LEFT('Error al crear la orden: ' + ERROR_MESSAGE(), 100);
	END CATCH
END
GO

/* PRUEBA
DECLARE @orden INT, @tipo INT, @msg VARCHAR(100);
EXEC SP_CREAR_ORDEN_COMPRA 1, 1, @orden OUTPUT, @tipo OUTPUT, @msg OUTPUT;
SELECT @orden AS IdOrden, @tipo AS TipoMensaje, @msg AS Mensaje;
*/


-- ============================================================================
-- 5. SP_REGISTRAR_PAGO
-- Registra un pago sobre una orden. Si con este pago se cubre el total,
-- la orden pasa al estado "Pagada".
--
-- VALIDACIONES
--   1. Validar que la orden exista y esté pendiente de pago.
--   2. Validar que el método de pago exista y esté activo.
--   3. Validar que el monto sea mayor que cero.
--   4. Validar que el monto no exceda el saldo pendiente.
--   5. Actualizar el estado de la orden si queda totalmente pagada.
-- ============================================================================
CREATE OR ALTER PROCEDURE [dbo].[SP_REGISTRAR_PAGO]
	@pnIdOrden			INT,
	@pnIdMetodoPago		INT,
	@pnMonto			DECIMAL(12,2),
	@pcReferencia		VARCHAR(60),
	@pnTipoMensaje		INT OUTPUT,
	@pcMensaje			VARCHAR(100) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @vnConteo INT;
	DECLARE @vnTotalOrden DECIMAL(12,2);
	DECLARE @vcEstadoOrden VARCHAR(40);
	DECLARE @vnPagado DECIMAL(12,2);
	DECLARE @vnSaldo DECIMAL(12,2);
	DECLARE @vnIdEstadoPagada INT;

	--1. Validar orden
	SELECT @vnTotalOrden = o.total,
		   @vcEstadoOrden = eo.nombre
	FROM orden_compra o
	INNER JOIN estado_orden eo ON o.id_estado_orden = eo.id_estado_orden
	WHERE o.id_orden = @pnIdOrden;

	IF @vcEstadoOrden IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;--OCURRIÓ ERROR
		SET @pcMensaje = 'La orden no existe';
		RETURN;
	END

	IF @vcEstadoOrden <> 'Pendiente de Pago'
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'La orden no admite pagos. Estado: ' + @vcEstadoOrden;
		RETURN;
	END

	--2. Validar método de pago
	SELECT @vnConteo = COUNT(*) FROM metodo_pago
	WHERE id_metodo_pago = @pnIdMetodoPago
	AND activo = 1;

	IF @vnConteo = 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'El método de pago no existe o está inactivo';
		RETURN;
	END

	--3. Validar monto
	IF @pnMonto IS NULL OR @pnMonto <= 0
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'El monto debe ser mayor que cero';
		RETURN;
	END

	--4. Validar saldo pendiente
	SELECT @vnPagado = ISNULL(SUM(monto), 0) FROM pago
	WHERE id_orden = @pnIdOrden
	AND estado = 'aprobado';

	SET @vnSaldo = @vnTotalOrden - @vnPagado;

	IF @pnMonto > @vnSaldo
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'El monto excede el saldo pendiente: ' + CAST(@vnSaldo AS VARCHAR(20));
		RETURN;
	END

	---terminar validaciones

	SELECT @vnIdEstadoPagada = id_estado_orden FROM estado_orden
	WHERE nombre = 'Pagada';

	IF @pnMonto = @vnSaldo AND @vnIdEstadoPagada IS NULL
	BEGIN
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = 'No existe el estado Pagada en estado_orden';
		RETURN;
	END

	BEGIN TRY
		BEGIN TRANSACTION;

		INSERT INTO pago (id_orden, id_metodo_pago, monto, fecha_pago, referencia, estado)
		VALUES (@pnIdOrden, @pnIdMetodoPago, @pnMonto, SYSDATETIME(), @pcReferencia, 'aprobado');

		--5. Si el pago cubre el saldo, la orden queda pagada
		IF @pnMonto = @vnSaldo
		BEGIN
			UPDATE orden_compra
			SET id_estado_orden = @vnIdEstadoPagada
			WHERE id_orden = @pnIdOrden;

			SET @pcMensaje = 'Pago registrado. La orden quedó pagada';
		END
		ELSE
			SET @pcMensaje = 'Pago parcial registrado. Saldo: ' + CAST(@vnSaldo - @pnMonto AS VARCHAR(20));

		COMMIT TRANSACTION;
		SET @pnTipoMensaje = 0;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
		SET @pnTipoMensaje = 1;
		SET @pcMensaje = LEFT('Error al registrar el pago: ' + ERROR_MESSAGE(), 100);
	END CATCH
END
GO
