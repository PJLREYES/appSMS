# Generador SMS · Notaría de Écija

Generador de mensajes SMS / WhatsApp para clientes de la Notaría de Écija (avisos de firma, provisiones de fondos, copias, plantillas personalizadas con variables `{{FECHA}}`, `{{NUM}}`, `{{CONCEPTO}}`, `{{CLIENTE}}`, `{{IMPORTE}}`, `{{CUENTA}}`).

- **Aplicación web:** https://appsms-notaria-ecija.netlify.app/
- **Archivo único:** `index.html` (HTML/JS sin dependencias de instalación).
- **Datos:** las cuentas bancarias, las plantillas y el registro de teléfonos se guardan solo en el navegador (localStorage). Se pueden exportar e importar en `.json` desde la propia aplicación. No se sube nada a internet.

## Instalación en un equipo

1. Descarga `instalador/Instalar Generador SMS.cmd` y ejecútalo (doble clic).
2. Crea el acceso directo **Generador SMS Notaria**, con su icono, en el Escritorio y en *Inicio › Notaria de Ecija*. Abre la aplicación en su propia ventana de Chrome/Edge.
3. La primera vez en cada equipo, importa las cuentas y plantillas con **Importar .json** (los datos del navegador no viajan solos entre equipos).

No instala programas ni necesita permisos de administrador. Para quitarlo: `Desinstalar Generador SMS.cmd`.

## Ayudante de WhatsApp (opcional)

`instalador/Instalar Ayudante WhatsApp.cmd` permite que el botón *Poner PDF y texto en el chat* abra WhatsApp para Windows en el chat del móvil indicado y pegue la factura y el mensaje. **Nunca pulsa Enviar.** Se instala una vez por ordenador y usuario, sin permisos de administrador; registra el enlace `notariasms:` y solo se ejecuta al pulsar el botón. Los PDF se guardan en la carpeta temporal y se borran pasado un día, en el siguiente uso. Para quitarlo: `Desinstalar Ayudante WhatsApp.cmd`.

## Versiones

| Versión | Cambios |
|---|---|
| PJLR · V31/12.1 | El texto de WhatsApp y correo dice «Le remitimos adjunta la/s factura/s». |
| PJLR · V31/12.0 | **Impuestos en la reclamación**: se pueden añadir líneas de impuestos (Mod.600, 650, 651, plusvalía u otro concepto), que salen debajo de la factura y suman en el total. El protocolo completo sale también en las facturas de Inmaculada Mateos Martel. |
| PJLR · V30/12.5 | **Importar contactos del móvil** al registro de teléfonos desde un archivo .vcf o .csv (iCloud, Google, Outlook); descarta los que no tienen nombre y se puede deshacer. |
| PJLR · V30/12.4 | **Registro de teléfonos**: al enviar o copiar el mensaje se guarda el teléfono con su nombre; se busca por nombre o por número junto al envío o en la nueva pestaña *Teléfonos*, donde se puede añadir, editar, borrar, exportar e importar. |
| PJLR · V30/12.3 | El texto de WhatsApp y correo de la reclamación avisa de que, una vez liquidada la factura, se puede pasar a retirar la documentación/escritura. |
| PJLR · V30/12.2 | **Poner PDF y texto en el chat**: con el *ayudante de WhatsApp* instalado, abre el chat del móvil indicado y pega la factura y el mensaje; solo queda pulsar Enviar. |
| PJLR · V30/12.1 | **PDF junto al mensaje de WhatsApp**: la factura cargada aparece como una ficha que se arrastra al chat, y *Compartir PDF y mensaje* la envía con el menú de Windows. |
| PJLR · V30/12.0 | **Arrastrar la factura en PDF**: rellena cliente, nº de protocolo, fecha, concepto, nº de factura, importe y cuenta del notario, y genera el SMS. El PDF se lee en el propio equipo. Por defecto prepara una reclamación (tipo 9), que ahora incluye también el protocolo y el notario; admite varias facturas del mismo cliente a la vez. El tipo 9 prepara además el texto para **WhatsApp y correo** (con asunto) y la **nota para el expediente de AGN**. |
| PJLR · V29/12.2 | SMS con varios avisos: el formulario muestra cada aviso con sus propios campos debajo (primero todo el 1, después el 2, el 3…), en el mismo orden que el texto, con la Nota al final. |
| PJLR · V29/12.1 | Nuevo tipo **9 — Reclamación de factura/s pendiente/s**: una o varias facturas con nº, fecha opcional e importe, total automático y cuenta bancaria. |
| PJLR · V29/12.0 | Corregido el total del tipo 1: con solo **NOTARÍA** ya no se suma el impuesto de la Junta que hubiera quedado escrito. |
| PJLR · V23/12.0 | **Varios avisos en un mismo SMS**: botón *Añadir otro aviso al mismo SMS*; los avisos comparten escritura y cliente, y el encabezado y la nota final salen una sola vez. |
| PJLR · V22/12.0 | Nuevo tipo **8 — Solicitud de provisión de fondos**, con importe y cuenta bancaria; nº de escritura y fecha opcionales para poder pedirla antes de la firma. |
| PJLR · V21/12.0 | Botón **Enviar por WhatsApp**: abre el chat del cliente (WhatsApp Escritorio o wa.me) con el texto ya escrito; normaliza el móvil y añade +34 si falta. |
| PJLR · V18/11.0 | Primera publicación en GitHub y Netlify, con instalador de acceso directo. |
