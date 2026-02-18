#!/bin/bash

DB_FILE="./.file_hashes.db"

calculate_hash() {
    sha256sum "$1" | awk '{ print $1 }'
}

# --- COMANDO: INIT ---
if [ "$1" == "init" ]; then
    TARGET=$2
    [ -z "$TARGET" ] && { echo "Uso: $0 init <caminho>"; exit 1; }

    
    touch "$DB_FILE"
    chmod 600 "$DB_FILE"

    if [ -d "$TARGET" ]; then
        s
        find "$TARGET" -type f -print0 | while IFS= read -r -d '' file; do
            hash=$(calculate_hash "$file")
            echo "$file:$hash" >> "$DB_FILE"
        done
        echo "Hashes para o diretório '$TARGET' armazenados com sucesso."
    elif [ -f "$TARGET" ]; then
        hash=$(calculate_hash "$TARGET")
        echo "$TARGET:$hash" >> "$DB_FILE"
        echo "Hash para o arquivo '$TARGET' armazenado."
    else
        echo "Erro: Caminho não encontrado."
    fi

# --- COMANDO: CHECK ---
elif [ "$1" == "check" ] || [ "$1" == "-check" ]; then
    TARGET=$2
    if [ ! -f "$DB_FILE" ]; then
        echo "Erro: Banco de dados não inicializado."
        exit 1
    fi

    # Busca exata usando grep (o -F trata o caminho como string fixa, não regex)
    OLD_HASH=$(grep -F "$TARGET:" "$DB_FILE" | cut -d':' -f2)

    if [ -z "$OLD_HASH" ]; then
        echo "Erro: Arquivo não monitorado."
        exit 1
    fi

    NEW_HASH=$(calculate_hash "$TARGET")

    if [ "$OLD_HASH" == "$NEW_HASH" ]; then
        echo "Status: Unmodified"
    else
        echo "Status: MODIFIED (Atenção: Possível adulteração detectada!)"
        echo "Original: $OLD_HASH"
        echo "Atual:    $NEW_HASH"
    fi

# --- COMANDO: UPDATE ---
elif [ "$1" == "update" ]; then
    TARGET=$2
    if grep -qF "$TARGET:" "$DB_FILE"; then
        NEW_HASH=$(calculate_hash "$TARGET")
        # Escapa barras no caminho para não quebrar o sed
        ESCAPED_PATH=$(echo "$TARGET" | sed 's/[^^]/[&]/g; s/\^/\\^/g')
        sed -i "\|^$TARGET:|d" "$DB_FILE"
        echo "$TARGET:$NEW_HASH" >> "$DB_FILE"
        echo "Hash atualizado com sucesso."
    else
        echo "Erro: Arquivo não encontrado no banco de dados."
    fi
else
    echo "Uso: $0 {init|check|update} <caminho>"
fi