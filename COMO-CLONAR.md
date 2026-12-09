# Cómo clonar y levantar el sistema

Este es el **repositorio sombrilla**. No contiene el código de los servicios:
cada uno vive en su propio repositorio y cada equipo lo despliega por su
cuenta. Aquí están el `docker-compose` que los integra, la documentación y la
infraestructura.

## Levantar todo desde cero

```
git clone https://github.com/benjaminrizo/galeria-privada.git
cd galeria-privada
powershell -ExecutionPolicy Bypass -File scripts\clonar.ps1 galeria-privada
docker compose up -d --build
```

El tercer comando trae los 8 repositorios de los componentes. En Linux o macOS
es `bash scripts/clonar.sh galeria-privada`.

La primera vez tarda bastante: compila seis imágenes de Node, una de Go, y crea
las bases de datos.

Cuando termine:

| Dirección | Qué es |
|---|---|
| **http://localhost:9080** | **La aplicación.** Todo entra por aquí |
| http://localhost:8081 | Panel de Traefik: qué rutas hay y si responden |
| http://localhost:9080/docs | Contrato OpenAPI del gateway |
| http://localhost:8025 | Bandeja de correo de prueba |
| http://localhost:15672 | Panel de RabbitMQ (`galeria` / `galeria`) |

Si tienes `make`, los mismos comandos son `make clonar` y `make start`, y
`make help` lista el resto.

## Los repositorios del sistema

| Repositorio | Dónde se monta |
|---|---|
| [galeria-privada](https://github.com/benjaminrizo/galeria-privada) | este: docker-compose, documentación e infraestructura |
| [ms-auth](https://github.com/galeria-privada/ms-auth) | `services/ms-auth` |
| [ms-galerias](https://github.com/galeria-privada/ms-galerias) | `services/ms-galerias` |
| [ms-media](https://github.com/galeria-privada/ms-media) | `services/ms-media` |
| [ms-seleccion](https://github.com/galeria-privada/ms-seleccion) | `services/ms-seleccion` |
| [ms-notificaciones](https://github.com/galeria-privada/ms-notificaciones) | `services/ms-notificaciones` |
| [ms-pagos](https://github.com/galeria-privada/ms-pagos) | `services/ms-pagos` |
| [gateway](https://github.com/galeria-privada/gateway) | `gateway` |
| [frontend](https://github.com/galeria-privada/frontend) | `frontend` |

## Trabajar en un servicio

Cada componente es un repositorio completo, con su propio `Makefile` y su
propio `docker-compose`, así que se puede trabajar en él **sin levantar el
sistema entero**:

```
cd services/ms-auth
docker compose up -d --build    # solo este servicio y su base de datos
```

Y para el sistema completo con recarga en caliente:

```
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```
