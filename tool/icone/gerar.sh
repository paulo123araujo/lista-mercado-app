#!/usr/bin/env bash
# Gera o ícone do app (Android) a partir dos SVGs desta pasta:
#   frente.svg         frente do ícone adaptativo (108 dp)
#   monocromatico.svg  camada do ícone temático (Android 13+)
# O fundo do adaptativo é a cor ic_launcher_background (values/cores_icone.xml).
# Uso: make icone (precisa de rsvg-convert). Os PNGs gerados vão para o git.
set -euo pipefail

pasta="$(cd "$(dirname "$0")" && pwd)"
res="$pasta/../../android/app/src/main/res"
fundo='#ffd23f'
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT

# Ícone comum (Android < 8): fundo amarelo arredondado + frente, recortado
# na área de 80 dp em volta do centro.
{
  echo '<svg xmlns="http://www.w3.org/2000/svg" viewBox="14 14 80 80">'
  echo "  <rect x=\"14\" y=\"14\" width=\"80\" height=\"80\" rx=\"18\" fill=\"$fundo\"/>"
  sed -n '/<svg/,/<\/svg>/p' "$pasta/frente.svg" | sed '1d;$d'
  echo '</svg>'
} > "$temp/legado.svg"

# densidade:fator (mdpi = 1)
for d in mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4; do
  nome="${d%%:*}"
  fator="${d##*:}"
  mkdir -p "$res/mipmap-$nome"
  legado=$(awk "BEGIN{print 48*$fator}")
  camada=$(awk "BEGIN{print 108*$fator}")
  rsvg-convert -w "$legado" -h "$legado" "$temp/legado.svg" -o "$res/mipmap-$nome/ic_launcher.png"
  rsvg-convert -w "$camada" -h "$camada" "$pasta/frente.svg" -o "$res/mipmap-$nome/ic_launcher_frente.png"
  rsvg-convert -w "$camada" -h "$camada" "$pasta/monocromatico.svg" -o "$res/mipmap-$nome/ic_launcher_monocromatico.png"
done

mkdir -p "$res/mipmap-anydpi-v26" "$res/values"
cat > "$res/mipmap-anydpi-v26/ic_launcher.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<!-- Gerado por tool/icone/gerar.sh — não editar. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_frente"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monocromatico"/>
</adaptive-icon>
XML
cat > "$res/values/cores_icone.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<!-- Gerado por tool/icone/gerar.sh — não editar. -->
<resources>
    <color name="ic_launcher_background">$fundo</color>
</resources>
XML

echo "ícone gerado em $res"
