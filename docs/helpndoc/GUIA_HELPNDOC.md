# Guía para editar o recompilar el Manual de Usuario en HelpNDoc

El proyecto ya incluye un **Manual de Usuario interactivo en HTML** listo para abrirse desde el aplicativo en:

- `Frontend/public/manual/index.html` (accesible en `http://localhost:4200/manual/index.html` desde el botón **`?` (Manual de usuario)** en la barra superior y desde el menú lateral).

---

## Cómo abrirlo y compilarlo con HelpNDoc

Si deseas abrirlo en **[HelpNDoc](https://www.helpndoc.com/)** para generar archivos `.hnd`, `.chm`, `.pdf` o `.docx`, o personalizar la plantilla de HelpNDoc:

1. Descarga e instala **HelpNDoc** (Personal Edition es gratuita) desde [https://www.helpndoc.com/](https://www.helpndoc.com/).
2. Abre HelpNDoc y crea un proyecto nuevo (`File → New project`) con título **Manual de Usuario — Lucem Museum**.
3. Importa la estructura de temas desde el HTML del manual (`File → Import → HTML Files...` seleccionando `Frontend/public/manual/index.html`, o copiando cada sección del manual como un tema en el *Table of Contents*):
   - 1. Introducción y requisitos de uso
   - 2. Navegación general, tema y audio ambiental
   - 3. Acceso, registro e inicio de sesión (JWT y Google)
   - 4. Pantalla de Inicio
   - 5. Catálogo de obras y favoritos
   - 6. Detalle de obra (Imagen, Audioguía, Visor 3D y Valoraciones)
   - 7. Exposiciones y recorridos guiados
   - 8. Eventos y entradas con código QR
   - 9. Carrito de compras, pagos y PayPal Sandbox
   - 10. Panel Admin: Gestión de obras y multimedia
   - 11. Panel Admin: Gestión de clientes
   - 12. Panel Curador: Gestión de exposiciones y salas
   - 13. Roles, permisos y preguntas frecuentes
4. Haz clic en **Generate help** en la barra superior de HelpNDoc:
   - Para **HTML Help (Web)**: selecciona *Build HTML documentation* y guarda la salida directamente en `Frontend/public/manual/` (reemplazando `index.html`). El enlace del aplicativo seguirá apuntando automáticamente a `/manual/index.html`.
   - Para **PDF / Word / CHM**: selecciona *Build PDF documentation*, *Word* o *CHM* para entregar el documento adjunto.
