#!/bin/bash

# Script de Verificação de Migração Completa
# Execute este script APÓS reimportar o projeto para garantir que tudo está OK

echo "🔍 VERIFICAÇÃO DE MIGRAÇÃO - Kanban Board"
echo "========================================="
echo ""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

# Função de verificação
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1"
    else
        echo -e "${RED}✗${NC} $1 - FALTANDO!"
        ((ERRORS++))
    fi
}

check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1/"
    else
        echo -e "${RED}✗${NC} $1/ - FALTANDO!"
        ((ERRORS++))
    fi
}

# 1. Verificar arquivos críticos
echo "📁 1. ARQUIVOS CRÍTICOS DE CONFIGURAÇÃO"
echo "----------------------------------------"
check_file ".replit"
check_file "package.json"
check_file "package-lock.json"
check_file "vite.config.ts"
check_file "tailwind.config.ts"
check_file "tsconfig.json"
check_file "replit.md"
echo ""

# 2. Verificar estrutura do projeto
echo "📂 2. ESTRUTURA DO PROJETO"
echo "----------------------------------------"
check_dir "src"
check_dir "src/components"
check_dir "src/pages"
check_dir "src/types"
check_dir "src/data"
check_dir "attached_assets"
echo ""

# 3. Verificar conteúdo do .replit
echo "⚙️  3. CONFIGURAÇÃO .replit"
echo "----------------------------------------"
if [ -f ".replit" ]; then
    if grep -q "nodejs-20" .replit; then
        echo -e "${GREEN}✓${NC} Módulo nodejs-20 configurado"
    else
        echo -e "${RED}✗${NC} Módulo nodejs-20 NÃO encontrado"
        ((ERRORS++))
    fi
    
    if grep -q "autoscale" .replit; then
        echo -e "${GREEN}✓${NC} Deployment autoscale configurado"
    else
        echo -e "${YELLOW}⚠${NC} Deployment autoscale não configurado"
        ((WARNINGS++))
    fi
    
    if grep -q "Start application" .replit; then
        echo -e "${GREEN}✓${NC} Workflow 'Start application' configurado"
    else
        echo -e "${RED}✗${NC} Workflow 'Start application' NÃO encontrado"
        ((ERRORS++))
    fi
    
    if grep -q "5000" .replit; then
        echo -e "${GREEN}✓${NC} Porta 5000 configurada"
    else
        echo -e "${RED}✗${NC} Porta 5000 NÃO configurada"
        ((ERRORS++))
    fi
else
    echo -e "${RED}✗${NC} Arquivo .replit não existe!"
    ((ERRORS++))
fi
echo ""

# 4. Verificar assets
echo "🖼️  4. ASSETS E RECURSOS"
echo "----------------------------------------"
if [ -d "attached_assets" ]; then
    ASSET_COUNT=$(ls attached_assets/ 2>/dev/null | wc -l)
    if [ $ASSET_COUNT -ge 18 ]; then
        echo -e "${GREEN}✓${NC} $ASSET_COUNT assets encontrados (esperado: 18+)"
    else
        echo -e "${YELLOW}⚠${NC} $ASSET_COUNT assets encontrados (esperado: 18)"
        ((WARNINGS++))
    fi
else
    echo -e "${RED}✗${NC} Pasta attached_assets não existe!"
    ((ERRORS++))
fi
echo ""

# 5. Verificar componentes principais
echo "🧩 5. COMPONENTES PRINCIPAIS"
echo "----------------------------------------"
check_file "src/App.tsx"
check_file "src/main.tsx"
check_file "src/components/Board.tsx"
check_file "src/components/KanbanCard.tsx"
check_file "src/components/Sidebar.tsx"
check_file "src/pages/Index.tsx"
check_file "src/pages/Boards.tsx"
check_file "src/types/kanban.ts"
check_file "src/data/mockData.ts"
echo ""

# 6. Verificar dependências
echo "📦 6. DEPENDÊNCIAS"
echo "----------------------------------------"
if [ -d "node_modules" ]; then
    echo -e "${GREEN}✓${NC} node_modules existe (dependências instaladas)"
    
    # Verificar algumas dependências críticas
    if [ -d "node_modules/react" ]; then
        echo -e "${GREEN}✓${NC} React instalado"
    else
        echo -e "${RED}✗${NC} React NÃO instalado"
        ((ERRORS++))
    fi
    
    if [ -d "node_modules/vite" ]; then
        echo -e "${GREEN}✓${NC} Vite instalado"
    else
        echo -e "${RED}✗${NC} Vite NÃO instalado"
        ((ERRORS++))
    fi
else
    echo -e "${YELLOW}⚠${NC} node_modules não existe - execute: npm install --legacy-peer-deps"
    ((WARNINGS++))
fi
echo ""

# 7. Verificar scripts do package.json
echo "🔧 7. SCRIPTS NPM"
echo "----------------------------------------"
if [ -f "package.json" ]; then
    if grep -q '"dev".*"vite"' package.json; then
        echo -e "${GREEN}✓${NC} Script 'dev' configurado"
    else
        echo -e "${RED}✗${NC} Script 'dev' não encontrado"
        ((ERRORS++))
    fi
    
    if grep -q '"build".*"vite build"' package.json; then
        echo -e "${GREEN}✓${NC} Script 'build' configurado"
    else
        echo -e "${RED}✗${NC} Script 'build' não encontrado"
        ((ERRORS++))
    fi
    
    if grep -q '"start":' package.json; then
        echo -e "${GREEN}✓${NC} Script 'start' configurado"
    else
        echo -e "${RED}✗${NC} Script 'start' não encontrado"
        ((ERRORS++))
    fi
fi
echo ""

# 8. Verificar secrets (avisar sobre necessidade)
echo "🔐 8. SECRETS E VARIÁVEIS DE AMBIENTE"
echo "----------------------------------------"
echo -e "${YELLOW}ℹ${NC}  AÇÃO NECESSÁRIA: Verificar se secrets foram readicionados:"
echo "   - DATABASE_URL (se usar banco de dados)"
echo "   - Outros secrets do projeto"
echo "   - Acessar: Tools > Secrets no Replit"
echo ""

# Resumo final
echo "========================================="
echo "📊 RESUMO DA VERIFICAÇÃO"
echo "========================================="

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✅ SUCESSO! Projeto 100% verificado!${NC}"
    echo ""
    echo "Próximos passos:"
    echo "1. Readicionar secrets (se necessário)"
    echo "2. Executar: npm run dev"
    echo "3. Testar aplicação"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  ATENÇÃO: $WARNINGS avisos encontrados${NC}"
    echo ""
    echo "Revisar avisos acima e tomar ações necessárias."
else
    echo -e "${RED}❌ ERRO: $ERRORS erros encontrados!${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠️  E $WARNINGS avisos${NC}"
    fi
    echo ""
    echo "AÇÕES NECESSÁRIAS:"
    echo "1. Verificar se o ZIP foi extraído corretamente"
    echo "2. Confirmar que todos os arquivos foram copiados"
    echo "3. Revisar erros acima"
fi

echo ""
echo "Para mais detalhes, consulte: MIGRATION_CHECKLIST.md"
echo ""

exit $ERRORS
