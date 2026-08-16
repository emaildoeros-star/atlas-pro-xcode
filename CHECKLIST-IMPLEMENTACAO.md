# Atlas Pro v2.0 — Checklist de Implementação

**Tempo estimado:** 45 minutos

---

## ✅ PASSO 1: Criar Projeto (5 min)

- [ ] Xcode → File → New → Project
- [ ] iOS → App
- [ ] **Product Name:** AtlasPro
- [ ] **Team:** Sua conta
- [ ] **Bundle ID:** com.seu-nome.atlas-pro
- [ ] Create

```
📂 AtlasPro
 ├─ AtlasProApp.swift
 ├─ ContentView.swift
 ├─ AtlasProPreview.swift
 └─ Assets.xcassets
```

---

## ✅ PASSO 2: Adicionar Watch Target (3 min)

- [ ] Project → Targets → + button
- [ ] **watchOS App**
- [ ] **Product Name:** AtlasPro Watch
- [ ] Finish
- [ ] Checkbox: **Embed in "AtlasPro"**

```
📂 AtlasPro Watch
 ├─ AtlasProApp.swift
 ├─ ContentView.swift
 └─ Assets.xcassets
```

---

## ✅ PASSO 3: Adicionar Widget Target (3 min)

- [ ] Project → Targets → + button
- [ ] **Widget Extension** (watchOS)
- [ ] **Product Name:** AtlasPro Watch Widget
- [ ] Finish

```
📂 AtlasPro Watch Widget
 └─ AtlasProWidget.swift
```

---

## ✅ PASSO 4: Signing & Capabilities — iOS (5 min)

### iPhone Target

- [ ] Project → **Targets → AtlasPro**
- [ ] Tab: **Signing & Capabilities**

#### iCloud + CloudKit
- [ ] **+ Capability**
- [ ] Search: **iCloud**
- [ ] Checkbox: **CloudKit** ✓
- [ ] **Container:** `iCloud.com.seu-nome.atlas-pro`

#### Push Notifications
- [ ] **+ Capability**
- [ ] Search: **Push Notifications**
- [ ] ✓ (Xcode configura automaticamente)

#### Background Modes
- [ ] **+ Capability**
- [ ] Search: **Background Modes**
- [ ] Checkboxes:
  - [ ] Location updates
  - [ ] Background processing

#### HealthKit
- [ ] **+ Capability**
- [ ] Search: **HealthKit**
- [ ] ✓

---

## ✅ PASSO 5: Info.plist — iOS (3 min)

- [ ] Project → **Targets → AtlasPro → Info**

Adicione 6 chaves:

```
NSLocationWhenInUseUsageDescription
└─ "Atlas Pro usa localização para rastrear corridas com GPS"

NSLocationAlwaysAndWhenInUseUsageDescription
└─ "Localização necessária durante treinos de cardio"

NSHealthShareUsageDescription
└─ "Atlas Pro sincroniza treinos com Saúde"

NSHealthUpdateUsageDescription
└─ "Salva treinos e dados de cardio no Saúde"

UIBackgroundModes (Array)
├─ location
└─ processing
```

---

## ✅ PASSO 6: Signing & Capabilities — Watch (3 min)

### Watch Target

- [ ] Project → **Targets → AtlasPro Watch**
- [ ] Tab: **Signing & Capabilities**

#### iCloud + CloudKit
- [ ] **+ Capability**
- [ ] **iCloud → CloudKit ✓**
- [ ] **Container:** `iCloud.com.seu-nome.atlas-pro` (MESMO container iOS)

#### HealthKit
- [ ] **+ Capability**
- [ ] **HealthKit ✓**

---

## ✅ PASSO 7: Signing & Capabilities — Widget (2 min)

### Widget Target

- [ ] Project → **Targets → AtlasPro Watch Widget**
- [ ] Tab: **Signing & Capabilities**

#### App Group
- [ ] **+ Capability**
- [ ] **App Group**
- [ ] **Container:** `group.com.seu-nome.atlas-pro.widgets`

---

## ✅ PASSO 8: Código iOS — ContentView (5 min)

### ContentView.swift

- [ ] Abra: `AtlasPro/ContentView.swift`
- [ ] **Selecione tudo** (⌘A)
- [ ] **Delete** (trash)
- [ ] **Cole** todo conteúdo de `AtlasPro-iOS-Enhanced.swift`

**Arquivo:** `/mnt/user-data/outputs/AtlasPro-iOS-Enhanced.swift`

---

## ✅ PASSO 9: Código Watch — ContentView (5 min)

### ContentView.swift (Watch)

- [ ] Abra: `AtlasPro Watch/ContentView.swift`
- [ ] **Selecione tudo** (⌘A)
- [ ] **Delete**
- [ ] **Cole** todo conteúdo de `AtlasPro-watchOS-Enhanced.swift`

**Arquivo:** `/mnt/user-data/outputs/AtlasPro-watchOS-Enhanced.swift`

---

