# Guía para Subir a GitHub y Desplegar en Azure

Este repositorio ya está estructurado en limpio para conectarse directamente a **GitHub Actions** y desplegarse en **Azure Container Apps** (la opción más económica y directa para microservicios con contenedores en Azure for Students).

---

## 1. Subir a un repositorio nuevo en GitHub

1. Crea un repositorio vacío en GitHub (por ejemplo `ApexAuto-Proyecto3`) sin README ni `.gitignore`.
2. Desde esta carpeta ejecuta:
   ```powershell
   git add .
   git commit -m "feat: Proyecto 3 ApexAuto AI con microservicios, 2 IAs, RAG, Flutter Web/Android y CI/CD"
   git remote add origin https://github.com/TU_USUARIO/ApexAuto-Proyecto3.git
   git push -u origin main
   ```
3. Para disparar el build automático del APK y generar el GitHub Release:
   ```powershell
   git tag v1.0.0
   git push origin v1.0.0
   ```

---

## 2. Despliegue en Azure Container Apps (Paso a Paso)

Todos los contenedores (`pedidos`, `recomendar`, `asistente`, `front-web` y `gateway`) son autocontenidos (incluyen `corpus/` y los `.joblib` dentro de la imagen Docker, sin depender de volúmenes locales de tu PC).

### Recursos necesarios en Azure (Azure for Students):
1. **Resource Group:** `rg-apexauto`
2. **Azure Container Registry (ACR):** `acrapexauto` (Basic)
3. **Azure Database for PostgreSQL (Flexible Server):** base `vehiculos`
4. **Azure Container Apps Environment:** `env-apexauto`

### Construir y publicar imágenes en ACR:
```powershell
az login
az acr login --name acrapexauto

docker build -t acrapexauto.azurecr.io/apexauto-pedidos:v1 ./servicios/pedidos
docker build -t acrapexauto.azurecr.io/apexauto-recomendar:v1 -f ./servicios/recomendar/Dockerfile .
docker build -t acrapexauto.azurecr.io/apexauto-asistente:v1 -f ./servicios/asistente/Dockerfile .
docker build -t acrapexauto.azurecr.io/apexauto-front:v1 --build-arg API_BASE="" ./app_vehiculos

docker push acrapexauto.azurecr.io/apexauto-pedidos:v1
docker push acrapexauto.azurecr.io/apexauto-recomendar:v1
docker push acrapexauto.azurecr.io/apexauto-asistente:v1
docker push acrapexauto.azurecr.io/apexauto-front:v1
```

### Variables clave al crear las Container Apps:
- **`recomendar`** (ingress interno puerto `8002`): `PEDIDOS_URL=http://pedidos`
- **`asistente`** (ingress interno puerto `8003`): `PEDIDOS_URL=http://pedidos`, `RECOMENDAR_URL=http://recomendar`
- **`pedidos`** (ingress interno puerto `8001`): `POSTGRES_HOST=<servidor>.postgres.database.azure.com`, `POSTGRES_DB=vehiculos`, `POSTGRES_USER=...`, `POSTGRES_PASSWORD=...`, `RECOMENDAR_URL=http://recomendar`, `ASISTENTE_URL=http://asistente`, `DJANGO_DEBUG=0`, `DJANGO_SECRET_KEY=<clave-segura>`
- **`gateway`** (ingress externo HTTPS puerto `80`): enruta `/` → `front-web`, `/api/vehiculos/recomendar` → `recomendar`, `/api/vehiculos/asistente` → `asistente`, `/api/vehiculos/` → `pedidos`.

### Conectar el APK de Android a Azure:
Una vez que Azure te dé la URL HTTPS del gateway (ej. `https://apexauto-gateway.azurecontainerapps.io`), compila el APK apuntando a ella (o cámbiala en vivo desde la pestaña **Cuenta**):
```powershell
cd app_vehiculos
flutter build apk --release --dart-define=API_BASE=https://apexauto-gateway.azurecontainerapps.io
```
