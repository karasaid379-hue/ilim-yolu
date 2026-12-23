#!/usr/bin/env bash
# tool/acilis_olc.sh öz testi: cihazsız, sahte adb ile.
set -u
DEPO="$(cd "$(dirname "$0")/../.." && pwd)"
BETIK="$DEPO/tool/acilis_olc.sh"
TABAN="${TMPDIR:-/tmp}"
TABAN="${TABAN%/}"
kok="$(mktemp -d "$TABAN/acilis_oz.XXXXXX")" || exit 1
temizle() {
  case "$kok" in
    "$TABAN"/acilis_oz.*) rm -r -- "$kok" ;;
  esac
}
trap temizle EXIT
trap 'exit 1' INT TERM

cat > "$kok/adb" <<'SAHTE'
#!/usr/bin/env bash
# Sahte adb: süreleri $SAHTE_KOK/sureler'den sırayla verir.
komut="$*"
case "$komut" in
  devices) printf 'List of devices attached\n%b' "$(cat "$SAHTE_KOK/cihazlar")" ;;
  *"dumpsys package"*) cat "$SAHTE_KOK/surum" ;;
  *resolve-activity*) printf 'priority=0\norg.x.deneme/org.x.MainActivity\r\n' ;;
  *ro.kernel.qemu*) echo 1 ;;
  *"logcat -c"*)
    n=$(($(cat "$SAHTE_KOK/n") + 1))
    echo "$n" > "$SAHTE_KOK/n"
    ;;
  *"logcat -d"*)
    s="$(sed -n "$(cat "$SAHTE_KOK/n")p" "$SAHTE_KOK/sureler")"
    [ -n "$s" ] && printf 'I ActivityTaskManager: Fully drawn org.x.deneme/org.x.MainActivity: +%s\r\n' "$s"
    ;;
esac
exit 0
SAHTE
chmod +x "$kok/adb"

basarisiz=0
bekle() {
  local beklenen="$1" ad="$2" aranan="$3" cikti durum
  shift 3
  echo 0 > "$kok/n"
  cikti="$(ADB="$kok/adb" SAHTE_KOK="$kok" ACILIS_BEKLEME=0 bash "$BETIK" --paket org.x.deneme "$@" 2>&1)"
  durum=$?
  if [ "$durum" -eq "$beklenen" ] && printf '%s' "$cikti" | grep -qF -- "$aranan"; then
    echo "ok   $ad"
  else
    echo "FAIL $ad (çıkış $durum, beklenen $beklenen, aranan: $aranan)"
    printf '%s\n' "$cikti"
    basarisiz=1
  fi
}

printf 'ABC123\\tdevice\\n' > "$kok/cihazlar"
echo "    versionName=1.0.0" > "$kok/surum"
printf '%s\n' 900ms 1s200ms 1s0ms 1s100ms > "$kok/sureler"
bekle 0 "süreler okunur, medyan çift sayıda ortalamadır" "Medyan 1050 ms (sınır < 2000), p95 1200 ms" --tekrar 4
bekle 0 "emülatör olduğu yazılır" "telefon sonucu DEĞİLDİR" --tekrar 1
printf '%s\n' 900ms 2s500ms 2s0ms > "$kok/sureler"
bekle 1 "medyan sınırı düşer" "Medyan 2000 ms" --tekrar 3
printf '%s\n' 900ms 900ms 3s0ms > "$kok/sureler"
bekle 1 "p95 sınırı düşer" "p95 3000 ms" --tekrar 3
printf '%s\n' 1m2s3ms > "$kok/sureler"
bekle 1 "dakika okunur" "62003 ms" --tekrar 1
: > "$kok/surum"
bekle 1 "kurulu değilse düşer" "kurulu değil" --tekrar 1
printf 'A\\tdevice\\nB\\tdevice\\n' > "$kok/cihazlar"
bekle 1 "iki cihazda seri istenir" "tam bir cihaz" --tekrar 1
bekle 64 "geçersiz tekrar" "kullanım" --tekrar 0

[ "$basarisiz" -eq 0 ] && echo "Açılış ölçümü öz testi: geçti"
exit "$basarisiz"
