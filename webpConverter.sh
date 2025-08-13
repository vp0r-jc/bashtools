#!/bin/bash

# Script para convertir archivos .webp a .png en una carpeta específica
# Uso: ./webp_to_png_converter.sh /ruta/a/carpeta

# Verificar si se proporcionó un argumento
if [ $# -ne 1 ]; then
    echo "Error: Debe proporcionar la ruta a la carpeta."
    echo "Uso: $0 /ruta/a/carpeta"
    exit 1
fi

# Verificar si la carpeta existe
if [ ! -d "$1" ]; then
    echo "Error: La carpeta '$1' no existe."
    exit 1
fi

# Verificar si ImageMagick está instalado
if ! command -v convert &> /dev/null; then
    echo "Error: ImageMagick no está instalado."
    echo "Instálelo con: sudo apt-get install imagemagick"
    exit 1
fi

# Contador de archivos procesados
count=0

# Buscar todos los archivos .webp en la carpeta y convertirlos a .png
echo "Iniciando conversión de archivos .webp a .png en: $1"
echo "------------------------------------------------------"

find "$1" -type f -name "*.webp" | while read -r webp_file; do
    # Obtener el nombre del archivo sin la extensión
    png_file="${webp_file%.webp}.png"
    
    # Mostrar información del proceso
    echo "Convirtiendo: $webp_file"
    echo "       a    : $png_file"
    
    # Convertir el archivo
    if convert "$webp_file" "$png_file"; then
        echo "Conversión exitosa."
        ((count++))
    else
        echo "Error al convertir $webp_file"
    fi
    echo "--------------------------"
done

echo "Proceso completado. $count archivos convertidos."

