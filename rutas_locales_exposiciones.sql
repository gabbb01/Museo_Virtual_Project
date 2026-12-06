
USE [museo_virtual];
GO

DECLARE @img TABLE (titulo VARCHAR(150), archivo VARCHAR(80));
INSERT INTO @img VALUES
('Paisajes de Honduras',             'paisajes-de-honduras'),
('Raices Mesoamericanas',            'raices-mesoamericanas'),
('Luz, Color y Movimiento',          'luz-color-y-movimiento'),
('Formas en Bronce y Marmol',        'formas-en-bronce-y-marmol'),
('Cronicas Visuales del Pais',       'cronicas-visuales'),
('Horizontes Digitales 3D',          'horizontes-digitales-3d'),
('Esplendor Colonial',               'esplendor-colonial'),
('Tinta, Papel y Buril',             'tinta-papel-y-buril'),
('Vanguardias Centroamericanas',     'vanguardias'),
('Ecos del Renacimiento',            'ecos-del-renacimiento'),
('Caribe Vivo',                      'caribe-vivo'),
('Nuevas Voces del Arte',            'nuevas-voces'),
('Tras Bastidores: Restauracion',    'tras-bastidores'),
('Bocetos de Archivo Historico',     'bocetos-de-archivo'),
('Bienal Virtual Lucem 2027',        'bienal-virtual-2027'),
('Retrospectiva de Arte Sacro 2025', 'arte-sacro');

UPDATE e
SET e.imagen_url = '/images/exposiciones/' + i.archivo + '.jpg'
FROM dbo.exposicion e
JOIN @img i
  ON e.titulo COLLATE Latin1_General_CI_AI = i.titulo COLLATE Latin1_General_CI_AI;

SELECT titulo, imagen_url FROM dbo.exposicion ORDER BY id_exposicion;
GO
