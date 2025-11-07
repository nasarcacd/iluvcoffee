#!/bin/bash

# Script para detectar posibles breaking changes
# Uso: ./scripts/check-breaking-changes.sh

echo "🔍 Buscando posibles breaking changes en código..."

# Buscar uso de toPromise() deprecado
echo -e "\n📌 Buscando uso de toPromise()..."
grep -r "toPromise()" src/ test/ 2>/dev/null || echo "✅ No se encontró uso de toPromise()"

# Buscar decoradores personalizados
echo -e "\n📌 Buscando decoradores personalizados..."
grep -r "@.*Decorator" src/ 2>/dev/null || echo "✅ No se encontraron decoradores personalizados"

# Buscar uso de APIs deprecadas de NestJS
echo -e "\n📌 Buscando posibles APIs deprecadas..."
if grep -r "HttpException" src/ 2>/dev/null; then
    echo "ℹ️  Verificar uso de HttpException"
fi

if grep -r "ExceptionFilter" src/ 2>/dev/null; then
    echo "ℹ️  Verificar exception filters"
fi

# Buscar uso de imports antiguos
echo -e "\n📌 Buscando imports que podrían cambiar..."
if grep -r "from 'rxjs/operators'" src/ 2>/dev/null; then
    echo "ℹ️  Verificar imports de RxJS (probablemente OK)"
fi

# Buscar uso de CacheModule antiguo
echo -e "\n📌 Buscando uso de CacheModule..."
if grep -r "CacheModule.*@nestjs/common" src/ 2>/dev/null; then
    echo "⚠️  CacheModule debe importarse de @nestjs/cache-manager en v10+"
fi

# Buscar uso de operadores deprecados de RxJS
echo -e "\n📌 Buscando operadores RxJS deprecados..."
if grep -r "\.pipe.*partition\|\.pipe.*race\|\.pipe.*combineLatest" src/ 2>/dev/null; then
    echo "⚠️  Algunos operadores RxJS pueden necesitar actualización"
fi

# Verificar versión de Node.js
echo -e "\n📌 Verificando versión de Node.js..."
NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo "⚠️  NestJS v11 requiere Node.js 18.17.0 o superior"
    echo "   Versión actual: $(node -v)"
else
    echo "✅ Versión de Node.js compatible: $(node -v)"
fi

# Verificar estructura de archivos de configuración
echo -e "\n📌 Verificando archivos de configuración..."
[ -f "nest-cli.json" ] && echo "✅ nest-cli.json encontrado" || echo "⚠️  nest-cli.json no encontrado"
[ -f "tsconfig.json" ] && echo "✅ tsconfig.json encontrado" || echo "⚠️  tsconfig.json no encontrado"
[ -f ".eslintrc.js" ] && echo "✅ .eslintrc.js encontrado" || echo "ℹ️  .eslintrc.js no encontrado"

echo -e "\n✅ Verificación completada"
echo -e "\n💡 Recomendación: Revisa los warnings (⚠️) antes de migrar"
