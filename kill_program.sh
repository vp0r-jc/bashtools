#!/bin/bash

# Script para matar todas las instancias de un programa
# Uso: ./kill_program.sh -p programa [-f] [-h]

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables
PROGRAM=""
FORCE=false
HELP=false

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}Uso: $0 -p PROGRAMA [OPCIONES]${NC}"
    echo ""
    echo "OPCIONES:"
    echo "  -p PROGRAMA    Nombre del programa a terminar (requerido)"
    echo "  -f             Forzar terminación (usar kill -9)"
    echo "  -h             Mostrar esta ayuda"
    echo ""
    echo "EJEMPLOS:"
    echo "  $0 -p firefox"
    echo "  $0 -p chrome -f"
    echo "  $0 -p libreoffice"
    echo ""
}

# Función para verificar si un programa está ejecutándose
check_running() {
    local program=$1
    local count=$(ps aux | grep "$program" | grep -v grep | wc -l)
    echo $count
}

# Función para mostrar procesos encontrados
show_processes() {
    local program=$1
    echo -e "${BLUE}Procesos encontrados para '$program':${NC}"
    ps aux | grep "$program" | grep -v grep | while read line; do
        echo -e "${YELLOW}$line${NC}"
    done
}

# Función para matar procesos
kill_processes() {
    local program=$1
    local force=$2
    
    if [ "$force" = true ]; then
        echo -e "${RED}Forzando terminación de '$program'...${NC}"
        ps aux | grep "$program" | grep -v grep | awk '{print $2}' | xargs kill -9 2>/dev/null
    else
        echo -e "${YELLOW}Terminando '$program' normalmente...${NC}"
        ps aux | grep "$program" | grep -v grep | awk '{print $2}' | xargs kill 2>/dev/null
    fi
}

# Parsear argumentos
while getopts "p:fh" opt; do
    case $opt in
        p)
            PROGRAM="$OPTARG"
            ;;
        f)
            FORCE=true
            ;;
        h)
            HELP=true
            ;;
        \?)
            echo -e "${RED}Opción inválida: -$OPTARG${NC}" >&2
            show_help
            exit 1
            ;;
        :)
            echo -e "${RED}La opción -$OPTARG requiere un argumento.${NC}" >&2
            show_help
            exit 1
            ;;
    esac
done

# Mostrar ayuda si se solicita
if [ "$HELP" = true ]; then
    show_help
    exit 0
fi

# Verificar que se proporcionó el programa
if [ -z "$PROGRAM" ]; then
    echo -e "${RED}Error: Debes especificar un programa con -p${NC}"
    show_help
    exit 1
fi

# Verificar si el programa está ejecutándose
RUNNING_COUNT=$(check_running "$PROGRAM")

if [ "$RUNNING_COUNT" -eq 0 ]; then
    echo -e "${GREEN}No se encontraron procesos ejecutándose para '$PROGRAM'${NC}"
    exit 0
fi

echo -e "${BLUE}Se encontraron $RUNNING_COUNT proceso(s) para '$PROGRAM'${NC}"
echo ""

# Mostrar procesos encontrados
show_processes "$PROGRAM"
echo ""

# Preguntar confirmación si no es forzado
if [ "$FORCE" = false ]; then
    echo -e "${YELLOW}¿Estás seguro de que quieres terminar estos procesos? (y/N): ${NC}"
    read -r response
    if [[ ! "$response" =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Operación cancelada.${NC}"
        exit 0
    fi
fi

# Matar procesos
kill_processes "$PROGRAM" "$FORCE"

# Esperar un momento y verificar
sleep 2

# Verificar si los procesos fueron terminados
REMAINING_COUNT=$(check_running "$PROGRAM")

if [ "$REMAINING_COUNT" -eq 0 ]; then
    echo -e "${GREEN}? Todos los procesos de '$PROGRAM' han sido terminados exitosamente.${NC}"
else
    echo -e "${RED}? Aún quedan $REMAINING_COUNT proceso(s) ejecutándose.${NC}"
    if [ "$FORCE" = false ]; then
        echo -e "${YELLOW}Intenta usar la opción -f para forzar la terminación.${NC}"
    else
        echo -e "${RED}Algunos procesos no pudieron ser terminados.${NC}"
    fi
    exit 1
fi
