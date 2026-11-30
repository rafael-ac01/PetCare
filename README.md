# 🐾 PetCare

Aplicación móvil para la administración de mascotas y
el control de citas veterinarias.

## Descripción

PetCare es un proyecto desarrollado con Flutter y
Spring Boot que permite registrar mascotas, consultar
su información, actualizar sus datos y administrar
sus citas veterinarias.

La aplicación sigue una arquitectura cliente-servidor:
Flutter consume una API REST local construida con Spring Boot,
que almacena la información en MySQL.

```text
Flutter (App móvil)  →  HTTP / JSON  →  Spring Boot (API REST)  →  MySQL
```

## Tecnologías

### Frontend

- Flutter
- Dart
- HTTP
- Intl

### Backend

- Java 21
- Spring Boot
- Spring Data JPA
- Bean Validation
- Maven

### Base de datos

- MySQL (administrada con MySQL Workbench)

## Funcionalidades

- Registro de mascotas.
- Consulta de mascotas.
- Actualización de información.
- Eliminación de mascotas (también elimina sus citas).
- Registro de citas veterinarias.
- Consulta del historial de citas, general o por mascota.
- Actualización y eliminación de citas.
- Validación de datos y mensajes de error en formato JSON.

## Pantallas

1. Inicio.
2. Mis mascotas.
3. Registrar mascota.
4. Perfil de mascota.
5. Registrar cita.
6. Historial de citas.

## Estructura

```text
PetCare/
├── backend/                    API REST con Spring Boot
│   ├── src/main/java/com/petcare/
│   │   ├── controller/
│   │   ├── exception/
│   │   ├── model/
│   │   ├── repository/
│   │   └── service/
│   ├── src/main/resources/application.properties
│   ├── .env                    (local, NO se sube a git)
│   ├── .env.example
│   └── pom.xml
├── frontend/
│   └── petcare_app/            Aplicación Flutter
│       ├── lib/
│       │   ├── main.dart
│       │   ├── models/         mascota.dart, cita.dart
│       │   ├── services/       api_service, mascota_service, cita_service
│       │   ├── screens/        las 6 pantallas
│       │   ├── widgets/        tarjetas, navegación y utilidades
│       │   └── theme/          colores y estilos
│       └── pubspec.yaml
├── database/
│   └── petcare_db.sql
├── docs/
├── .gitignore
└── README.md
```

## Base de datos

Base de datos: `petcare_db`, con dos tablas relacionadas.
Una mascota puede tener muchas citas, y cada cita pertenece a una mascota.

### Tabla `mascotas`

| Campo            | Tipo         | Descripción           |
| ---------------- | ------------ | --------------------- |
| id               | BIGINT       | Identificador         |
| nombre           | VARCHAR(100) | Nombre                |
| especie          | VARCHAR(50)  | Perro, gato, etc.     |
| raza             | VARCHAR(100) | Raza                  |
| fecha_nacimiento | DATE         | Nacimiento            |
| peso             | DECIMAL(5,2) | Peso en kg            |
| sexo             | VARCHAR(20)  | Macho / Hembra        |
| descripcion      | TEXT         | Información adicional |

### Tabla `citas`

| Campo       | Tipo         | Descripción                       |
| ----------- | ------------ | --------------------------------- |
| id          | BIGINT       | Identificador                     |
| mascota_id  | BIGINT       | Relación con mascota (FK)         |
| veterinario | VARCHAR(100) | Nombre del veterinario            |
| fecha_hora  | DATETIME     | Fecha y hora                      |
| motivo      | VARCHAR(255) | Motivo de la consulta             |
| estado      | VARCHAR(30)  | Pendiente, Completada o Cancelada |

La clave foránea usa `ON DELETE CASCADE`: al eliminar una mascota
se eliminan también sus citas.

## API REST

URL base: `http://localhost:8080/api`

### Mascotas

| Método | Endpoint         | Función         |
| ------ | ---------------- | --------------- |
| GET    | `/mascotas`      | Consultar todas |
| GET    | `/mascotas/{id}` | Consultar una   |
| POST   | `/mascotas`      | Registrar       |
| PUT    | `/mascotas/{id}` | Actualizar      |
| DELETE | `/mascotas/{id}` | Eliminar        |

### Citas

| Método | Endpoint              | Función               |
| ------ | --------------------- | --------------------- |
| GET    | `/citas`              | Consultar todas       |
| GET    | `/citas/{id}`         | Consultar una         |
| GET    | `/citas/mascota/{id}` | Consultar por mascota |
| POST   | `/citas`              | Registrar             |
| PUT    | `/citas/{id}`         | Actualizar            |
| DELETE | `/citas/{id}`         | Eliminar              |

### Ejemplo: registrar una mascota

`POST /api/mascotas`

```json
{
  "nombre": "Max",
  "especie": "Perro",
  "raza": "Labrador",
  "fechaNacimiento": "2023-05-10",
  "peso": 15.5,
  "sexo": "Macho",
  "descripcion": "Mascota familiar"
}
```

