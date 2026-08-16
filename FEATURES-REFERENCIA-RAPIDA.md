# Atlas Pro v2.0 — Referência Rápida de Features

---

## 📍 GPS (Corridas & Caminhadas)

### Como Funciona
1. Toque **"Começar Corrida"** na aba Corridas
2. App pede permissão de localização (primeira vez)
3. Toque **"Sim, enquanto uso o app"**
4. Dashboard mostra em tempo real:
   - 📏 Distância (km)
   - 🏃 Velocidade (km/h)
   - 🛰️ Latitude/Longitude

### Salvar Sessão
- Toque **"Parar"** quando terminar
- Distância, duração e pace salvam automaticamente
- Sincroniza com Watch via CloudKit

### Dados Armazenados
```swift
struct RunSession {
    id, date, startTime, endTime
    distance (km), duration (seg), pace (min/km)
    coordinates: [lat, lng, altitude, timestamp]
}
```

---

## 👟 Contagem de Passos

### Fonte de Dados
- **iPhone:** Sensor de movimento + acelerômetro
- **Watch Ultra:** Sensor dedicado de passos

### Dashboard
- Mostra passos de hoje (real-time)
- Meta: 10.000 (customizável)
- Progresso em % + círculo visual
- Calorias ativas queimadas

### Sincronização
- HealthKit automático
- iPhone ↔ Watch via CloudKit
- Atualiza a cada ~10 passos

### API
```swift
HealthKitManager.fetchTodaySteps()
// → healthKit.stepsToday: Int
```

---

## 🔔 Push Notifications (Refeições)

### Horários Automáticos
```
☕ 06:30 — Café da Manhã (520kcal, 42P, 70C, 12G)
🍽️ 12:00 — Almoço (680kcal, 50P, 60C, 18G)
🥗 15:30 — Lanche Tarde (390kcal, 30P, 42C, 14G)
🍲 19:00 — Jantar (680kcal, 55P, 68C, 14G)
```

### Customizar
1. Aba **Nutrição**
2. Toque refeição
3. Toggle **Notificação** on/off
4. Edite horário/macros

### Teste Local
```swift
NotificationManager.scheduleMealNotifications()
// Agenda para hoje, todos os dias
```

### Receber Notificação
- Toque home → notificação aparece
- Toque na notificação → abre app na refeição
- Som + badge (número no ícone)

---

## 🏋️ Esquema de Treino com Progresso

### PPL Completo (6 dias)

#### PUSH A
```
🏋️ Supino Reto Barra — 4×6–10 @ 100kg
🏋️ Supino Inclinado Halteres — 3×8–12 @ 50kg
🏋️ Crossover Cabo — 3×12–15 @ 45kg
🏋️ OHP Barra — 4×6–10 @ 60kg
🏋️ Elevação Lateral Cabo — 4×15–20 @ 35kg
🏋️ Tríceps Pulley Corda — 3×10–15 @ 40kg
🏋️ Tríceps Testa EZ — 3×10–12 @ 35kg
```

#### PULL A
```
💪 Terra Convencional — 4×4–6 @ 160kg
💪 Barra Fixa — 4×6–10
💪 Remada Serrote — 3×8–12 @ 90kg
```

#### LEGS A
```
🦵 Agachamento Livre — 4×6–10 @ 140kg
🦵 Leg Press 45° — 3×10–15 @ 300kg
```

### Log de Treino

Por exercício, preencha:
```
Peso: [105] kg
Séries: [4]
Reps: [8]
RPE (Esforço): [7/10]
```

### Progresso Automático
- Histórico de últimas 10 sessões
- Checkmark ✓ quando completo
- Sugestão para aumentar peso (+5kg)

### CloudKit Sync
```swift
WorkoutSession {
    date: "2026-08-16"
    dayType: 1 (PUSH A)
    exercises: [Exercise]
    completed: true
}
```

---

## ⌚ Apple Watch Integration

### Dashboard Watch
- Passos circulares (% da meta)
- Treino do dia (botão "Ver Treino")
- Próxima refeição + horário
- Calorias queimadas

