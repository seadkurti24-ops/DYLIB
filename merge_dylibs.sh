#!/bin/bash

# Script për bashkimin e dy dylib në një dylib të vetëm
# WINDIR.dylib (MENU) + WiNNER.dylib (API) = MERGED.dylib

echo "🔧 Fillimi i bashkimit të dylib-eve..."

# Ndryshoret
DYLIB1="WINDIR.dylib"
DYLIB2="WiNNER.dylib"
OUTPUT="MERGED_WINDIR_WINNER.dylib"

# Kontrollojmë nëse skedarët ekzistojnë
if [ ! -f "$DYLIB1" ]; then
    echo "❌ Gabim: $DYLIB1 nuk gjendet!"
    exit 1
fi

if [ ! -f "$DYLIB2" ]; then
    echo "❌ Gabim: $DYLIB2 nuk gjendet!"
    exit 1
fi

echo "✅ Dylib 1 (MENU): $DYLIB1 - Gjetur"
echo "✅ Dylib 2 (API): $DYLIB2 - Gjetur"

# Kontrollojmë arkitekturën e dylib-eve
echo ""
echo "📊 Arkitektura e dylib-eve:"
file "$DYLIB1"
file "$DYLIB2"

# Përdorim libtool për të bashkuar static libraries
# Nëse janë Mach-O binaries, përdorim ld për linking
echo ""
echo "🔗 Bashkimi në progres..."

# Metoda 1: Përdorni ld (Linker) për bashkim
ld -r -output "$OUTPUT" "$DYLIB1" "$DYLIB2" 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ Bashkimi i suksesshëm! Dylib e re: $OUTPUT"
    echo ""
    echo "📊 Informacioni i dylib e re:"
    file "$OUTPUT"
    ls -lh "$OUTPUT"
else
    echo "⚠️  Metoda 1 dështoi. Provo metodën 2..."
    
    # Metoda 2: Përdorni libtool
    libtool -static -o "$OUTPUT" "$DYLIB1" "$DYLIB2" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "✅ Bashkimi i suksesshëm me libtool! Dylib e re: $OUTPUT"
    else
        echo "⚠️  Metoda 2 dështoi. Provo metodën 3..."
        
        # Metoda 3: Përdorni ar (Archive)
        mkdir -p temp_merge
        cd temp_merge
        ar x ../"$DYLIB1" 2>/dev/null
        ar x ../"$DYLIB2" 2>/dev/null
        
        # Bashkojmë object files
        ld -r -o ../"$OUTPUT" *.o 2>/dev/null
        
        cd ..
        rm -rf temp_merge
        
        if [ -f "$OUTPUT" ]; then
            echo "✅ Bashkimi i suksesshëm me ar! Dylib e re: $OUTPUT"
        else
            echo "❌ Të gjitha metodat dështuan. Kontrolloni formatin e dylib-eve."
            exit 1
        fi
    fi
fi

echo ""
echo "🎉 Procesi përfundoi!"
echo "📦 Dylib e bashkuar gati për iPhone: $OUTPUT"
