
USE [museo_virtual];
GO
SET NOCOUNT ON;

SELECT
    'INSERT INTO dbo.obra_multimedia (id_obra, tipo, url, descripcion, es_principal) '
  + 'SELECT o.id_obra, ''' + m.tipo + ''', ''' + REPLACE(m.url, '''', '''''') + ''', '
  + ISNULL('''' + REPLACE(m.descripcion, '''', '''''') + '''', 'NULL') + ', '
  + CAST(m.es_principal AS VARCHAR(1))
  + ' FROM dbo.obra o WHERE o.titulo = ''' + REPLACE(o.titulo, '''', '''''') + ''''
  + ' AND NOT EXISTS (SELECT 1 FROM dbo.obra_multimedia x WHERE x.id_obra = o.id_obra AND x.url = '''
  + REPLACE(m.url, '''', '''''') + ''');' AS script_a_copiar
FROM dbo.obra_multimedia m
JOIN dbo.obra o ON o.id_obra = m.id_obra
WHERE m.tipo IN ('audio', 'modelo_3d')
  AND m.url NOT LIKE 'https://cdn.lucem.hn/%'
ORDER BY o.titulo, m.tipo;
GO

-- Para ver de un vistazo que tienes registrado:
SELECT o.titulo, m.tipo, m.url
FROM dbo.obra_multimedia m
JOIN dbo.obra o ON o.id_obra = m.id_obra
WHERE m.tipo IN ('audio', 'modelo_3d')
ORDER BY o.titulo, m.tipo;
GO