### Complicações (3 formatos)

#### Circular
```
[Círculo com 52%]
Passos / Treino
```

#### Retangular
```
┌─────────────────┐
│ 🏋️ PUSH A ✓    │
│ 5280 passos     │
│ Almoço 12:00   │
└─────────────────┘
```

#### Inline
```
Atlas: PUSH A · 5280 passos · Almoço 12:00
```

### Adicionar à Watch Face
1. Watch → Editar face
2. Toque complicação
3. Selecione "Atlas Pro"

### Sincronização
- HealthKit compartilhado
- CloudKit automático
- Atualiza a cada 5 minutos

---

## ☁️ CloudKit Sync

### Automático
- Treinos (série, reps, peso)
- Corridas (GPS, distância, pace)
- Refeições (horários, macros)
- Progresso de exercícios

### Primeiro Launch
App pede acesso iCloud:
```
"AtlasPro quer usar seu iCloud"
[Não Permitir] [Permitir]
```

### Verificar Status
```
Settings → iCloud → Armazenamento
→ "AtlasPro" (tamanho dos dados)
```

### Offline
- iPhone: Salva localmente, sincroniza quando online
- Watch: Precisa de rede (exibe última cópia)

---

## 📊 Dashboard iPhone

### Áreas Principais

#### 1. Passos Circulares
```
[Círculo verde 52%]
5280 passos / 10.000
Meta: 10.000
```

#### 2. Atividade
```
Calorias: 145 kcal
Movimentos: 8 horas em pé
```

#### 3. Próximo Evento
- Treino agendado (se houver)
- Próxima refeição
- Status de sincronização

---

## 🛠️ Configurações

### Notificações
- ✓ Refeições (4x/dia)
- ✓ Treino (ao iniciar/terminar)
- ✓ Movimento (horas em pé)
- ✓ Localização (corridas)

### HealthKit
- ✓ Ler: Passos, Calorias, Frequência Cardíaca
- ✓ Escrever: Treinos

### Privacidade
- CloudKit usa HTTPS encriptado
- iCloud Private Database (só você vê)
- Sem dados em terceiros
- Localização apenas durante treino

---

## 🐛 Debugging

### Ver Logs Reais
```bash
log stream --predicate 'process == "AtlasPro"' --level debug
```

### Forçar Sincronização CloudKit
```bash
defaults delete com.apple.cloudkit.container.debug
killall AtlasPro
```

### Reset Local
```bash
rm -rf ~/Library/Application\ Support/CloudKit/
# Force-quit app e reabra
```

---

## 📱 Estrutura de Abas

### iPhone (5 abas)
1. **Dashboard** — Passos, atividade, próximos eventos
2. **Treinos** — Esquema PPL com progresso
3. **Corridas** — GPS, distância, pace
4. **Nutrição** — Refeições + notificações
5. **Config** — Permissões, sincronização

### Watch (3 abas)
1. **Dashboard** — Passos, treino, refeição
2. **Treino** — Exercícios do dia
3. **Atividade** — Horas em pé, calorias

---

## 📈 Progresso de Força

### Método
- Peso padrão por exercício (ex: 100kg)
- Você incrementa (ex: +5kg)
- Histórico registra últimas 10 sessões
- Análise: "Treino mais pesado +10% em 4 semanas"

### Exportar
(Feature futura)
```
PDF com gráficos de progressão
```

---

## 🎯 Checklist Diário

```
[ ] Ver passos (Dashboard)
[ ] Fazer treino (aba Treinos)
[ ] Registrar séries/reps/peso
[ ] Notificações de refeição (tap para confirmar)
[ ] Se correr: Aba Corridas → Começar → GPS
[ ] Watch: Ver complicações (face customizada)
```

---

## 💾 Backup de Dados

**Automático:**
- iCloud backup (Settings → [Your Name] → iCloud)
- CloudKit container backup diário

**Manual:**
(Feature futura) Export PDF/CSV

---

**Última atualização:** v2.0 (Agosto 2026)
