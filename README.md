# Task Manager App - Flutter

Aplicación completa de gestión de tareas y productividad desarrollada en Flutter con Firebase.

## Características

### 1. Autenticación de Usuarios
- Registro de usuarios
- Inicio de sesión
- Recuperación de contraseña
- Cierre de sesión
- Perfil de usuario

### 2. Dashboard (Panel Principal)
- Resumen de tareas pendientes
- Tiempo trabajado hoy
- Próximas actividades
- Estadísticas rápidas
- Calendario resumido

### 3. Gestión de Tareas
- Crear tareas
- Editar tareas
- Eliminar tareas
- Marcar como completadas
- Prioridades (Alta, Media, Baja)
- Categorías personalizadas

### 4. Calendario y Agenda
- Vista diaria
- Vista semanal
- Vista mensual
- Programación de eventos
- Recordatorios

### 5. Temporizador Pomodoro
- Temporizador de trabajo
- Temporizador de descanso
- Configuración personalizada
- Historial de sesiones

### 6. Gestión de Proyectos
- Crear proyectos
- Asignar tareas a proyectos
- Estado del proyecto
- Fecha límite

### 7. Recordatorios y Notificaciones
- Notificaciones push
- Alertas de tareas próximas
- Alertas de vencimiento
- Recordatorios recurrentes

### 8. Estadísticas y Reportes
- Horas trabajadas
- Tareas completadas
- Productividad semanal
- Productividad mensual
- Gráficos interactivos

### 9. Gestión de Categorías
- Trabajo
- Estudio
- Personal
- Salud
- Categorías personalizadas

### 10. Configuración
- Tema oscuro/claro
- Idioma (Español/Inglés)
- Sonidos de notificación
- Configuración de Pomodoro

### 11. Historial de Actividades
- Registro de tareas realizadas
- Registro de sesiones Pomodoro
- Fechas de cumplimiento

### 12. Sincronización en la Nube
- Firestore para base de datos
- Firebase Authentication
- Firebase Cloud Messaging
- Backup automático

## Requisitos Previos

- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Android Studio / VS Code
- Cuenta de Firebase
- Dispositivo Android o Emulador

## Instalación

### 1. Clonar el repositorio
```bash
git clone <repository-url>
cd flutter_app
```

### 2. Instalar dependencias
```bash
flutter pub get
```

### 3. Configurar Firebase

#### Paso 1: Crear proyecto en Firebase
1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crea un nuevo proyecto
3. Habilita los siguientes servicios:
   - Authentication (Email/Password)
   - Firestore Database
   - Cloud Messaging

#### Paso 2: Configurar Android
1. En Firebase Console, agrega una app Android
2. Descarga `google-services.json`
3. Colócalo en `android/app/`
4. Agrega las dependencias en `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

5. Agrega el plugin en `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

#### Paso 3: Actualizar firebase_options.dart
1. Ejecuta el siguiente comando para generar las opciones de Firebase:
```bash
flutterfire configure
```

O manualmente actualiza `lib/firebase_options.dart` con tus credenciales de Firebase.

### 4. Ejecutar la aplicación
```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── core/
│   ├── app_router.dart          # Configuración de navegación
│   └── theme/
│       └── app_theme.dart       # Temas de la aplicación
├── models/
│   ├── task.dart                # Modelo de Tarea
│   ├── project.dart             # Modelo de Proyecto
│   ├── category.dart            # Modelo de Categoría
│   └── pomodoro_session.dart    # Modelo de Sesión Pomodoro
├── providers/
│   ├── auth_provider.dart       # Estado de autenticación
│   ├── task_provider.dart       # Estado de tareas
│   ├── project_provider.dart    # Estado de proyectos
│   ├── pomodoro_provider.dart  # Estado de Pomodoro
│   └── settings_provider.dart   # Estado de configuración
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── forgot_password_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   ├── tasks/
│   │   └── tasks_screen.dart
│   ├── calendar/
│   │   └── calendar_screen.dart
│   ├── pomodoro/
│   │   └── pomodoro_screen.dart
│   ├── projects/
│   │   └── projects_screen.dart
│   ├── statistics/
│   │   └── statistics_screen.dart
│   ├── categories/
│   │   └── categories_screen.dart
│   ├── settings/
│   │   └── settings_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   ├── activity_history/
│   │   └── activity_history_screen.dart
│   └── widgets/
│       └── navigation_drawer.dart
├── services/
│   └── notification_service.dart # Servicio de notificaciones
├── main.dart                    # Punto de entrada
└── firebase_options.dart        # Configuración de Firebase
```

## Dependencias Principales

- `firebase_core`: Firebase Core
- `firebase_auth`: Firebase Authentication
- `cloud_firestore`: Cloud Firestore
- `firebase_messaging`: Firebase Cloud Messaging
- `provider`: Gestión de estado
- `go_router`: Navegación
- `table_calendar`: Calendario interactivo
- `fl_chart`: Gráficos
- `flutter_local_notifications`: Notificaciones locales
- `shared_preferences`: Almacenamiento local
- `uuid`: Generador de IDs únicos

## Configuración de Reglas de Firestore

Para asegurar la base de datos, agrega estas reglas en Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /tasks/{taskId} {
      allow read, write: if request.auth != null;
    }
    match /projects/{projectId} {
      allow read, write: if request.auth != null;
    }
    match /pomodoro_sessions/{sessionId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Desarrollo

### Ejecutar pruebas
```bash
flutter test
```

### Build para Android
```bash
flutter build apk
```

### Build para Android (App Bundle)
```bash
flutter build appbundle
```

## Características Técnicas

- **Arquitectura**: Clean Architecture con Provider
- **Gestión de Estado**: Provider
- **Navegación**: go_router
- **Base de Datos**: Firestore
- **Autenticación**: Firebase Auth
- **Notificaciones**: Firebase Cloud Messaging + flutter_local_notifications
- **Gráficos**: fl_chart
- **Calendario**: table_calendar

## Contribuciones

Las contribuciones son bienvenidas. Por favor:
1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT.

## Contacto

Para preguntas o soporte, por favor abre un issue en el repositorio.
