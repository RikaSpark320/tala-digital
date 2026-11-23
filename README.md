# Tala Digital — MVP · Gobierno Municipal de Tala, Jalisco

App Android en Flutter (MVVM + Provider) con Firebase Auth, Cloud Firestore y Firebase Storage, pagos de prueba con Stripe (MXN) y un servidor local en Node.js.

---

## 1. Árbol del proyecto

```
tala_digital/
├── .env.example                  # copiar a .env (pk_test_ y URL del servidor)
├── pubspec.yaml
├── firebase.json
├── firestore.rules               # reglas de Firestore (aislamiento por ciudadano)
├── storage.rules                 # reglas de Storage (branding/, encargados/, reportes/, noticias/)
├── assets/images/
│   ├── escudo_tala.png           # PROVISIONALES: reemplázalos con los oficiales
│   ├── logo_administracion.png
│   ├── banner_presidencia.png
│   └── placeholder_noticia.png
├── android/
│   ├── settings.gradle.kts       # + plugin com.google.gms.google-services
│   └── app/
│       ├── build.gradle.kts      # minSdk 23, desugaring, google-services
│       ├── google-services.json  # LO DESCARGAS DE FIREBASE (no incluido)
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── kotlin/mx/gob/tala/tala_digital/MainActivity.kt  # FlutterFragmentActivity
│           └── res/values/styles.xml, res/values-night/styles.xml  # Theme.MaterialComponents (Stripe)
├── server_stripe/
│   ├── server_stripe.js          # Express + Stripe, PaymentIntent en MXN
│   ├── package.json
│   └── .env.example              # sk_test_
└── lib/
    ├── main.dart
    ├── core/        app_theme.dart · constants.dart · routes.dart · utils.dart
    ├── models/      user_model · predio_catastral · dependencia_model · institucional_config_model
    │                reporte_ciudadano · alerta_seguridad · noticia_comunicado · tramite_model
    │                contrato_agua_model · audit_log_model · model_utils
    ├── services/    auth_service (FirebaseApp secundaria) · firestore_service · storage_service
    │                stripe_payment_service · notification_service · secure_storage_service
    ├── viewmodels/  auth · admin · ciudadano · reportes · dependencias · branding · theme
    ├── widgets/     institutional_logo_widget (InstitutionalLogoWidget + SafeAssetImage)
    │                encargado_avatar · common_widgets · image_picker_helper · alerta_dialog
    │                ciudadano_picker
    └── views/
        ├── auth_gate.dart                         # enrutamiento por rol
        ├── auth/       login_view · change_password_view
        ├── admin/      admin_home · branding_admin · alta_ciudadano · predios_admin
        │               dependencias_admin · dependencia_form · reportes_admin
        │               noticias_alertas_admin · agua_tramites_admin · audit_log
        └── ciudadano/  ciudadano_home (Inicio + pop-up de alerta) · mis_predios (Stripe)
                        directorio · dependencia_detalle · agua_tramites · reportes
                        reporte_form (cámara) · noticias
```

---

## 2. Crear el proyecto en tu PC

```bash
flutter create --org mx.gob.tala --platforms android tala_digital
```

Luego **copia encima** todo el contenido de esta carpeta (`lib/`, `assets/`, `android/…`, `pubspec.yaml`, reglas, `server_stripe/`). Si tu `flutter create` generó versiones de AGP/Kotlin distintas en `android/settings.gradle.kts`, conserva las tuyas y solo agrega la línea de `com.google.gms.google-services`.

```bash
cp .env.example .env        # y pega tu pk_test_...
flutter pub get
```

> El `.env` es obligatorio: está declarado como asset y el build falla si no existe.

---

## 3. Firebase Console — 5 pasos

1. **Crear proyecto** en https://console.firebase.google.com → "Tala Digital". (Analytics opcional).
2. **Agregar app Android** con el paquete `mx.gob.tala.tala_digital`, descargar **`google-services.json`** y colocarlo en `android/app/`.
3. **Authentication** → Comenzar → habilitar **Correo electrónico/contraseña**. (No habilites ningún registro público en la app; las altas las hace el admin.)
4. **Firestore Database** → Crear base de datos (región `nam5` o `us-central1`) → pestaña **Reglas**: pega `firestore.rules` y publica.
   **Storage** → Comenzar → pestaña **Reglas**: pega `storage.rules` y publica.
5. **Primer usuario `admin`:**
   - Authentication → Usuarios → **Agregar usuario** (ej. `admin@tala.gob.mx` + contraseña). Copia su **UID**.
   - Firestore → Iniciar colección `users` → ID del documento = **el UID copiado**, con campos:

     | campo | tipo | valor |
     |---|---|---|
     | `uid` | string | (el UID) |
     | `email` | string | `admin@tala.gob.mx` (en minúsculas) |
     | `nombre` | string | `Administrador General` |
     | `telefono` | string | `` |
     | `role` | string | `admin` |
     | `mustChangePassword` | boolean | `false` |
     | `activo` | boolean | `true` |

   Inicia sesión en la app con esa cuenta → entra al Panel de Superusuario.

