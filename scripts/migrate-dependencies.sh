#!/bin/bash

# Script de migración de dependencias
# Uso: ./scripts/migrate-dependencies.sh [fase]

set -e  # Exit on error

PHASE=${1:-"all"}
BACKUP_DIR=".backup-$(date +%Y%m%d-%H%M%S)"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funciones helper
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Crear backup
backup() {
    log_info "Creando backup en $BACKUP_DIR..."
    mkdir -p "$BACKUP_DIR"
    cp package.json "$BACKUP_DIR/"
    cp yarn.lock "$BACKUP_DIR/"
    log_info "Backup creado exitosamente"
}

# Fase 0: Preparación
phase_0() {
    log_info "=== FASE 0: Preparación ==="
    backup

    log_info "Ejecutando tests baseline..."
    yarn test || log_warn "Tests fallaron - documentado para comparación"

    log_info "Guardando estado actual..."
    yarn list --depth=0 > "$BACKUP_DIR/dependencies-before.txt"
}

# Fase 1: Herramientas
phase_1() {
    log_info "=== FASE 1: Actualización de Herramientas ==="

    log_info "1.1 - Actualizando TypeScript..."
    yarn add -D typescript@^5.0.0
    yarn build || log_error "Build falló después de actualizar TypeScript"

    log_info "1.2 - Actualizando Prettier..."
    yarn add -D prettier@^3.0.0

    log_info "1.3 - Actualizando ESLint..."
    yarn add -D eslint@^8.57.0 \
        @typescript-eslint/parser@^7.0.0 \
        @typescript-eslint/eslint-plugin@^7.0.0 \
        eslint-config-prettier@^9.0.0

    log_info "1.4 - Actualizando Jest..."
    yarn add -D jest@^29.0.0 \
        ts-jest@^29.0.0 \
        @types/jest@^29.0.0

    log_info "Ejecutando tests..."
    yarn test || log_warn "Tests fallaron - revisar errores"
}

# Fase 2: NestJS
phase_2() {
    log_info "=== FASE 2: Actualización de NestJS ==="

    log_info "Actualizando NestJS a v11..."
    yarn add @nestjs/common@^11.0.0 \
        @nestjs/core@^11.0.0 \
        @nestjs/platform-express@^11.0.0

    yarn add -D @nestjs/cli@^11.0.0 \
        @nestjs/schematics@^11.0.0 \
        @nestjs/testing@^11.0.0

    log_info "Compilando..."
    yarn build || log_error "Build falló después de actualizar NestJS"

    log_info "Ejecutando tests..."
    yarn test || log_warn "Tests fallaron - revisar breaking changes"
}

# Fase 3: RxJS
phase_3() {
    log_info "=== FASE 3: Actualización de RxJS ==="

    log_info "Actualizando RxJS..."
    yarn add rxjs@^7.8.0

    log_info "Ejecutando tests..."
    yarn test || log_warn "Tests fallaron - revisar uso de toPromise()"
}

# Fase 4: Dependencias auxiliares
phase_4() {
    log_info "=== FASE 4: Actualización de Dependencias Auxiliares ==="

    yarn add reflect-metadata@^0.2.0

    yarn add -D \
        @types/node@^22.0.0 \
        @types/express@^5.0.0 \
        @types/supertest@^6.0.0 \
        supertest@^7.0.0 \
        ts-node@^10.0.0 \
        ts-loader@^9.0.0 \
        tsconfig-paths@^4.0.0
}

# Fase 5: Audit
phase_5() {
    log_info "=== FASE 5: Resolución de Vulnerabilidades ==="

    log_info "Ejecutando audit..."
    yarn audit || log_warn "Vulnerabilidades detectadas"

    log_info "Para resolver vulnerabilidades residuales, considera agregar 'resolutions' en package.json"
}

# Fase 6: Testing final
phase_6() {
    log_info "=== FASE 6: Testing Completo ==="

    log_info "Tests unitarios..."
    yarn test

    log_info "Tests con coverage..."
    yarn test:cov

    log_info "Tests e2e..."
    yarn test:e2e || log_warn "E2E tests no disponibles"

    log_info "Build de producción..."
    yarn build

    log_info "Lint..."
    yarn lint

    log_info "Guardando estado final..."
    yarn list --depth=0 > "dependencies-after.txt"

    log_info "Ejecutando audit final..."
    yarn audit > "audit-report-after.txt" || true
}

# Main
case $PHASE in
    "0"|"prep")
        phase_0
        ;;
    "1"|"tools")
        phase_1
        ;;
    "2"|"nestjs")
        phase_2
        ;;
    "3"|"rxjs")
        phase_3
        ;;
    "4"|"deps")
        phase_4
        ;;
    "5"|"audit")
        phase_5
        ;;
    "6"|"test")
        phase_6
        ;;
    "all")
        phase_0
        phase_1
        phase_2
        phase_3
        phase_4
        phase_5
        phase_6
        log_info "✅ Migración completada!"
        ;;
    *)
        log_error "Fase desconocida: $PHASE"
        echo "Uso: $0 [0|1|2|3|4|5|6|all]"
        exit 1
        ;;
esac

log_info "Fase $PHASE completada"
