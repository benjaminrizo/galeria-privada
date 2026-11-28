<#
    Clona los 8 repositorios de los componentes dentro de este repositorio
    sombrilla, en las rutas que espera el docker-compose.

    El sombrilla no contiene el codigo de los servicios: cada uno vive en su
    propio repositorio y aqui estan ignorados por .gitignore.

    Si un repositorio ya estaba clonado, lo actualiza en vez de volver a
    clonarlo. Se puede ejecutar las veces que haga falta.

    Uso:
      powershell -ExecutionPolicy Bypass -File scripts\clonar.ps1 NOMBRE-DE-LA-ORG
#>
param([Parameter(Mandatory = $true)][string]$Org)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location (Split-Path -Parent $PSScriptRoot)

$componentes = @(
    @{ Repo = 'ms-auth';           Destino = 'services/ms-auth' },
    @{ Repo = 'ms-galerias';       Destino = 'services/ms-galerias' },
    @{ Repo = 'ms-media';          Destino = 'services/ms-media' },
    @{ Repo = 'ms-seleccion';      Destino = 'services/ms-seleccion' },
    @{ Repo = 'ms-notificaciones'; Destino = 'services/ms-notificaciones' },
    @{ Repo = 'ms-pagos';          Destino = 'services/ms-pagos' },
    @{ Repo = 'gateway';           Destino = 'gateway' },
    @{ Repo = 'frontend';          Destino = 'frontend' }
)

New-Item -ItemType Directory -Force -Path 'services' | Out-Null

$ok = 0
foreach ($c in $componentes) {
    if (Test-Path (Join-Path $c.Destino '.git')) {
        Write-Host "  $($c.Destino) ya estaba clonado; se actualiza" -ForegroundColor DarkGray
        & git -C $c.Destino pull --ff-only 2>&1 | Out-Null
    } else {
        Write-Host "  clonando $($c.Repo) en $($c.Destino)" -ForegroundColor Cyan
        & git clone --quiet "https://github.com/$Org/$($c.Repo).git" $c.Destino
        if ($LASTEXITCODE -ne 0) {
            Write-Host "    no se pudo clonar $($c.Repo)" -ForegroundColor Red
            continue
        }
    }
    $ok++
}

Write-Host ""
if ($ok -eq $componentes.Count) {
    Write-Host "Los $ok componentes estan en su sitio. Ahora:  docker compose up -d --build" -ForegroundColor Green
} else {
    Write-Host "Solo $ok de $($componentes.Count). Revisa los que fallaron." -ForegroundColor Yellow
}
