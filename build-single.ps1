# Builds dist/game30.html: the whole game in one self-contained file (assets inlined as data URIs)
$Root = $PSScriptRoot
$html = [IO.File]::ReadAllText((Join-Path $Root 'index.html'), [Text.Encoding]::UTF8)
$mime = @{ '.png'='image/png'; '.jpg'='image/jpeg'; '.mp3'='audio/mpeg'; '.woff2'='font/woff2' }
function DataUri($rel) {
  $p = Join-Path $Root $rel
  $ext = [IO.Path]::GetExtension($p).ToLower()
  'data:' + $mime[$ext] + ';base64,' + [Convert]::ToBase64String([IO.File]::ReadAllBytes($p))
}
# files referenced by full literal path
$static = @('jar_cut.png','parents_cut.png','chest_open.jpg','chest_locked.jpg','voice/final.mp3') +
  (1..6 | ForEach-Object { "rooms/room$_.jpg"; "voice/t$_.mp3" }) +
  (Get-ChildItem (Join-Path $Root 'fonts') -Filter *.woff2 | ForEach-Object { "fonts/$($_.Name)" })
foreach ($f in $static) { $html = $html.Replace($f, (DataUri $f)) }
# files whose path is built at runtime: served from a lookup map
$dyn = (1..30 | ForEach-Object { 'voice/h{0:D2}.mp3' -f $_ }) + (1..3 | ForEach-Object { "voice/found$_.mp3"; "voice/miss$_.mp3" })
$map = ($dyn | ForEach-Object { "'$_':'$(DataUri $_)'" }) -join ",`n"
$html = $html.Replace('<script>', "<script>window.__ASSETS={`n$map`n};</script>`n<script>")
New-Item -ItemType Directory -Force (Join-Path $Root 'dist') | Out-Null
$out = Join-Path $Root 'dist\game30.html'
[IO.File]::WriteAllText($out, $html, (New-Object Text.UTF8Encoding $false))
"{0:N1} MB -> {1}" -f ((Get-Item $out).Length / 1MB), $out
