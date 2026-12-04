#!/bin/zsh
# Rigenera gli screenshot per App Store (iPhone 6,9" e iPad 13", italiano e inglese).
# Uso: ios/AppStore/make_screenshots.sh
set -euo pipefail
HERE=${0:A:h}
IOS=${HERE:h}
WORK=$(mktemp -d)
RAW=$HERE/screenshots/raw
BID=com.davidesbalzer.rotellaostetrica
IPHONE_NAME=${IPHONE_NAME:-"iPhone 18 Pro Max"}   # 1320×2868
IPAD_NAME=${IPAD_NAME:-"iPad Pro 13-inch (M5)"}    # 2064×2752
LMP='<date>2026-06-16T00:00:00Z</date>'

udid() { xcrun simctl list devices available | grep -F "    $1 (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/'; }

xcodebuild -project $IOS/RotellaOstetrica.xcodeproj -scheme RotellaOstetrica -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath $WORK/dd build -quiet
APP=$WORK/dd/Build/Products/Debug-iphonesimulator/RotellaOstetrica.app
swiftc -O $HERE/tools/frame.swift -o $WORK/frame
swiftc -O $HERE/tools/creative.swift -o $WORK/creative

mkdir -p $RAW
for name in iphone ipad; do
  if [[ $name == iphone ]]; then sim=$(udid $IPHONE_NAME); else sim=$(udid $IPAD_NAME); fi
  xcrun simctl boot $sim 2>/dev/null || true
  xcrun simctl bootstatus $sim -b >/dev/null
  xcrun simctl status_bar $sim override --time 9:41 --dataNetwork wifi --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState discharging --batteryLevel 100
  xcrun simctl uninstall $sim $BID 2>/dev/null || true
  xcrun simctl install $sim $APP
  for lang in it en; do
    [[ $lang == it ]] && LOC=it_IT || LOC=en_US
    shoot() {
      local file=$1 appearance=$2; shift 2
      xcrun simctl ui $sim appearance $appearance
      xcrun simctl launch --terminate-running-process $sim $BID -AppleLanguages "($lang)" -AppleLocale $LOC -lastMenstrualPeriod "$LMP" -hideAds YES "$@" >/dev/null
      sleep 4
      xcrun simctl io $sim screenshot "$RAW/${name}_${lang}_${file}.png" >/dev/null 2>&1
    }
    shoot 1_summary light -referenceKind lastMenstrualPeriod
    shoot 2_datepicker light -referenceKind lastMenstrualPeriod -screenshotShowDatePicker YES
    shoot 3_tools light -screenshotTab tools -screenshotTargetDate '<date>2027-01-15T12:00:00Z</date>' -screenshotTargetWeeks 37 -screenshotTargetDays 0
    shoot 4_dark dark -referenceKind expectedDelivery
  done
  xcrun simctl ui $sim appearance light
  xcrun simctl status_bar $sim clear
done

typeset -A CAP
CAP=(
  it_1 "L'epoca gestazionale di oggi, sempre aggiornata"
  it_2 "Parti dall'ultima mestruazione o dalla data del parto"
  it_3 "Calcola date ed epoche gestazionali in un attimo"
  it_4 "Perfetta anche in modalità scura"
  en_1 "Today's gestational age, always up to date"
  en_2 "Start from the last period or the due date"
  en_3 "Calculate dates and gestational ages instantly"
  en_4 "Great in Dark Mode"
)
for dev in iphone ipad; do for lang in it en; do
  mkdir -p $HERE/screenshots/$lang/$dev
  for n in 1 2 3 4; do
    src=($RAW/${dev}_${lang}_${n}_*.png)
    dark=0; [[ $n == 4 ]] && dark=1
    pad=0; [[ $dev == ipad ]] && pad=1
    $WORK/frame $src[1] $HERE/screenshots/$lang/$dev/0$n.png "${CAP[${lang}_$n]}" $dark $pad
  done
done; done

# Immagini per intestazione della scheda (21:9) e risultati di ricerca (3:2), iOS 27
typeset -A ART
ART=(
  it_header "La rotella ostetrica, sempre in tasca"
  it_search "Epoca gestazionale e data del parto in un attimo"
  en_header "The pregnancy wheel, always in your pocket"
  en_search "Gestational age and due date in seconds"
)
ICON=$IOS/RotellaOstetrica/Assets.xcassets/AppIcon.appiconset/AppIcon.png
for lang in it en; do
  mkdir -p $HERE/creative/$lang
  for kind in header search; do
    $WORK/creative $kind $ICON $RAW/iphone_${lang}_1_summary.png $RAW/iphone_${lang}_3_tools.png $HERE/creative/$lang/$kind.png "${ART[${lang}_$kind]}"
  done
done
rm -rf $WORK
echo "Screenshot pronti in $HERE/screenshots, intestazione e ricerca in $HERE/creative"
