#!/bin/bash

# Multi-Platform Account Creation Benchmark
# Script automatisé pour benchmark la création de comptes agents sur 5 plateformes

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS_DIR="$SCRIPT_DIR/results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="$RESULTS_DIR/benchmark_$TIMESTAMP.log"
SUMMARY_FILE="$RESULTS_DIR/summary_$TIMESTAMP.md"

# Plateformes à tester
PLATFORMS=("github" "discord" "reddit" "x" "linkedin")
PLATFORM_NAMES=("GitHub" "Discord" "Reddit" "X.com" "LinkedIn")

# Créer le répertoire résultats
mkdir -p "$RESULTS_DIR"

# Initialisation des compteurs
TOTAL_ATTEMPTS=0
TOTAL_SUCCESS=0
PLATFORM_RESULTS=()

# Fonction de logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Fonction de test par plateforme
test_platform() {
    local platform=$1
    local platform_name=$2
    local attempts=5
    local success=0
    
    log "--- Test $platform_name ($platform) ---"
    
    for i in $(seq 1 $attempts); do
        log "Tentative $i/$attempts pour $platform_name"
        TOTAL_ATTEMPTS=$((TOTAL_ATTEMPTS + 1))
        
        # Exécuter le script de test spécifique à la plateforme
        if [ -f "$SCRIPT_DIR/tools/test-$platform.sh" ]; then
            timeout 300 "$SCRIPT_DIR/tools/test-$platform.sh" >> "$LOG_FILE" 2>&1
            if [ $? -eq 0 ]; then
                log "✅ Succès: $platform_name tentative $i"
                success=$((success + 1))
                TOTAL_SUCCESS=$((TOTAL_SUCCESS + 1))
            else
                log "❌ Échec: $platform_name tentative $i"
            fi
        else
            log "⚠️ Script de test manquant: test-$platform.sh"
            TOTAL_ATTEMPTS=$((TOTAL_ATTEMPTS - 1))
        fi
    done
    
    # Calculer le taux de succès
    local success_rate=$((success * 100 / attempts))
    platform_results+=("$platform_name,$success,$attempts,$success_rate")
    log "Statistiques $platform_name: $success/$attempts ($success_rate%)"
}

# En-tête du rapport
log "=== BENCHMARK MULTI-PLATFORM ACCOUNT CREATION ==="
log "Début: $(date)"
log "KeyID MCP Server: activé"
log "OpenClaw Browser CLI: activé"
log "Scrapling v0.4.2: activé"

# Tester chaque plateforme
for i in "${!PLATFORMS[@]}"; do
    platform="${PLATFORMS[$i]}"
    platform_name="${PLATFORM_NAMES[$i]}"
    test_platform "$platform" "$platform_name"
done

# Génération du résumé
cat > "$SUMMARY_FILE" << EOF
# Multi-Platform Account Creation Benchmark
**Date:** $(date)  
**Total tentatives:** $TOTAL_ATTEMPTS  
**Total succès:** $TOTAL_SUCCESS  
**Taux de succès global:** $((TOTAL_SUCCESS * 100 / TOTAL_ATTEMPTS))%

## Détail par plateforme

| Plateforme | Succès | Tentatives | Taux |
|------------|--------|------------|------|
$(printf "| %s | %d | %d | %d%% |\n" "${PLATFORM_NAMES[@]}" "${platform_results[@]}")

## Analyse

Taux de succès global: $((TOTAL_SUCCESS * 100 / TOTAL_ATTEMPTS))%

EOF

log "=== BENCHMARK COMPLET ==="
log "Résumé généré: $SUMMARY_FILE"
log "Log détaillé: $LOG_FILE"

# Afficher les résultats
echo "=== RÉSULTATS DU BENCHMARK ==="
cat "$SUMMARY_FILE"