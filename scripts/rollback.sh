#!/bin/bash

# Script de rollback
# Uso: ./scripts/rollback.sh [backup-dir]

BACKUP_DIR=${1:-$(ls -dt .backup-* 2>/dev/null | head -1)}

if [ -z "$BACKUP_DIR" ] || [ ! -d "$BACKUP_DIR" ]; then
    echo "❌ No se encontró directorio de backup"
    echo ""
    echo "Uso: $0 [backup-dir]"
    echo ""
    echo "Backups disponibles:"
    ls -dt .backup-* 2>/dev/null || echo "  (ninguno)"
    exit 1
fi

echo "📦 Directorio de backup: $BACKUP_DIR"
echo ""
echo "Contenido:"
ls -lh "$BACKUP_DIR/"
echo ""
echo "⚠️  ADVERTENCIA: Esto revertirá las dependencias al estado en $BACKUP_DIR"
echo ""
read -p "¿Continuar con el rollback? (y/n) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🔄 Restaurando archivos..."

    if [ -f "$BACKUP_DIR/package.json" ]; then
        cp "$BACKUP_DIR/package.json" .
        echo "✅ package.json restaurado"
    else
        echo "❌ No se encontró package.json en backup"
        exit 1
    fi

    if [ -f "$BACKUP_DIR/yarn.lock" ]; then
        cp "$BACKUP_DIR/yarn.lock" .
        echo "✅ yarn.lock restaurado"
    else
        echo "⚠️  No se encontró yarn.lock en backup"
    fi

    echo ""
    echo "🔄 Reinstalando dependencias..."
    rm -rf node_modules
    yarn install

    echo ""
    echo "✅ Rollback completado exitosamente"
    echo ""
    echo "💡 Verifica que todo funcione correctamente:"
    echo "   yarn build"
    echo "   yarn test"
else
    echo "❌ Rollback cancelado"
    exit 0
fi
