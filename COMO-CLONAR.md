# Como clonar y levantar el sistema

Este es el **repositorio sombrilla** (umbrella project). No contiene el codigo
de los servicios: cada uno vive en su propio repositorio y cada equipo lo
despliega por su cuenta. Aqui estan el `docker-compose` que los integra, la
documentacion y la infraestructura.

## Levantar todo desde cero

```
git clone https://github.com/benjaminrizo/galeria-privada.git
cd galeria-privada
powershell -ExecutionPolicy Bypass -File scripts\clonar.ps1 galeria-privada     # trae los 8 repositorios
make start                      # levanta el sistema completo
```

Si no tienes `make`, el equivalente es `docker compose up -d --build`.

## Los repositorios del sistema

| Repositorio | Donde se monta |
|---|---|
| [galeria-privada](https://github.com/benjaminrizo/galeria-privada) | este: docker-compose, documentacion e infraestructura |
| [ms-auth](https://github.com/galeria-privada/ms-auth) | se clona en `services/ms-auth` |
| [ms-galerias](https://github.com/galeria-privada/ms-galerias) | se clona en `services/ms-galerias` |
| [ms-media](https://github.com/galeria-privada/ms-media) | se clona en `services/ms-media` |
| [ms-seleccion](https://github.com/galeria-privada/ms-seleccion) | se clona en `services/ms-seleccion` |
| [ms-notificaciones](https://github.com/galeria-privada/ms-notificaciones) | se clona en `services/ms-notificaciones` |
| [ms-pagos](https://github.com/galeria-privada/ms-pagos) | se clona en `services/ms-pagos` |
| [gateway](https://github.com/galeria-privada/gateway) | se clona en `gateway` |
| [frontend](https://github.com/galeria-privada/frontend) | se clona en `frontend` |

## Trabajar en un servicio

Cada componente es un repositorio completo, con su propio `Makefile` y su
propio `docker-compose`, asi que se puede trabajar en el **sin levantar el
sistema entero**:

```
cd services/ms-auth
make start      # solo este servicio y su base de datos
make test
```

Y para trabajar sobre el sistema completo con recarga en caliente:

```
make dev        # desde el sombrilla
```

Son los dos modos que pide el capitulo 8 (Guideline 4): un servicio suelto o
un subsistema entero, y los dos igual de faciles.