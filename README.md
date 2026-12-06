# Sesión 5 — Cloud Firestore: modelo, reglas y repositorio

Aplicativo de finanzas personales desarrollado en Flutter para el curso **Desarrollo de Software II (IF616BIN)**.

| Dato | Detalle |
| :--- | :--- |
| Estudiante | Ronal Franklin Choquenaira Garcia |
| Escuela | Ingeniería Informática y de Sistemas — UNSAAC |
| Semestre | 2026-II |
| Docente | Mtro. Ing. Yover Collantes Valer |
| Sesión | 5 - Cloud Firestore |
| Entregable | D3 - Cloud Firestoremodelo, reglas y repositorio |
| Rama | `sesion-05` |
| Link repositorio|https://github.com/Ronal200/wallet_unsaac_Sesion5_Choquenaira_Garcia_Ronal_Franklin.git|




## 1. Ruta del modelo

`users/{uid}/transactions/{txId}`  Cada usuario tiene su propia colección de transacciones. Así, cada usuario accede únicamente a sus propios registros, sin necesidad de filtrar por `uid` en cada consulta. Esto también facilita la configuración de las reglas de seguridad.

## 2. Campos y tipos

| Campo | Tipo | Restricción |
|---|---|---|
| `title` | string | 1 a 120 |
| `category` | string | hasta 60 |
| `amount` | number | > 0 y ≤ 1 000 000 |
| `type` | string | `income` o `expense` |
| `date` | timestamp | fecha del movimiento |
| `deletedAt` | timestamp o ausente | Reto 2: borrado lógico |
| `createdAt` | timestamp | Reto 3: inmutable |
| `updatedAt` | timestamp | Reto 3 |
| `createdBy` | string (uid) | Reto 3: inmutable, debe ser `request.auth.uid` |

El `id` no se guarda: es el id del documento (`DocumentSnapshot.id`).

## 3. Reglas y matriz de acceso

El archivo `firestore.rules` contiene las reglas de seguridad que protegen los datos. Verifica que el usuario haya iniciado sesión, que solo pueda acceder a sus propios datos y que la información ingresada sea válida.

Para publicar estas reglas en Firebase, se utiliza el siguiente comando:

`firebase deploy --only firestore:rules,firestore:indexes`

| Caso | Usuario A | Usuario B |
|---|---|---|
| Lee su colección | Permitido | Permitido |
| Lee la colección ajena | Denegado | Denegado |
| Crea datos inválidos | Denegado | Denegado |
| Elimina su movimiento | Permitido | Permitido |
| Cambia `createdBy` / `createdAt` | Denegado | Denegado |

![captura del simulador](docs/img/simuladorreglas.png)
![captura del simulador](docs/img/pruebasGuia5.png)


# 4. Índices

El archivo `firestore.indexes.json` contiene un índice que permite buscar los registros por tipo y ordenarlos por fecha. Las consultas `watchSummary` y `watchMonth` utilizan los índices automáticos de Firestore.

Estos índices ayudan a que las búsquedas sean más rápidas. No deben confundirse con la caché, que guarda datos en el dispositivo.

## 5. Caché sin conexión

## 5. Caché sin conexión

Firestore permite guardar una copia de los datos consultados en el dispositivo, lo que permite que el usuario pueda seguir viendo información incluso cuando no tiene conexión a Internet. Esta opción viene activada por defecto en Android e iOS, mientras que en aplicaciones web es necesario habilitarla manualmente mediante `Settings(persistenceEnabled: true)`.

Además, si el usuario realiza cambios mientras está sin conexión, Firestore los guarda temporalmente y los sincroniza automáticamente cuando vuelve a conectarse a Internet. Es importante recordar que esta función no reemplaza las reglas de seguridad, ya que estas siguen verificándose cuando los datos llegan al servidor.

## 6. Pruebas


| Archivo | Qué valida |
|---|---|
| `test/features/wallet/data/mappers/movement_firestore_mapper_test.dart` | `toMap` escribe `Timestamp`; `fromMap` reconstruye id; valores seguros |
| `test/features/wallet/data/mappers/movement_firestore_mapper_retos_test.dart` | Reto 3: conserva `createdAt`, `updatedAt`, `createdBy`, `deletedAt` |
| `test/features/wallet/data/repositories/in_memory_wallet_repository_test.dart` | CRUD y `watchSummary` (estado inicial + cambio) |
| `test/features/wallet/data/repositories/in_memory_wallet_repository_retos_test.dart` | Reto 1 (`watchMonth`) y Reto 2 (`softDelete`) |
| `test/features/wallet/presentation/pages/movements_stream_page_test.dart` | `StreamBuilder`: espera, datos y error |
| `tool/rules_test/rules.test.js` | Aislamiento y validación contra el emulador |
Los retos mensionados son de la sesion4.

## 7. Lista de verificación D3

- [✅] Colección por usuario operativa
- [✅] Reglas publicadas y probadas
- [✅] Mapper y modelo documentados
- [✅] Repositorio con `snapshots()`
- [❌] Stream consumido por la interfaz
- [✅] Caché sin conexión explicada
- [❌] Índice compuesto declarado
- [✅] Aislamiento de dos usuarios
- [✅] Pruebas y `flutter analyze` en verde
- [✅] README y matriz de acceso

## 8. Declaración de uso de IA

Se utilizo claude para poder resolver errrores generados al momento de compilar y para poder crear las carpeta en la ubicacion correcta y los archivos. tambien se utilizo para simular Firebase Emulator Suite.
