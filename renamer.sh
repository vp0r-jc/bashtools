#!/bin/bash

# Script para renombrar archivos con nombre base + índice incremental
# Uso: ./rename_files.sh [directorio] [nombre_base] [inicio_indice]

# Función para mostrar ayuda
show_help() {
    echo "Uso: $0 [directorio] [nombre_base] [inicio_indice]"
    echo ""
    echo "Parámetros:"
    echo "  directorio    - Directorio con archivos a renombrar (por defecto: directorio actual)"
    echo "  nombre_base   - Nombre base para los archivos (por defecto: 'file')"
    echo "  inicio_indice - Número inicial del índice (por defecto: 1)"
    echo ""
    echo "Ejemplos:"
    echo "  $0                           # Renombra archivos en directorio actual como file_1, file_2, etc."
    echo "  $0 ./fotos imagen 001        # Renombra archivos en ./fotos como imagen_001, imagen_002, etc."
    echo "  $0 . documento 10            # Renombra archivos como documento_10, documento_11, etc."
    echo ""
}

# Verificar si se solicita ayuda
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    show_help
    exit 0
fi

# Configurar parámetros con valores por defecto
TARGET_DIR="${1:-.}"
BASE_NAME="${2:-file}"
START_INDEX="${3:-1}"

# Verificar que el directorio existe
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: El directorio '$TARGET_DIR' no existe"
    exit 1
fi

# Verificar que start_index es un número
if ! [[ "$START_INDEX" =~ ^[0-9]+$ ]]; then
    echo "Error: El índice inicial debe ser un número entero"
    exit 1
fi

echo "Renombrando archivos en: $TARGET_DIR"
echo "Nombre base: $BASE_NAME"
echo "Índice inicial: $START_INDEX"
echo "=============================================="

# Contador
renamed_files=0
current_index=$START_INDEX

# Crear array con todos los archivos (ordenados)
mapfile -t files < <(find "$TARGET_DIR" -maxdepth 1 -type f -printf '%f\n' | sort)

# Verificar si hay archivos
if [ ${#files[@]} -eq 0 ]; then
    echo "No se encontraron archivos en el directorio especificado."
    exit 0
fi

echo "Encontrados ${#files[@]} archivo(s) para renombrar:"
echo ""

# Determinar el número de dígitos necesarios para el padding
total_files=${#files[@]}
final_index=$((START_INDEX + total_files - 1))
digits=${#final_index}

# Renombrar archivos
for file in "${files[@]}"; do
    # Obtener la extensión del archivo
    if [[ "$file" == *.* ]]; then
        extension=".${file##*.}"
    else
        extension=""
    fi
    
    # Crear nuevo nombre con padding de ceros
    new_name="${BASE_NAME}_$(printf "%0${digits}d" $current_index)${extension}"
    
    # Path completo
    old_path="$TARGET_DIR/$file"
    new_path="$TARGET_DIR/$new_name"
    
    # Verificar si el archivo de destino ya existe
    if [ -f "$new_path" ] && [ "$old_path" != "$new_path" ]; then
        echo "??  Saltando '$file' - '$new_name' ya existe"
        continue
    fi
    
    # Renombrar archivo
    if [ "$old_path" != "$new_path" ]; then
        if mv "$old_path" "$new_path"; then
            echo "? '$file' ? '$new_name'"
            renamed_files=$((renamed_files + 1))
        else
            echo "? Error renombrando: '$file'"
        fi
    else
        echo "- '$file' ya tiene el nombre correcto"
    fi
    
    current_index=$((current_index + 1))
done

echo ""
echo "=============================================="
echo "Resumen:"
echo "- Archivos procesados: ${#files[@]}"
echo "- Archivos renombrados: $renamed_files"
echo "- Índice final: $((current_index - 1))"
echo "Proceso completado."
