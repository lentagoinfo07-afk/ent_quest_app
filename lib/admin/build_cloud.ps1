$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    $config = Get-Content -Raw -LiteralPath 'qadam.cloud.json' | ConvertFrom-Json
    if (!$config.SUPABASE_URL -or !$config.SUPABASE_ANON_KEY -or $config.QADAM_DEMO -eq 'true') {
        throw 'Set SUPABASE_URL and SUPABASE_ANON_KEY and disable QADAM_DEMO.'
    }
    flutter build web --target lib/admin/main.dart --output build/admin --dart-define-from-file=qadam.cloud.json --no-wasm-dry-run --no-web-resources-cdn
    if ($LASTEXITCODE -ne 0) { throw 'Studio build failed' }

    # Force a fresh entry point when replacing the local demo at the same origin.
    $version = (Get-FileHash build/admin/main.dart.js).Hash.Substring(0, 16)
    $bootstrap = 'build/admin/flutter_bootstrap.js'
    $index = 'build/admin/index.html'
    [IO.File]::WriteAllText((Resolve-Path $bootstrap).Path, (Get-Content -Raw $bootstrap).Replace('"main.dart.js"', '"main.dart.js?v=' + $version + '"'))
    [IO.File]::WriteAllText((Resolve-Path $index).Path, (Get-Content -Raw $index).Replace('src="flutter_bootstrap.js"', 'src="flutter_bootstrap.js?v=' + $version + '"').Replace('<title>Qadam</title>', '<title>Qadam Studio</title>'))
} finally {
    Pop-Location
}
