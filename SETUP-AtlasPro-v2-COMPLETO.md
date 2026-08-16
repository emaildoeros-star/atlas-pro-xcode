# Atlas Pro v2.0 — Setup Completo

**Features Incluídas:**
✅ GPS para corridas/caminhadas
✅ Contagem de passos (HealthKit)
✅ Push notifications para refeições (4x/dia)
✅ Esquemas de treino PPL com progresso por exercício
✅ Sincronização iPhone ↔ Watch Ultra via CloudKit
✅ Complicações no Watch (circular, retangular, inline)

---

## 1. Criar Projeto em Xcode

### 1.1 Nova App iOS

```
File → New → Project
├─ iOS
├─ App
├─ Product Name: AtlasPro
├─ Team: Sua conta pessoal
├─ Bundle ID: com.seu-nome.atlas-pro
└─ Create
```

### 1.2 Adicionar watchOS Target

```
Project → Targets → +
├─ watchOS App
├─ Product Name: AtlasPro Watch
├─ Finish
└─ Embed: Marcar checkbox "AtlasPro"
```

### 1.3 Adicionar Widget Target (Complicações)

```
Project → Targets → +
├─ Widget Extension (watchOS)
├─ Product Name: AtlasPro Watch Widget
└─ Finish
```

---

## 2. Configurações Necessárias

### 2.1 Info.plist — iOS Target

Adicionar as seguintes chaves (Project → Info):

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Atlas Pro usa sua localização para rastrear corridas e caminhadas com GPS</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>Localização necessária durante treinos de cardio</string>

<key>UIBackgroundModes</key>
<array>
    <string>location</string>
    <string>processing</string>
</array>

<key>NSHealthShareUsageDescription</key>
<string>Atlas Pro sincroniza seus treinos, passos e calorias com Saúde</string>

<key>NSHealthUpdateUsageDescription</key>
<string>Salva seus treinos e dados de cardio no Saúde</string>
```

### 2.2 Signing & Capabilities — iOS

```
Project AtlasPro → Targets → Signing & Capabilities
├─ + Capability
├─ iCloud → CloudKit ✓
├─ + Capability
├─ Push Notifications
├─ + Capability
├─ Background Modes
│  └─ Location updates ✓
│  └─ Background processing ✓
└─ Container: iCloud.com.seu-nome.atlas-pro
```

### 2.3 Signing & Capabilities — watchOS

```
Project AtlasPro → Targets (Watch) → Signing & Capabilities
├─ + Capability
├─ iCloud → CloudKit ✓
├─ Container: iCloud.com.seu-nome.atlas-pro
└─ (mesmo container do iPhone)
```

### 2.4 Signing & Capabilities — Widget (watchOS)

```
Project AtlasPro → Targets (Widget) → Signing & Capabilities
├─ Selecione o App Group
│  └─ group.com.seu-nome.atlas-pro.widgets
└─ (compartilhado com Watch App)
```

---

## 3. Implementar Código

### 3.1 iOS App

**Substitua** o conteúdo de `ContentView.swift`:

```swift
// Cole todo o conteúdo de AtlasPro-iOS-Enhanced.swift aqui
```

**Verifique** `AtlasProApp.swift`:

```swift
import SwiftUI

@main
struct AtlasProApp: App {
    var body: some Scene {
        WindowGroup {
            iOSContentViewEnhanced()
        }
    }
}
```

### 3.2 watchOS App

**Substitua** em `ContentView.swift`:

```swift
// Cole todo o conteúdo de AtlasPro-watchOS-Enhanced.swift aqui
```

**Verifique** `AtlasProApp.swift` (watchOS):

```swift
import SwiftUI

@main
struct AtlasProApp: App {
    var body: some Scene {
        WindowGroup {
            WatchContentViewEnhanced()
        }
    }
}
```

### 3.3 Widget (Complicações watchOS)

**Substitua** em `Widget Extension → AtlasProWidget.swift`:

```swift
import SwiftUI
import WidgetKit

@main
struct AtlasProWatchWidgetBundle: WidgetBundle {
    @WidgetBundleBuilder
    var body: some Widget {
        AtlasProWatchComplication()
    }
}

