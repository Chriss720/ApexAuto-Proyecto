# ApexAuto AI — Venta Inteligente de Vehículos (Primer Avance Proyecto 3)

Aplicación multiplataforma **Flutter Web y Android** conectada vía HTTP/JSON al backend **Django + PostgreSQL/SQLite** con **2 IAs integradas**:
1. **Asistente Conversacional (Chatbot)**: Recopila presupuesto, uso (escuela, trabajo, viajes, familia, carga) y pasajeros para buscar el vehículo ideal en la base de datos.
2. **Recomendador Automotriz (.joblib / .json + reglas Strategy)**: Clasifica el segmento óptimo y aplica reglas deterministas de presupuesto, capacidad y terreno.

## URL Base por Plataforma
- **Web (Chrome)**: `http://localhost:8000`
- **Emulador Android**: `http://10.0.2.2:8000`
- Configurable en compilación: `flutter run -d chrome --dart-define=API_BASE=http://localhost:8000`

## Levantar Backend Local
```bash
cd plataforma-entregas
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

## Levantar Backend con Docker (3 réplicas + Nginx + PostgreSQL)
```bash
cd plataforma-entregas
docker compose up --build
```

## Ejecutar Flutter Web y Móvil
```bash
cd proyectos-flutter/app_vehiculos
flutter pub get
flutter run -d chrome
# o para emulador Android / APK:
flutter build apk --release
```