### ⚠ Plan de Firebase y Storage
Authentication y Firestore funcionan en el **plan Spark gratuito**. **Cloud Storage for Firebase ya no está disponible en Spark**: desde el 30‑oct‑2024 los buckets nuevos exigen el plan **Blaze**, y desde el 3‑feb‑2026 también los existentes. Blaze conserva una cuota sin costo, así que para la demo el cobro debería ser $0: activa Blaze, crea una **alerta de presupuesto** (ej. $1 USD) en Google Cloud Billing y elige una región `us-central1`/`us-east1`/`us-west1`.
Si no puedes activar Blaze, todo lo demás funciona; solo fallarán las subidas de imágenes (logotipos, fotos de encargados y evidencia de reportes), y la app seguirá mostrando los PNG locales de `assets/images/`.

---

## 4. Stripe en modo prueba

1. Crea una cuenta en https://dashboard.stripe.com, activa **Modo de prueba** → Developers → API keys.
2. `pk_test_...` → `.env` de Flutter (`STRIPE_PUBLISHABLE_KEY`).
3. `sk_test_...` → `server_stripe/.env` (`STRIPE_SECRET_KEY`).
4. Arranca el servidor:
   ```bash
   cd server_stripe
   npm install
   npm start
   ```
5. En `.env` de Flutter:
   - Emulador: `STRIPE_BACKEND_URL=http://10.0.2.2:4242`
   - Celular físico (misma Wi‑Fi): la IP que imprime el servidor, ej. `http://192.168.1.70:4242`. Permite el puerto 4242 en el Firewall de Windows.
6. Tarjeta de prueba: **4242 4242 4242 4242**, fecha futura, CVC cualquiera. Monto mínimo: $10.00 MXN.

Flujo: la app pide el `PaymentIntent` (en centavos, `mxn`) → muestra la PaymentSheet → verifica con `GET /payment-intent/:id` que el estatus sea `succeeded` → marca `pagado: true` con `referenciaPago: pi_...` en Firestore (las reglas solo permiten al titular cambiar esos 3 campos).

---

## 5. Ejecutar

```bash
flutter run
```

### Guion sugerido para la demo
1. Login admin → **Identidad Institucional**: sube los 3 PNG (se reflejan al instante, incluso en el Login).
2. **Dependencias** → "Cargar dependencias base" → edita una y toma la foto del encargado con la cámara.
3. **Alta de Ciudadanos** → registra un correo → copia la contraseña temporal.
4. **Gestión Catastral** → asigna un predio a ese correo (ej. adeudo 1,850 + recargos 120).
5. **Agua y Trámites** → registra contrato `AP-00123` y un trámite.
6. Cierra sesión → entra como ciudadano → se fuerza el cambio de contraseña.
7. Paga el predio con la tarjeta 4242 → estatus "Pagado".
8. Crea un reporte con foto → como admin cámbialo a "En proceso" con un comentario.
9. Como admin activa una **Alerta de Seguridad** → el ciudadano recibe el pop-up y la notificación local.

---

## 6. Modelo de datos (Firestore)

| Colección | Documento | Notas |
|---|---|---|
| `users/{uid}` | perfil, `role`, `mustChangePassword` | correo único (en minúsculas) |
| `predios/{id}` | `ownerUid`, `claveCatastral`, `adeudoBase`, `recargos`, `periodos`, `pagado` | |
| `agua_contratos/{NUMERO}` | `titular`, `adeudo`, `pagado` | ID = número de contrato |
| `tramites/{id}` | `ownerUid`, `folio`, `estatus` | |
| `reportes/{id}` | `ownerUid`, `estatus`, `fotoUrl` | ciudadano edita/cancela solo si está pendiente |
| `dependencias/{id}` | ficha + `encargadoFotoUrl` | |
| `configuracion/institucional` | `escudoUrl`, `logoAdminUrl`, `bannerPresidenciaUrl` | lectura pública |
| `alertas/actual` | `activa`, `titulo`, `mensaje`, `nivel` | |
| `noticias/{id}` | `tipo` (`presidencia`/`noticia`) | |
| `audit_logs/{id}` | `accion`, `detalle`, `adminEmail`, `fecha` | inmutable |

Las consultas ordenan en el cliente, así que **no se necesitan índices compuestos**.

---

## 7. Notificaciones push
La app se suscribe al tema `alertas`. Desde Firebase Console → Messaging → *Nueva campaña* → Notificación → destino **Tema: alertas**. En Android 13+ la app pide el permiso al primer arranque.

## 8. Notas para producción (fuera del alcance del MVP)
- Marcar pagos desde el servidor con Firebase Admin SDK + webhook de Stripe, en lugar de hacerlo desde el cliente.
- Firma de release propia (no la llave debug).
- Revisar el permiso `READ_MEDIA_IMAGES` antes de publicar en Play Store (el selector de fotos moderno no lo necesita).
#   T a l a - D i g i t a l  
 