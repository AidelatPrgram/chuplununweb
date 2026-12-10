# Chuplundun

Aplicación comercial web hecha en Flutter y conectada al proyecto Firebase `chuplundundb`.

## Desarrollo

```shell
flutter pub get
flutter run -d chrome
```

Firebase Web se inicializa desde `lib/firebase_options.dart`. Los valores de configuración incluidos son los públicos del cliente web; no se deben agregar credenciales privadas ni cuentas de servicio al frontend.

## Publicación

La tienda está publicada en el sitio aislado de Firebase Hosting: <https://chuplundun-menu.web.app>. El sitio Hosting existente `chuplundundb.web.app` se conservó sin cambios. Para publicar futuras versiones:

```shell
flutter build web
firebase deploy --only hosting --project chuplundundb
```

La configuración apunta solamente a `build/web` y aplica rewrite de rutas para Flutter Web. El despliegue no incluye Firestore ni reglas.

## Estructura

- `lib/core`: tema provisional, constantes, rutas y utilidades.
- `lib/models`, `lib/services`, `lib/providers`: datos, integraciones y estado compartido.
- `lib/public`: catálogo, producto, carrito, formulario de pedido y componentes públicos.
- `lib/admin`: autenticación, rutas protegidas y pantallas administrativas independientes.

## Firestore y permisos pendientes

La aplicación lee y, desde el panel autorizado, prepara escrituras únicamente en estas colecciones del sitio: `web_products`, `web_categories`, `web_settings`, `web_banners` y `web_admins`. La configuración pública se consulta en `web_settings/public`. Si faltan datos o los permisos de lectura aún no están listos, el catálogo público usa datos de demostración. No se crean ni modifican reglas, índices, usuarios ni colecciones existentes.

El acceso administrativo requiere una sesión de Firebase Auth **y** un documento `web_admins/{uid}` con `active: true` y `role: "superadmin"`. El código valida ese documento antes de cargar o modificar datos. Esta comprobación de cliente no es una frontera de seguridad: antes de habilitar las operaciones se deben definir y desplegar reglas de Firestore que apliquen la autorización en el servidor. No se han desplegado reglas ni se ejecutaron escrituras en Firebase durante esta implementación.

## Pedidos, QR e imágenes

El botón **Pedir por WhatsApp** abre el checkout animado con la imagen de caja de `imagen guia`. El comprador elige **Estoy en el local** o **Domicilio**. Ambos flujos solicitan nombre, método de pago y WhatsApp; domicilio además exige dirección. El restaurante puede editar los métodos de pago desde Superadmin.

El pedido se prepara en un enlace `wa.me`, se copia al portapapeles y WhatsApp abre la conversación del restaurante con el texto listo. Por limitaciones de WhatsApp, el cliente debe confirmar **Enviar** para que llegue. Los datos del comprador no se guardan en Firestore y no hay pagos en línea.

Superadmin puede generar códigos para un rango de mesas y abrir el diálogo de impresión/guardado como PDF. Los enlaces apuntan a `https://tu-dominio/?mesa=12`; el número viaja al carrito y se incluye en el pedido local. Genera/guarda los códigos cuando la web esté publicada en su dominio definitivo; no uses la dirección local de desarrollo para imprimir QRs de uso público.

Las imágenes se cargan desde URLs HTTP(S). Superadmin permite cambiar URL de imágenes de productos, categorías, logo y promoción; `ImageService` es independiente de Firebase Storage. No hay carga de archivos ni activación de Storage.

## Superadmin

Las pantallas permiten crear/modificar/eliminar productos y categorías, configurar disponibilidad/precio, editar la promoción diaria/combo y guardar la información del negocio en las colecciones `web_*`. Se exige Firebase Auth y un documento `web_admins/{uid}` con `active: true` y `role: "superadmin"`.

La verificación del cliente no sustituye reglas de Firestore. Antes de usar el panel en producción hay que desplegar reglas que apliquen esta autorización en servidor, manteniendo aislados los recursos del sistema administrativo existente. No se han modificado reglas ni escrito en Firebase durante esta implementación.

## Pendiente antes de producción

- Crear las colecciones web_* y reglas específicas de servidor para el superadmin; crear el documento `web_admins/{uid}` con `active: true` y `role: "superadmin"`.
- Configurar el número de WhatsApp, dirección, horarios, logo, redes y fotografías reales.
- Decidir dónde alojar imágenes y habilitar Storage solo si se elige ese servicio.
- Configurar Firebase Auth para Web y probar el flujo con usuarios autorizados y no autorizados.
- Generar e imprimir los QR por mesa desde Superadmin, una vez que la web esté publicada en el dominio definitivo.

No se han desplegado Firebase Hosting ni recursos de Firebase.
