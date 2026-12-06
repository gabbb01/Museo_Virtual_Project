
USE [museo_virtual];
GO

IF COL_LENGTH('dbo.exposicion', 'imagen_url') IS NULL
    ALTER TABLE dbo.exposicion ADD imagen_url VARCHAR(255) NULL;
GO

DECLARE @cw VARCHAR(80) = 'https://commons.wikimedia.org/wiki/Special:FilePath/';

DECLARE @img TABLE (titulo VARCHAR(150), archivo VARCHAR(170));
INSERT INTO @img VALUES
('Paisajes de Honduras',            'Yojoa_Sunset.jpg'),
('Raices Mesoamericanas',           'Cop%C3%A1n_Stela_P.jpg'),
('Luz, Color y Movimiento',         'Monet_-_Impression,_Sunrise.jpg'),
('Formas en Bronce y Marmol',       'Michelangelo%27s_David_-_63_grijswaarden.jpg'),
('Cronicas Visuales del Pais',      'Eug%C3%A8ne_Delacroix_-_Le_28_Juillet._La_Libert%C3%A9_guidant_le_peuple.jpg'),
('Horizontes Digitales 3D',         'The_Thinker_MET_131257.jpg'),
('Esplendor Colonial',              'Las_Meninas,_by_Diego_Vel%C3%A1zquez,_from_Prado_in_Google_Earth.jpg'),
('Tinta, Papel y Buril',            'Tsunami_by_hokusai_19th_century.jpg'),
('Vanguardias Centroamericanas',    'The_Kiss_-_Gustav_Klimt_-_Google_Cultural_Institute.jpg'),
('Ecos del Renacimiento',           'Sandro_Botticelli_-_La_nascita_di_Venere_-_Google_Art_Project_-_edited.jpg'),
('Caribe Vivo',                     'A_Sunday_on_La_Grande_Jatte,_Georges_Seurat,_1884.jpg'),
('Nuevas Voces del Arte',           'The_Scream.jpg'),
('Tras Bastidores: Restauracion',   'Mona_Lisa,_by_Leonardo_da_Vinci,_from_C2RMF_retouched.jpg'),
('Bocetos de Archivo Historico',    'Meisje_met_de_parel.jpg'),
('Bienal Virtual Lucem 2027',       'Van_Gogh_-_Starry_Night_-_Google_Art_Project.jpg'),
('Retrospectiva de Arte Sacro 2025','The_Last_Supper_-_Leonardo_Da_Vinci_-_High_Resolution_32x16.jpg');

-- La comparacion ignora tildes y mayusculas (Raices = Raíces)
UPDATE e
SET e.imagen_url = @cw + i.archivo + '?width=1200'
FROM dbo.exposicion e
JOIN @img i
  ON e.titulo COLLATE Latin1_General_CI_AI = i.titulo COLLATE Latin1_General_CI_AI
WHERE e.imagen_url IS NULL;

SELECT titulo, CASE WHEN imagen_url IS NULL THEN '(sin imagen)' ELSE 'con imagen' END AS imagen
FROM dbo.exposicion
ORDER BY id_exposicion;
GO