## ✅ PASSO 10: Código Widget (3 min)

### AtlasProWidget.swift

- [ ] Abra: `AtlasPro Watch Widget/AtlasProWidget.swift`
- [ ] **Selecione tudo** (⌘A)
- [ ] **Delete**
- [ ] **Cole** seção de Widget de `AtlasPro-watchOS-Enhanced.swift`

```swift
@main
struct AtlasProWatchWidgetBundle: WidgetBundle { ... }
struct AtlasProWatchComplication: Widget { ... }
struct WatchComplicationEntry: TimelineEntry { ... }
struct WatchTimelineProvider: TimelineProvider { ... }
struct ComplicationWatchView: View { ... }
```

---

## ✅ PASSO 11: Verificar AtlasProApp.swift (2 min)

### iOS

- [ ] Abra: `AtlasPro/AtlasProApp.swift`
- [ ] Verifique:

```swift
@main
struct AtlasProApp: App {
    var body: some Scene {
        WindowGroup {
            iOSContentViewEnhanced()
        }
    }
}
```

### Watch

- [ ] Abra: `AtlasPro Watch/AtlasProApp.swift`
- [ ] Verifique:

```swift
@main
struct AtlasProApp: App {
    var body: some Scene {
        WindowGroup {
            WatchContentViewEnhanced()
        }
    }
}
```

---

## ✅ PASSO 12: Build & Test (5 min)

### Build iPhone

```bash
⌘B  # Build
⌘R  # Run na Simulator ou Device
```

**Esperado:**
- App abre com 5 abas
- Dashboard mostra "Passos: 0" (ou dados reais se conectado)
- Nenhum erro de build

### Build Watch

```bash
# Scheme: AtlasPro Watch (dropdown ao lado de ▶)
⌘B  # Build
⌘R  # Run na Watch Simulator ou Ultra
```

**Esperado:**
- Watch app abre com 3 abas
- Dashboard sincroniza com iPhone
- Complicações aparecem sem erro

### Build Widget

```bash
# Scheme: AtlasPro Watch Widget
⌘B  # Build
# (Widget build como parte do Watch)
```

---

## ✅ PASSO 13: Permissões (First Launch) (2 min)

### Ao rodar pela primeira vez:

Dispositivo pedirá acesso:

- [ ] **"Allow" → Localização** (GPS para corridas)
- [ ] **"Allow" → HealthKit** (Passos, calorias)
- [ ] **"Allow" → Notificações** (Refeições)
- [ ] **"Allow" → iCloud** (CloudKit Sync)

---

## ✅ PASSO 14: Testar Features (10 min)

### iPhone

- [ ] **Dashboard:** Ver número de passos (0 na simulator)
- [ ] **Treinos:** Toque "PUSH A" → veja exercícios
- [ ] **Corridas:** Toque "Começar Corrida" → para depois
- [ ] **Nutrição:** Toggle notificações on/off
- [ ] **Config:** Veja status de sincronização

### Watch

- [ ] Abra app
- [ ] Veja passos/treino/refeição
- [ ] Toque abas
- [ ] Toque complicação na face (se customizou)

### Sincronização

- [ ] Marque treino como completo no iPhone
- [ ] Abra Watch
- [ ] Veja se atualizou

---

## ✅ PASSO 15: Deploy (Opcional)

### Device Real (iPhone + Watch Ultra)

```
1. Conecte iPhone via USB
⌘R  # Instala em iPhone

2. Bluetooth pareia Watch
⌘R  # (Scheme: Watch)
# Instala em Watch
```

### Simulator Completo

```
# Deixe ambas janelas abertas lado-a-lado
# iPhone Simulator + Watch Simulator
# Ambas rodando simultaneamente
```

---

## 📋 Validação Final

### Checklist de Features

```
iPhone:
[ ] Passos aparecem (real ou 0 em simulator)
[ ] Treino PPL carrega (6 dias)
[ ] Corrida salva distância/pace
[ ] Notificações agendadas (4x/dia)
[ ] Dashboard mostra calorias + atividade

Watch:
[ ] Sincroniza passos do iPhone
[ ] Mostra treino do dia
[ ] Complicações renderizam
[ ] Dados atualizam a cada 5 min

CloudKit:
[ ] Nenhum erro CKError
[ ] Dados aparecem em iCloud Dashboard
```

---

## 🚀 Pronto!

Seu app está 100% funcional com:
✅ GPS para corridas
✅ Passos via HealthKit
✅ Push notifications de refeições
✅ Esquema PPL com progresso
✅ Watch Ultra integration completa
✅ Sincronização CloudKit

**Tempo total:** 45-60 minutos

---

## 📖 Próximas Referências

- **Setup detalhado:** `SETUP-AtlasPro-v2-COMPLETO.md`
- **Features em detalhe:** `FEATURES-REFERENCIA-RAPIDA.md`
- **Troubleshooting:** Ver seção 12 do setup

**Bom desenvolvimento! 🚀**