// ... resto do código de complicações vem de AtlasPro-watchOS-Enhanced.swift
```

---

## 4. Configurar Push Notifications (Refeições)

### 4.1 Setup no Apple Developer

1. **Acesse:** developer.apple.com/account
2. **Certificates, Identifiers & Profiles**
3. **Identifiers → Selecione app**
4. **Capabilities → Push Notifications ✓**
5. **Create APNs Certificates** (gerado automaticamente por Xcode)

### 4.2 Xcode Auto-Setup

```
Project → Targets → Signing & Capabilities
├─ + Capability
├─ Push Notifications ✓
└─ (Xcode gerencia automaticamente)
```

### 4.3 Testes Locais

Notificações rodam localmente sem servidor externo:

```swift
// NotificationManager já agenda notificações diárias:
// ☕ 06:30 — Café da Manhã
// 🍽️ 12:00 — Almoço
// 🥗 15:30 — Lanche Tarde
// 🍲 19:00 — Jantar
```

---

## 5. HealthKit Integration

### 5.1 Permissões Automáticas

App pede acesso ao abrir:
- ✓ Passos (leitura)
- ✓ Calorias ativas (leitura)
- ✓ Horas em pé (leitura)
- ✓ Frequência cardíaca (leitura)
- ✓ Treinos (escrita)

### 5.2 Dados Sincronizados

**iPhone:**
- Passos diários
- Calorias queimadas (ativas)
- Horas em pé
- Treinos salvos

**Watch:**
- Mesmo acesso (HealthKit compartilhado)
- Dashboard com dados em tempo real

---

## 6. GPS (Location Services)

### 6.1 Permissões

Quando usuário toca "Começar Corrida":

```
"Atlas Pro usa sua localização para rastrear corridas com GPS"
[Permitir] [Não Permitir]
```

### 6.2 Rastreamento

Durante corrida/caminhada:
- 📍 Latitude/Longitude registrados a cada ~10 metros
- 🎯 Distância calculada em tempo real
- 📊 Velocidade (km/h) atualizada constantemente
- 🛰️ Altitude também registrada

### 6.3 Salvar Sessão

Ao parar:
- Distância final em km
- Duração total
- Pace (min/km)
- Rota salva em CloudKit

---

## 7. Esquema de Treino com Progresso

### 7.1 Estrutura

Cada exercício tem:
- **Nome** (ex: Supino Reto Barra)
- **Series padrão** (ex: 4)
- **Reps range** (ex: 6–10)
- **Peso padrão** (ex: 100 kg)
- **Histórico** (últimas 10 sessões)

### 7.2 Log de Treino

Usuario preenche após cada série:
```
[Peso: 105 kg]
[Séries: 4]
[Reps: 8]
[RPE: 7/10] ← Esforço percebido
```

### 7.3 Progresso

Automaticamente calcula:
- Volume total (peso × series × reps)
- Tendência de força
- Recomendação de aumentar peso

---

## 8. Watch Complications

### 8.1 Circular

Mostra:
- % do objetivo de passos
- Ícone de treino

### 8.2 Retangular

Mostra:
- Treino do dia + status
- Passos vs meta
- Próxima refeição

### 8.3 Inline

Texto curto:
```
"Atlas: PUSH A · 5280 passos · Almoço 12:00"
```

---

## 9. Sincronização CloudKit

### 9.1 Automática

Dados sincronizados:
- Treinos (data, tipo, exercícios, logs)
- Refeições (nome, horário, macros)
- Corridas (GPS, distância, pace)

### 9.2 Offline-First

iPhone salva localmente → sincroniza quando volta online

Watch precisa de rede para buscar dados

---

## 10. Build & Test

### 10.1 Simulator

```bash
# iPhone
xcodebuild -scheme AtlasPro -destination 'platform=iOS Simulator,name=iPhone 16'

# Watch
xcodebuild -scheme "AtlasPro Watch" -destination 'platform=watchOS Simulator,name=Apple Watch Ultra (49mm)'
```

### 10.2 Device (Real)

1. **Conecte iPhone via USB**
2. **Xcode → Product → Run** (⌘R)
3. **Conecte Watch via Bluetooth** (aparece no iPhone)
4. **Xcode → Product → Run** (schemas alternam)

### 10.3 Primeiro Launch

App pedirá acesso a:
- ✓ HealthKit (passos, calorias)
- ✓ Localização (GPS)
- ✓ Notificações (refeições)
- ✓ iCloud (CloudKit)

**Toque "Permitir" em tudo**

---

## 11. Validar Features

### Checklist

- [ ] iPhone mostra passos de hoje
- [ ] Watch sincroniza passos
- [ ] Notificação de refeição às 06:30 (café)
- [ ] GPS funciona durante corrida
- [ ] Treino salva no CloudKit
- [ ] Complicações aparecem na watch face
- [ ] Progresso de exercícios registra

---

## 12. Troubleshooting

### HealthKit não funciona
```
✓ Verifique permissões: Settings → Health → Data Access & Devices
✓ Logout iCloud e login novamente
✓ Force-quit app (duplo-tap home, swipe up)
```

### GPS travado no "Rastreando"
```
✓ Certifique-se de estar ao ar livre
✓ Aguarde 5-10 seg para primeiro fix
✓ Verifique: Settings → Privacy → Location Services ON
```

### Watch não vê dados iPhone
```
✓ iPhone e Watch logados na MESMA iCloud
✓ Bluetooth pareado (conectado, não apenas apareado)
✓ Ambos com WiFi ativo
✓ Mesma região geográfica
```

### Notificações não chegam
```
✓ Settings → Notifications → AtlasPro → Permitir
✓ Horários agendados (06:30, 12:00, 15:30, 19:00)
✓ Toggle "Notificações de Refeições" ON na app
```

### CloudKit não sincroniza
```
✓ Verifique status: iCloud → CloudKit Dashboard
✓ Xcode → Window → Devices and Simulators → iCloud
✓ Force sync: Force-quit app e reabra
```

---

## 13. Próximas Melhorias (Roadmap)

- 🎯 Histórico gráfico de força
- 🗺️ Mapa das corridas (MapKit)
- 💪 Calculadora de RM (1 rep max)
- 📊 Análise de macros por dia/semana
- 🔔 Lembretes customizados
- 🌐 Sincronização com Apple Health no Watch

---

## 14. Suporte

**Erro comum:** `CKError: Permission Denied`

```swift
// Solução: Xcode → Product → Scheme → Edit Scheme
// Run → Pre-actions → Add: 
// rm -rf ~/Library/Application\ Support/CloudKit/
```

**Verificar logs:**

```bash
log stream --predicate 'process == "AtlasPro"' --level debug
```

---

**Pronto para build. Bom treino! 💪**
