# Etapa 1: compilar Flutter Web (soporta --build-arg API_BASE=...)
FROM ghcr.io/cirruslabs/flutter:stable AS build
ARG API_BASE=""
WORKDIR /app

COPY pubspec.* ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --dart-define=API_BASE=${API_BASE}

# Etapa 2: servir estáticos con Nginx liviano
FROM nginx:1.27-alpine
COPY nginx-front.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
