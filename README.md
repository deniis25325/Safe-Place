# Safe Place

Safe Place es una app movil en Flutter y Dart orientada a iOS y Android para visualizar zonas con mayor o menor criminalidad en una ciudad.

Esta primera iteracion deja una base minima pero funcional:

- flujo de inicio de sesion y registro con autenticacion mock
- dashboard moderno con colores suaves blanco, naranja y azul
- vista de criminalidad con zonas simuladas y mapa visual de demostracion
- arquitectura separada por capas para integrar despues Google Maps y Supabase

## Estructura

```text
lib/
  app/
  core/
  features/
    auth/
    home/
  shared/
```

## Como ejecutar

1. Conecta un telefono Android o un simulador.
2. Ejecuta `flutter pub get`.
3. Ejecuta `flutter run`.

## Cuenta demo

- correo: `demo@safeplace.app`
- contrasena: `SafePlace123`

Tambien puedes crear un usuario nuevo desde la pantalla de registro.

## Siguiente fase

1. Integrar `google_maps_flutter` y configurar claves para Android e iOS.
2. Reemplazar los datos mock por datos reales desde una API o backend propio.
3. Conectar autenticacion real con Supabase.
