# Seed: agregar score_crediticio al cliente de prueba y notificaciones de ejemplo
# Requiere: gcloud auth application-default login y Firestore emulator o proyecto real

$projectId = "app-banco-los-andes"
$uid = "Mq6es7Ll1vUaKx0lCvHkcPudQNA2"

Write-Host "Actualizando score crediticio del cliente $uid..." -ForegroundColor Cyan
firestore ingest `
  --project $projectId `
  --collection clientes `
  --document $uid `
  --data @{
    score_crediticio = 720
  } 2>$null

# Si lo anterior falla, usar node
$nodeScript = @"
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function seed() {
  const uid = '$uid';

  // Actualizar score crediticio
  await db.collection('clientes').doc(uid).update({
    score_crediticio: 720,
  }).catch(() => db.collection('clientes').doc(uid).set({
    score_crediticio: 720,
  }, { merge: true }));
  console.log('Score crediticio actualizado');

  // Agregar notificaciones de ejemplo
  const notifs = [
    { cliente_id: uid, tipo: 'aprobado', titulo: '¡Crédito aprobado!', mensaje: 'Su crédito de S/ 5,000.00 ha sido aprobado con una tasa de 20.0% TEA.', leida: false, created_at: new Date() },
    { cliente_id: uid, tipo: 'pago_proximo', titulo: 'Próximo pago de cuota', mensaje: 'Recuerda que tu próxima cuota de S/ 527.85 está próxima a vencer.', leida: false, created_at: new Date(Date.now() - 86400000) },
    { cliente_id: uid, tipo: 'cronograma', titulo: 'Cronograma generado', mensaje: 'Se ha generado el cronograma de pagos para tu crédito.', leida: true, created_at: new Date(Date.now() - 604800000) },
  ];

  for (const n of notifs) {
    await db.collection('notificaciones').add(n);
    console.log(`Notificación creada: ${n.titulo}`);
  }

  console.log('Seed completado');
}

seed().catch(console.error);
"@

# Ejecutar con node si existe serviceAccountKey.json
if (Test-Path "serviceAccountKey.json") {
  $nodeScript | node
} else {
  Write-Host "No se encontró serviceAccountKey.json" -ForegroundColor Yellow
  Write-Host "Para seed manual, usa Firebase Console o crea serviceAccountKey.json" -ForegroundColor Yellow
  Write-Host ""
  Write-Host "Datos a insertar manualmente:" -ForegroundColor Cyan
  Write-Host "1. clientes/$uid -> { score_crediticio: 720 }" -ForegroundColor White
  Write-Host "2. notificaciones -> 3 documentos de ejemplo (aprobado, pago_proximo, cronograma)" -ForegroundColor White
}