### Ejemplo: registrar una cita

`POST /api/citas`

```json
{
  "mascota": { "id": 1 },
  "veterinario": "Dra. López",
  "fechaHora": "2026-12-05T10:30:00",
  "motivo": "Vacuna anual",
  "estado": "Pendiente"
}
```

### Códigos de respuesta

| Código | Significado                        |
| ------ | ---------------------------------- |
| 200    | Consulta o actualización correcta  |
| 201    | Registro creado                    |
| 204    | Eliminación correcta               |
| 400    | Datos inválidos o JSON mal formado |
| 404    | Mascota o cita no encontrada       |

Los errores se devuelven con el formato:

```json
{ "error": "Mascota no encontrada" }
```

## Instalación y ejecución

### Requisitos

- Java 21
- MySQL y MySQL Workbench
- Postman (para probar la API)
- Flutter SDK (para la aplicación móvil)

### 1. Base de datos

1. Abre MySQL Workbench y conéctate a tu servidor local.
2. Ve a **File → Open SQL Script** y elige `database/petcare_db.sql`.
3. Ejecútalo con el rayo ⚡.
4. Verifica que existan las tablas `mascotas` y `citas` en el esquema `petcare_db`.

### 2. Variables de entorno

La contraseña de MySQL no se guarda en el código. Se lee desde un archivo `.env`
que está ignorado por git.

1. Copia `backend/.env.example` y renómbralo a `backend/.env`.
2. Escribe tu contraseña de MySQL:

```text
DB_PASSWORD=tu_contraseña
```

Si tu usuario no es `root` o tu puerto no es `3306`, ajusta
`spring.datasource.username` y `spring.datasource.url` en
`backend/src/main/resources/application.properties`.

### 3. Ejecutar la API

Desde la carpeta `backend`:

```bash
mvnw.cmd spring-boot:run
```

si no funciona ejecuta

```bash
.\mvnw.cmd spring-boot:run
```

En Linux o macOS:

```bash
./mvnw spring-boot:run
```

La API queda disponible en `http://localhost:8080/api`.

> Ejecuta el comando estando dentro de `backend`, ya que el archivo `.env`
> se busca en la carpeta desde la que se inicia la aplicación.

### 4. Probar la API

Importa las peticiones en Postman o prueba manualmente los endpoints
descritos arriba. Después de cada operación puedes verificar los datos en
Workbench:

```sql
SELECT * FROM mascotas;
SELECT * FROM citas;
```

### 5. Ejecutar la aplicación Flutter

Desde la carpeta `frontend/petcare_app`:

```bash
flutter pub get
flutter run
```

La dirección de la API se configura en
`lib/services/api_service.dart`, en la constante `host`:

| Dispositivo                 | Valor de `host`                                             |
| --------------------------- | ----------------------------------------------------------- |
| Navegador en la computadora | `localhost:8080`                                            |
| Emulador Android            | `10.0.2.2:8080`                                             |
| Teléfono Android físico     | IP local de la computadora, por ejemplo `192.168.1.70:8080` |

Para probar en un **teléfono físico**:

1. Conecta la computadora y el teléfono a la misma red Wi-Fi.
2. Obtén la IP de la computadora con `ipconfig` (Dirección IPv4 del adaptador Wi-Fi).
3. Permite el puerto 8080 en el firewall de Windows para redes privadas:

   ```powershell
   New-NetFirewallRule -DisplayName "PetCare API 8080" -Direction Inbound -LocalPort 8080 -Protocol TCP -Action Allow -Profile Private
   ```

4. Comprueba desde el navegador del teléfono que `http://TU_IP:8080/api/mascotas` responde.
5. Cambia `host` por tu IP y ejecuta `flutter run`.

El archivo `AndroidManifest.xml` incluye el permiso de internet y permite
tráfico HTTP sin cifrar, necesario solo para el desarrollo local.
Una aplicación publicada debería usar HTTPS.

## Seguridad

- La contraseña de la base de datos se almacena en `backend/.env`,
  que no se versiona.
- `backend/.env.example` documenta las variables necesarias sin exponer valores reales.
- El proyecto no incluye autenticación de usuarios, ya que es una aplicación
  de uso local con fines académicos.

## Estado del proyecto

| Fase | Descripción                   | Estado        |
| ---- | ----------------------------- | ------------- |
| 1    | Base de datos                 | ✅ Completada |
| 2    | API REST con Spring Boot      | ✅ Completada |
| 3    | Pruebas de la API con Postman | ✅ Completada |
| 4    | Aplicación Flutter            | ✅ Completada |
| 5    | Conexión Flutter con la API   | ✅ Completada |
| 6    | Pruebas finales               | ✅ Completada |

## Mejoras opcionales

- Fotografías de las mascotas.
- Recordatorios de citas próximas.
- Autenticación de usuarios.
- Uso de HTTPS en producción.
