<#
    Crea los 8 repositorios en la organizacion y sube a cada uno su rama ya
    separada (separado/<nombre>), que contiene solo ese componente con su
    propio historial.

    Usa unicamente 'gh' y 'git push', que son programas nativos: no depende de
    la capa de shell de Git para Windows, que en algunos equipos esta rota y
    hace fallar a 'git subtree'.

    Es repetible: los repositorios que ya existan se actualizan.

    Uso:
      powershell -ExecutionPolicy Bypass -File scripts\3-subir-repositorios.ps1 galeria-privada
#>
param(
    [Parameter(Mandatory = $true)][string]$Org,
    [ValidateSet('public', 'private')][string]$Visibilidad = 'public'
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location (Split-Path -Parent $PSScriptRoot)

$componentes = @(
    @{ Nombre = 'ms-auth';           Desc = 'Microservicio de identidad: registro, inicio de sesion y enlaces de acceso' },
    @{ Nombre = 'ms-galerias';       Desc = 'Microservicio de galerias: sesiones, datos del cliente, limite y estado' },
    @{ Nombre = 'ms-media';          Desc = 'Microservicio de medios: subida de fotos, miniaturas y entrega protegida' },
    @{ Nombre = 'ms-seleccion';      Desc = 'Microservicio de seleccion: fotos elegidas, comentarios y envio final' },
    @{ Nombre = 'ms-notificaciones'; Desc = 'Microservicio de notificaciones: correos al fotografo y al cliente' },
    @{ Nombre = 'ms-pagos';          Desc = 'Microservicio de pagos en Go y MongoDB: pedidos y pago simulado' },
    @{ Nombre = 'gateway';           Desc = 'API Gateway: unico punto de entrada, valida el token y orquesta' },
    @{ Nombre = 'frontend';          Desc = 'Interfaz web en React para el fotografo y el cliente' }
)

# ---------------------------------------------------------- comprobaciones
& gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "gh no tiene sesion. Ejecuta: gh auth login" -ForegroundColor Red; exit 1 }

& gh api "orgs/$Org" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "No encuentro la organizacion '$Org'." -ForegroundColor Red; exit 1 }

foreach ($c in $componentes) {
    & git rev-parse --verify --quiet "separado/$($c.Nombre)" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Falta la rama separado/$($c.Nombre). Avisa para volver a prepararlas." -ForegroundColor Red
        exit 1
    }
}
Write-Host "Las 8 ramas separadas estan listas." -ForegroundColor Green
Write-Host ""

# ----------------------------------------------------------------- subir
$ok = 0; $fallos = @()
foreach ($c in $componentes) {
    $n = $c.Nombre
    Write-Host $n -ForegroundColor Cyan

    & gh api "repos/$Org/$n" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        & gh repo create "$Org/$n" "--$Visibilidad" --description $c.Desc 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "  no se pudo crear el repositorio" -ForegroundColor Red; $fallos += $n; continue }
        Write-Host "  repositorio creado" -ForegroundColor DarkGray
    } else {
        Write-Host "  el repositorio ya existia" -ForegroundColor DarkGray
    }

    $rama = "separado/$n"
    $salida = & git push --force "https://github.com/$Org/$n.git" "${rama}:main" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  fallo el push:" -ForegroundColor Red
        Write-Host ("    " + ($salida | Out-String).Trim()) -ForegroundColor DarkGray
        $fallos += $n
        continue
    }

    $commits = (& git rev-list --count $rama)
    Write-Host "  $commits commits -> https://github.com/$Org/$n" -ForegroundColor Green
    $ok++
}

Write-Host ""
Write-Host "Publicados $ok de $($componentes.Count) repositorios." -ForegroundColor Green
if ($fallos.Count -gt 0) { Write-Host ("Fallaron: " + ($fallos -join ', ')) -ForegroundColor Red }
else { Write-Host "Ahora el paso del sombrilla." -ForegroundColor Yellow }
