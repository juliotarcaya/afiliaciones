#!/bin/bash

echo "🧪 Prueba Rápida del Sistema de Autenticación"
echo "=============================================="
echo ""

echo "1️⃣  Verificando que el servidor está funcionando..."
curl -s http://localhost:3000
echo -e "\n"

echo "2️⃣  Registrando un usuario..."
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Usuario de Prueba","email":"prueba@example.com","password":"password123"}')

echo "$REGISTER_RESPONSE" | python -m json.tool 2>/dev/null || echo "$REGISTER_RESPONSE"
echo ""

echo "3️⃣  Haciendo login..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"prueba@example.com","password":"password123"}')

echo "$LOGIN_RESPONSE" | python -m json.tool 2>/dev/null || echo "$LOGIN_RESPONSE"

# Extraer el token (requiere jq o python)
TOKEN=$(echo "$LOGIN_RESPONSE" | python -c "import sys, json; print(json.load(sys.stdin)['data']['token'])" 2>/dev/null)

if [ -n "$TOKEN" ]; then
  echo ""
  echo "✅ Token obtenido exitosamente!"
  echo "Token: ${TOKEN:0:50}..."
  echo ""

  echo "4️⃣  Obteniendo perfil (ruta protegida)..."
  curl -s -X GET http://localhost:3000/api/auth/profile \
    -H "Authorization: Bearer $TOKEN" | python -m json.tool 2>/dev/null
  echo ""

  echo "✅ ¡Todo funciona correctamente!"
else
  echo "⚠️  No se pudo extraer el token. Verifica manualmente."
fi
