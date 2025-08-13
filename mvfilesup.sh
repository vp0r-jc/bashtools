#!/bin/bash

# Script para mover archivos de subcarpetas al directorio padre
# Uso: ./move_files.sh [directorio_base]

# Si no se proporciona directorio, usar el actual
BASE_DIR="${1:-.}"

# Verificar que el directorio existe
if [ ! -d "$BASE_DIR" ]; then
    echo "Error: Dir '$BASE_DIR' not found"
    exit 1
fi

echo "Moving files: $BASE_DIR"
echo "=============================================="

# Contador de archivos movidos
moved_files=0
conflicts=0

# Iterar sobre cada subdirectorio
for subdir in "$BASE_DIR"/*/; do
    # Verificar que es un directorio
    if [ -d "$subdir" ]; then
        subdir_name=$(basename "$subdir")
        echo "Reading Folder: $subdir_name"
        
        # Contar archivos en la subcarpeta
        file_count=$(find "$subdir" -maxdepth 1 -type f | wc -l)
        
        if [ $file_count -eq 0 ]; then
            echo "  - No files on folder"
        else
            echo "  - Found $file_count file(s)"
            
            # Mover cada archivo
            find "$subdir" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' file; do
                filename=$(basename "$file")
                destination="$BASE_DIR/$filename"
                
                # Verificar si ya existe un archivo con el mismo nombre
                if [ -f "$destination" ]; then
                    # Crear nombre único agregando timestamp
                    timestamp=$(date +"%Y%m%d_%H%M%S")
                    name="${filename%.*}"
                    ext="${filename##*.}"
                    
                    if [ "$name" = "$ext" ]; then
                        # Archivo sin extensión
                        new_filename="${filename}_${timestamp}"
                    else
                        # Archivo con extensión
                        new_filename="${name}_${timestamp}.${ext}"
                    fi
                    
                    destination="$BASE_DIR/$new_filename"
                    echo "    ??  Name error: '$filename' ? '$new_filename'"
                    conflicts=$((conflicts + 1))
                else
                    echo "    ? Moving: $filename"
                fi
                
                # Mover el archivo
                if mv "$file" "$destination"; then
                    moved_files=$((moved_files + 1))
                else
                    echo "    ? MV error: $filename"
                fi
            done
        fi
        
        # Eliminar carpeta vacía automáticamente
        remaining_files=$(find "$subdir" -type f | wc -l)
        if [ $remaining_files -eq 0 ]; then
            echo "  - Deleting Empty Folder: $subdir_name"
            rmdir "$subdir"
            echo "    ? Folder Deleted"
        fi
        echo
    fi
done

echo "=============================================="
echo "Resume:"
echo "- Moved Files: $moved_files"
echo "- Name error resolved: $conflicts"
echo "Succes."
