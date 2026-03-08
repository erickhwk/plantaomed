# PlantãoMed — Especificação Técnica e Regras de Negócio

**Versão:** 1.1
**Data:** 08/03/2026
**Metodologia:** Spec Driven Development (SDD)

---

## 1. Visão Geral do Produto

### 1.1 Problema

Um médico anestesiologista gerencia sua agenda de plantões manualmente através de uma planilha Excel com 40+ abas mensais. O processo é propenso a erros, difícil de consultar rapidamente e impossível de compartilhar de forma prática com outras pessoas.

### 1.2 Solução

Aplicação web responsiva (mobile-first) em Ruby on Rails, instalável como **PWA (Progressive Web App)**, que substitui a planilha por uma agenda digital de plantões com visualização por calendário mensal, dividida em períodos DIA e NOITE, com suporte a categorização, anotações, notificações push e compartilhamento de leitura.

### 1.3 Usuários

| Papel | Descrição |
|-------|-----------|
| **Proprietário** | O médico (único). Cria, edita e gerencia toda a agenda. Autenticação via OAuth. |
| **Visualizador** | Pessoas com quem a agenda é compartilhada (via link). Podem visualizar os plantões e optar por receber notificações diárias. Não precisam de conta. |

---

## 2. Regras de Negócio

### 2.1 Estrutura da Agenda

- **RN-001:** Cada dia do calendário é dividido em exatamente dois períodos: **DIA** (convenção: 07:00–19:00) e **NOITE** (convenção: 19:00–07:00 do dia seguinte).
- **RN-002:** Cada período pode conter **zero ou um** plantão registrado.
- **RN-003:** Um plantão é composto por: data, período (dia/noite), local, categoria, e anotações opcionais.
- **RN-004:** Um dia sem plantões registrados é considerado **folga**.

### 2.2 Locais (Workplaces)

- **RN-005:** Os locais de plantão são cadastrados pelo proprietário e reutilizados na agenda. Exemplos extraídos da planilha atual: Grajaú, Sorocabana, Mario Degni, Mario Covas, Brigadeiro, Bela Vista, Lefort, H. Brasil, Residência, entre outros.
- **RN-006:** Cada local possui um nome e uma cor opcional para diferenciação visual no calendário.
- **RN-007:** O local "RESIDÊNCIA" e "AULA" são locais especiais que representam atividades de formação, não plantões remunerados, mas devem aparecer no calendário da mesma forma.

### 2.3 Categorias de Plantão

- **RN-008:** Todo plantão possui obrigatoriamente uma categoria, dentre:

| Categoria | Cor padrão | Descrição |
|-----------|------------|-----------|
| **Plantão** | Branco/sem cor | Plantão fixo regular da escala |
| **Troca** | Amarelo | Plantão que foi trocado com outro médico |
| **Plantão PG** | Verde | Plantão vinculado à pós-graduação/residência |
| **Coringa** | Ciano | Plantão extra, avulso ou de última hora |

- **RN-009:** O proprietário pode criar novas categorias com nome e cor customizados.

### 2.4 Anotações

- **RN-010:** Cada plantão pode ter uma anotação de texto livre (até 500 caracteres) para registrar detalhes como horários específicos ("19h-23h"), nomes de colegas envolvidos em trocas ("Troca dia 9 pelo dia 1 com Leticia"), ou qualquer observação relevante.

### 2.5 Compartilhamento

- **RN-011:** O proprietário pode gerar um **link de compartilhamento** (token único) que permite a qualquer pessoa visualizar a agenda em modo somente leitura.
- **RN-012:** O link pode ser revogado a qualquer momento pelo proprietário, invalidando o acesso.
- **RN-013:** Visualizadores que acessam via link compartilhado podem opcionalmente se registrar (nome + e-mail ou telefone) para receber **notificações diárias**.
- **RN-014:** O proprietário pode ver a lista de visualizadores registrados e removê-los individualmente.

### 2.6 Notificações

- **RN-015:** Notificações são enviadas diariamente às **19:00** (configurável) do dia anterior ao plantão.
- **RN-016:** O conteúdo da notificação inclui: data, período(s) com plantão, local(is), categoria(s) e anotações.
- **RN-017:** Se o dia seguinte for folga, a notificação informa: "Amanhã (DD/MM) é folga."
- **RN-018:** O canal **primário** de notificação é **Web Push (PWA)**. O canal **secundário** (fallback) é **e-mail**. O usuário pode ativar ambos ou apenas um.
- **RN-019:** O proprietário também recebe suas próprias notificações, com opção de desativar.
- **RN-020:** Visualizadores (subscribers) que ativam notificações podem optar por Web Push, e-mail ou ambos.

### 2.7 PWA (Progressive Web App)

- **RN-021:** A aplicação é instalável como PWA em dispositivos móveis e desktop. Ao acessar pelo navegador, o usuário recebe o prompt "Adicionar à tela inicial".
- **RN-022:** O Service Worker é responsável por: cache de assets para funcionamento offline básico (visualização do último calendário carregado) e recebimento de Web Push Notifications.
- **RN-023:** Web Push utiliza o protocolo VAPID (Voluntary Application Server Identification), eliminando a necessidade de serviços terceiros de push.
- **RN-024:** Cada dispositivo gera uma **push subscription** (endpoint + chaves) que é armazenada no servidor. Um mesmo usuário/subscriber pode ter múltiplas subscriptions (ex: celular + desktop).
- **RN-025:** Se o envio de push falhar (subscription expirada/revogada), o sistema marca a subscription como inativa e tenta o fallback por e-mail se configurado.

---

## 3. Arquitetura da Aplicação

### 3.1 Stack Tecnológico

| Camada | Tecnologia | Justificativa |
|--------|------------|---------------|
| **Framework** | Ruby on Rails 8.x | Convenção sobre configuração, SDD nativo com RSpec |
| **Ruby** | 3.3+ | Versão estável mais recente |
| **Banco de dados** | SQLite3 (migração para PostgreSQL possível — ver seção 11) | Simples, sem servidor, ideal para app single-user em VPS |
| **Frontend** | Hotwire (Turbo + Stimulus) | SPA-like sem JS framework separado, nativo do Rails 8 |
| **CSS** | Tailwind CSS 4 | Utility-first, mobile-first, setup simplificado no Rails 8 |
| **PWA** | Service Worker + Web App Manifest | App instalável, push notifications, cache offline |
| **Push** | Web Push (VAPID) via gem `web-push` | Notificações nativas no mobile/desktop sem app store |
| **Autenticação** | OmniAuth (Google + Apple) | OAuth 2.0, sem gestão de senhas |
| **Jobs** | Solid Queue | Background jobs nativo do Rails 8, sem Redis |
| **Cache** | Solid Cache | Cache em SQLite, sem Redis |
| **Mailer** | Action Mailer + SMTP | Notificações por e-mail (fallback) |
| **Servidor** | Puma | Padrão do Rails, multi-thread |
| **Deploy** | Kamal 2 | Deploy containerizado padrão do Rails 8 |
| **CI/CD** | GitHub Actions | Pipeline de testes e deploy automático |

### 3.2 Por que Rails 8 com SQLite?

O Rails 8 trouxe suporte de primeira classe ao SQLite para produção, com Solid Queue, Solid Cache e Solid Cable eliminando a necessidade de Redis. Para uma aplicação single-user com volume baixo de dados, SQLite oferece desempenho superior (sem latência de rede para o banco), simplicidade operacional (backup = copiar um arquivo) e custo zero de infraestrutura adicional.

### 3.3 Diagrama de Componentes

```
┌─────────────────────────────────────────────────────┐
│                    VPS Hostinger                     │
│                                                      │
│  ┌─────────────────────────────────────────────┐    │
│  │              Docker (via Kamal)              │    │
│  │                                              │    │
│  │  ┌──────────┐  ┌───────────┐  ┌──────────┐ │    │
│  │  │  Puma    │  │  Solid    │  │  SQLite  │ │    │
│  │  │  (web)   │──│  Queue    │──│  (DB)    │ │    │
│  │  └──────────┘  │  (jobs)   │  └──────────┘ │    │
│  │       │        └───────────┘       │        │    │
│  │       │                            │        │    │
│  │  ┌──────────┐              ┌──────────────┐ │    │
│  │  │  Action  │              │ Solid Cache  │ │    │
│  │  │  Mailer  │              │ (SQLite)     │ │    │
│  │  └──────────┘              └──────────────┘ │    │
│  └─────────────────────────────────────────────┘    │
│                                                      │
│  ┌──────────┐                                       │
│  │  Nginx   │  (reverse proxy + SSL via Let's       │
│  │          │   Encrypt, gerenciado pelo Kamal)      │
│  └──────────┘                                       │
└─────────────────────────────────────────────────────┘
```

---

## 4. Modelo de Dados

### 4.1 Diagrama ER

```
┌──────────────┐       ┌──────────────────┐       ┌──────────────┐
│    users     │       │     shifts       │       │  workplaces  │
├──────────────┤       ├──────────────────┤       ├──────────────┤
│ id (PK)      │──┐    │ id (PK)          │    ┌──│ id (PK)      │
│ provider     │  │    │ user_id (FK)     │────┘  │ user_id (FK) │
│ uid          │  │    │ workplace_id(FK) │───────│ name         │
│ name         │  ├───>│ category_id (FK) │───┐   │ color        │
│ email        │  │    │ date             │   │   │ active       │
│ avatar_url   │  │    │ period (enum)    │   │   │ created_at   │
│ notify_self  │  │    │ notes            │   │   │ updated_at   │
│ notify_time  │  │    │ created_at       │   │   └──────────────┘
│ notify_push  │  │    │ updated_at       │   │
│ notify_email │  │    └──────────────────┘   │   ┌──────────────┐
│ created_at   │  │                            │   │  categories  │
│ updated_at   │  │                            │   ├──────────────┤
└──────────────┘  │    ┌──────────────────┐    └──>│ id (PK)      │
       │          │    │  share_links     │        │ user_id (FK) │
       │          │    ├──────────────────┤        │ name         │
       │          └───>│ id (PK)          │        │ color        │
       │               │ user_id (FK)     │        │ default      │
       │               │ token (unique)   │        │ created_at   │
       │               │ active           │        │ updated_at   │
       │               │ created_at       │        └──────────────┘
       │               │ updated_at       │
       │               └──────────────────┘
       │                      │
       │                      │ 1:N
       │                      ▼
       │               ┌──────────────────┐
       │               │   subscribers    │
       │               ├──────────────────┤
       │               │ id (PK)          │
       │               │ share_link_id(FK)│
       │               │ name             │
       │               │ email            │
       │               │ notify_push      │
       │               │ notify_email     │
       │               │ created_at       │
       │               │ updated_at       │
       │               └──────────────────┘
       │                      │
       │                      │ 1:N (polymorphic)
       │                      │
       ├──────────────────────┘
       │
       ▼
┌─────────────────────────┐
│   push_subscriptions    │
├─────────────────────────┤
│ id (PK)                 │
│ pushable_type (poly)    │  ← "User" ou "Subscriber"
│ pushable_id (poly)      │
│ endpoint                │
│ p256dh_key              │
│ auth_key                │
│ active                  │
│ user_agent              │
│ created_at              │
│ updated_at              │
└─────────────────────────┘
```

### 4.2 Detalhamento das Tabelas

#### `users`
Armazena o proprietário da agenda (único registro ativo esperado).

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| provider | string | NOT NULL | Provedor OAuth ("google" ou "apple") |
| uid | string | NOT NULL | ID único do provedor OAuth |
| name | string | NOT NULL | Nome do usuário |
| email | string | NOT NULL, UNIQUE | E-mail do usuário |
| avatar_url | string | | URL do avatar do provedor |
| notify_self | boolean | DEFAULT true | Receber notificações próprias |
| notify_time | time | DEFAULT "19:00" | Horário de disparo das notificações |
| notify_push | boolean | DEFAULT true | Receber via Web Push |
| notify_email | boolean | DEFAULT false | Receber via e-mail (fallback) |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(provider, uid)`

#### `workplaces`
Locais/hospitais onde os plantões acontecem.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| user_id | integer | FK → users | |
| name | string | NOT NULL | Nome do local |
| color | string | DEFAULT "#6B7280" | Cor hex para exibição no calendário |
| active | boolean | DEFAULT true | Soft-delete: locais inativos não aparecem para seleção |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(user_id, name)`, `INDEX(user_id, active)`

#### `categories`
Classificação dos tipos de plantão.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| user_id | integer | FK → users | |
| name | string | NOT NULL | Nome da categoria |
| color | string | NOT NULL | Cor hex |
| default | boolean | DEFAULT false | Se é a categoria padrão pré-selecionada |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(user_id, name)`

**Seed data (4 categorias iniciais):**
- Plantão (#FFFFFF, default: true)
- Troca (#FBBF24)
- Plantão PG (#34D399)
- Coringa (#22D3EE)

#### `shifts`
Cada registro representa um plantão em um período de um dia.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| user_id | integer | FK → users | |
| workplace_id | integer | FK → workplaces | |
| category_id | integer | FK → categories | |
| date | date | NOT NULL | Data do plantão |
| period | integer | NOT NULL | Enum: 0 = dia, 1 = noite |
| notes | text | | Anotações livres (max 500 chars) |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(user_id, date, period)` — impede dois plantões no mesmo período do mesmo dia.
`INDEX(user_id, date)` — consultas por range de datas (visualização mensal).

#### `share_links`
Links de compartilhamento da agenda.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| user_id | integer | FK → users | |
| token | string | NOT NULL, UNIQUE | Token aleatório (SecureRandom.urlsafe_base64(16)) |
| active | boolean | DEFAULT true | Link ativo/revogado |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(token)`, `INDEX(user_id, active)`

#### `subscribers`
Visualizadores que optaram por receber notificações.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| share_link_id | integer | FK → share_links | |
| name | string | NOT NULL | |
| email | string | NOT NULL | |
| notify_push | boolean | DEFAULT true | Receber via Web Push |
| notify_email | boolean | DEFAULT false | Receber via e-mail (fallback) |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(share_link_id, email)`

#### `push_subscriptions`
Subscriptions Web Push (VAPID) — polimórfica, pertence a User ou Subscriber.

| Coluna | Tipo | Constraint | Descrição |
|--------|------|------------|-----------|
| id | integer | PK | |
| pushable_type | string | NOT NULL | "User" ou "Subscriber" (polymorphic) |
| pushable_id | integer | NOT NULL | ID do User ou Subscriber |
| endpoint | text | NOT NULL, UNIQUE | URL do push service (gerado pelo browser) |
| p256dh_key | string | NOT NULL | Chave pública do cliente (Base64) |
| auth_key | string | NOT NULL | Auth secret do cliente (Base64) |
| active | boolean | DEFAULT true | Inativa se o push service retornar 410 Gone |
| user_agent | string | | Identificação do dispositivo (ex: "Chrome/Android") |
| created_at | datetime | NOT NULL | |
| updated_at | datetime | NOT NULL | |

**Índices:** `UNIQUE(endpoint)`, `INDEX(pushable_type, pushable_id, active)`

---

## 5. API e Rotas

### 5.1 Rotas da Aplicação

```ruby
# config/routes.rb

Rails.application.routes.draw do
  # --- Autenticação ---
  get  "/auth/:provider/callback", to: "sessions#create"
  get  "/auth/failure",            to: "sessions#failure"
  delete "/logout",                to: "sessions#destroy"

  # --- App (autenticado) ---
  root "calendar#index"

  # Calendário (visualização principal)
  get "calendar(/:year/:month)", to: "calendar#show", as: :calendar

  # Plantões (CRUD via Turbo Frames)
  resources :shifts, only: [:new, :create, :edit, :update, :destroy]

  # Locais
  resources :workplaces, only: [:index, :new, :create, :edit, :update]

  # Categorias
  resources :categories, only: [:index, :new, :create, :edit, :update]

  # Configurações (notificações, perfil)
  resource :settings, only: [:show, :update]

  # Push Subscriptions (owner)
  resources :push_subscriptions, only: [:create, :destroy]

  # Compartilhamento
  resources :share_links, only: [:index, :create, :destroy]

  # --- PWA ---
  get "manifest",      to: "pwa#manifest", as: :pwa_manifest
  get "service-worker", to: "pwa#service_worker", as: :pwa_service_worker

  # --- Público (via token) ---
  get "shared/:token",             to: "shared_calendar#show", as: :shared_calendar
  get "shared/:token/:year/:month", to: "shared_calendar#show"

  # Inscrição para notificações (visualizador)
  resources :subscribers, only: [:new, :create, :destroy],
            path: "shared/:token/subscribe"

  # Push Subscriptions (subscriber)
  post "shared/:token/push_subscriptions",
       to: "subscriber_push_subscriptions#create",
       as: :subscriber_push_subscriptions
  delete "shared/:token/push_subscriptions/:id",
         to: "subscriber_push_subscriptions#destroy",
         as: :subscriber_push_subscription
end
```

### 5.2 Controllers

| Controller | Responsabilidade |
|------------|-----------------|
| `SessionsController` | Login/logout via OmniAuth |
| `CalendarController` | Renderiza a view de calendário mensal (autenticado) |
| `ShiftsController` | CRUD de plantões (Turbo Frames para edição inline) |
| `WorkplacesController` | CRUD de locais |
| `CategoriesController` | CRUD de categorias |
| `SettingsController` | Configurações do usuário (inclui preferências de notificação) |
| `PushSubscriptionsController` | Registra/remove push subscriptions do owner |
| `ShareLinksController` | Gestão de links de compartilhamento |
| `SharedCalendarController` | Visualização pública da agenda via token |
| `SubscribersController` | Inscrição de visualizadores para notificações |
| `SubscriberPushSubscriptionsController` | Registra/remove push subscriptions de subscribers |
| `PwaController` | Serve o manifest.json e o service-worker.js |

---

## 6. Interface (Wireframes Conceituais)

### 6.1 Tela Principal — Calendário Mensal

```
┌─────────────────────────────────────────────────────────┐
│  PlantãoMed                    [Config] [Compartilhar]  │
│                                                          │
│  ◄  Março 2026  ►                                       │
│                                                          │
│  SEG    TER    QUA    QUI    SEX    SAB    DOM           │
│ ┌──────┬──────┬──────┬──────┬──────┬──────┬──────┐      │
│ │      │      │      │      │      │      │  1   │      │
│ │      │      │      │      │      │      │      │      │
│ │      │      │      │      │      │      │      │      │
│ ├──────┼──────┼──────┼──────┼──────┼──────┼──────┤      │
│ │  2   │  3   │  4   │  5   │  6   │  7   │  8   │      │
│ │ ┌──┐ │ ┌──┐ │ ┌──┐ │ ┌──┐ │ ┌──┐ │ ┌──┐ │      │      │
│ │ │D │ │ │D │ │ │D │ │ │D │ │ │D │ │ │D │ │      │      │
│ │ │GR│ │ │RE│ │ │RE│ │ │AB│ │ │RE│ │ │TK│ │      │      │
│ │ └──┘ │ └──┘ │ └──┘ │ └──┘ │ └──┘ │ └──┘ │      │      │
│ │      │ ┌──┐ │      │      │      │      │      │      │
│ │      │ │N │ │      │      │      │      │      │      │
│ │      │ │RE│ │      │      │      │      │      │      │
│ │      │ └──┘ │      │      │      │      │      │      │
│ ├──────┼──────┼──────┼──────┼──────┼──────┼──────┤      │
│ │  ... │      │      │      │      │      │      │      │
│ └──────┴──────┴──────┴──────┴──────┴──────┴──────┘      │
│                                                          │
│  Legenda: ■ Plantão  ■ Troca  ■ PG  ■ Coringa          │
└─────────────────────────────────────────────────────────┘

Cada célula de dia mostra:
 ┌──────────┐
 │ 15       │  ← número do dia
 │ ┌─D────┐ │  ← badge DIA com cor da categoria
 │ │Grajaú│ │     e nome abreviado do local
 │ └──────┘ │
 │ ┌─N────┐ │  ← badge NOITE
 │ │Lefort│ │
 │ └──────┘ │
 └──────────┘

Clique na célula → abre modal/drawer para criar/editar plantão
```

### 6.2 Modal de Criação/Edição de Plantão

```
┌──────────────────────────────────┐
│  Plantão — 15/03/2026            │
│                                   │
│  Período:  (●) Dia  ( ) Noite   │
│                                   │
│  Local:    [Grajaú         ▼]   │
│                                   │
│  Categoria: [Plantão       ▼]   │
│                                   │
│  Anotações:                      │
│  ┌────────────────────────────┐  │
│  │ 19h-23h                   │  │
│  └────────────────────────────┘  │
│                                   │
│  [Cancelar]          [Salvar]    │
└──────────────────────────────────┘
```

### 6.3 Visão Compartilhada (Público)

Mesmo layout do calendário, mas sem opções de edição. Exibe um banner no topo: "Agenda de Dr. Murilo — Somente visualização" e um botão "Receber notificações" para inscrição.

---

## 7. Specs (RSpec) — Estrutura

### 7.1 Estrutura de Diretórios

```
spec/
├── models/
│   ├── user_spec.rb
│   ├── shift_spec.rb
│   ├── workplace_spec.rb
│   ├── category_spec.rb
│   ├── share_link_spec.rb
│   ├── subscriber_spec.rb
│   └── push_subscription_spec.rb
├── requests/
│   ├── sessions_spec.rb
│   ├── calendar_spec.rb
│   ├── shifts_spec.rb
│   ├── workplaces_spec.rb
│   ├── categories_spec.rb
│   ├── settings_spec.rb
│   ├── push_subscriptions_spec.rb
│   ├── share_links_spec.rb
│   ├── shared_calendar_spec.rb
│   ├── subscribers_spec.rb
│   └── pwa_spec.rb
├── jobs/
│   └── daily_notification_job_spec.rb
├── mailers/
│   └── notification_mailer_spec.rb
├── services/
│   └── web_push_service_spec.rb
├── system/
│   ├── calendar_navigation_spec.rb
│   ├── shift_management_spec.rb
│   ├── sharing_flow_spec.rb
│   └── subscriber_flow_spec.rb
├── support/
│   ├── omniauth_helpers.rb
│   └── factory_bot.rb
└── factories/
    ├── users.rb
    ├── shifts.rb
    ├── workplaces.rb
    ├── categories.rb
    ├── share_links.rb
    ├── subscribers.rb
    └── push_subscriptions.rb
```

### 7.2 Model Specs

#### `spec/models/shift_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Shift, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:workplace) }
    it { is_expected.to belong_to(:category) }
  end

  describe "validations" do
    subject { build(:shift) }

    it { is_expected.to validate_presence_of(:date) }
    it { is_expected.to validate_presence_of(:period) }
    it { is_expected.to define_enum_for(:period).with_values(day: 0, night: 1) }

    it "validates uniqueness of date scoped to user and period" do
      existing = create(:shift)
      duplicate = build(:shift,
        user: existing.user,
        date: existing.date,
        period: existing.period
      )
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:date]).to include(
        "já possui um plantão neste período"
      )
    end

    it "allows same date with different periods" do
      existing = create(:shift, period: :day)
      other = build(:shift,
        user: existing.user,
        date: existing.date,
        period: :night
      )
      expect(other).to be_valid
    end

    it "validates notes length (max 500 chars)" do
      shift = build(:shift, notes: "a" * 501)
      expect(shift).not_to be_valid
    end

    it "allows notes up to 500 chars" do
      shift = build(:shift, notes: "a" * 500)
      expect(shift).to be_valid
    end
  end

  describe "scopes" do
    describe ".for_month" do
      it "returns shifts within the given month" do
        march_shift = create(:shift, date: Date.new(2026, 3, 15))
        april_shift = create(:shift, date: Date.new(2026, 4, 1))

        result = Shift.for_month(2026, 3)
        expect(result).to include(march_shift)
        expect(result).not_to include(april_shift)
      end
    end

    describe ".for_date" do
      it "returns shifts for the given date" do
        today_shift = create(:shift, date: Date.today)
        tomorrow_shift = create(:shift, date: Date.tomorrow)

        expect(Shift.for_date(Date.today)).to include(today_shift)
        expect(Shift.for_date(Date.today)).not_to include(tomorrow_shift)
      end
    end

    describe ".chronological" do
      it "orders by date asc then period asc (day before night)" do
        night = create(:shift, date: Date.today, period: :night)
        day = create(:shift, date: Date.today, period: :day,
                     user: night.user)

        expect(Shift.chronological).to eq([day, night])
      end
    end
  end
end
```

#### `spec/models/user_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:shifts).dependent(:destroy) }
    it { is_expected.to have_many(:workplaces).dependent(:destroy) }
    it { is_expected.to have_many(:categories).dependent(:destroy) }
    it { is_expected.to have_many(:share_links).dependent(:destroy) }
    it { is_expected.to have_many(:push_subscriptions).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:provider) }
    it { is_expected.to validate_presence_of(:uid) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_uniqueness_of(:uid).scoped_to(:provider) }
  end

  describe ".from_omniauth" do
    let(:auth_hash) do
      OmniAuth::AuthHash.new(
        provider: "google_oauth2",
        uid: "123456",
        info: {
          name: "Dr. Murilo",
          email: "murilo@example.com",
          image: "https://example.com/avatar.jpg"
        }
      )
    end

    context "when user does not exist" do
      it "creates a new user" do
        expect { User.from_omniauth(auth_hash) }.to change(User, :count).by(1)
      end

      it "seeds default categories for the new user" do
        user = User.from_omniauth(auth_hash)
        expect(user.categories.count).to eq(4)
        expect(user.categories.pluck(:name)).to contain_exactly(
          "Plantão", "Troca", "Plantão PG", "Coringa"
        )
      end
    end

    context "when user already exists" do
      before { User.from_omniauth(auth_hash) }

      it "returns the existing user" do
        expect { User.from_omniauth(auth_hash) }.not_to change(User, :count)
      end

      it "updates user info from provider" do
        auth_hash.info.name = "Dr. Murilo Souza"
        user = User.from_omniauth(auth_hash)
        expect(user.name).to eq("Dr. Murilo Souza")
      end
    end
  end
end
```

#### `spec/models/workplace_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Workplace, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:shifts) }
  end

  describe "validations" do
    subject { build(:workplace) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:user_id).case_insensitive }
  end

  describe "scopes" do
    describe ".active" do
      it "returns only active workplaces" do
        active = create(:workplace, active: true)
        inactive = create(:workplace, active: false, user: active.user)

        expect(Workplace.active).to include(active)
        expect(Workplace.active).not_to include(inactive)
      end
    end

    describe ".alphabetical" do
      it "orders workplaces by name" do
        user = create(:user)
        b = create(:workplace, name: "Brigadeiro", user: user)
        a = create(:workplace, name: "ABC", user: user)

        expect(Workplace.alphabetical).to eq([a, b])
      end
    end
  end

  describe "#deactivate!" do
    it "sets active to false instead of destroying" do
      workplace = create(:workplace)
      workplace.deactivate!
      expect(workplace.reload.active).to be false
    end
  end
end
```

#### `spec/models/share_link_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe ShareLink, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:subscribers).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:token) }
    it { is_expected.to validate_uniqueness_of(:token) }
  end

  describe "token generation" do
    it "generates a unique token before validation on create" do
      link = build(:share_link, token: nil)
      link.valid?
      expect(link.token).to be_present
      expect(link.token.length).to be >= 16
    end
  end

  describe "#revoke!" do
    it "sets active to false" do
      link = create(:share_link)
      link.revoke!
      expect(link.reload.active).to be false
    end

    it "does not delete associated subscribers" do
      link = create(:share_link)
      create(:subscriber, share_link: link)
      link.revoke!
      expect(link.subscribers.count).to eq(1)
    end
  end
end
```

#### `spec/models/subscriber_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Subscriber, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:share_link) }
    it { is_expected.to have_many(:push_subscriptions).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:subscriber) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to allow_value("test@example.com").for(:email) }
    it { is_expected.not_to allow_value("invalid").for(:email) }
    it { is_expected.to validate_uniqueness_of(:email).scoped_to(:share_link_id) }
  end

  describe "notification preferences" do
    it "defaults to push enabled, email disabled" do
      subscriber = build(:subscriber)
      expect(subscriber.notify_push).to be true
      expect(subscriber.notify_email).to be false
    end
  end
end
```

#### `spec/models/category_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Category, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:shifts) }
  end

  describe "validations" do
    subject { build(:category) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:color) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:user_id) }
  end
end
```

#### `spec/models/push_subscription_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe PushSubscription, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:pushable) }
  end

  describe "validations" do
    subject { build(:push_subscription) }

    it { is_expected.to validate_presence_of(:endpoint) }
    it { is_expected.to validate_presence_of(:p256dh_key) }
    it { is_expected.to validate_presence_of(:auth_key) }
    it { is_expected.to validate_uniqueness_of(:endpoint) }
  end

  describe "polymorphic association" do
    it "can belong to a User" do
      user = create(:user)
      sub = create(:push_subscription, pushable: user)
      expect(sub.pushable).to eq(user)
      expect(user.push_subscriptions).to include(sub)
    end

    it "can belong to a Subscriber" do
      subscriber = create(:subscriber)
      sub = create(:push_subscription, pushable: subscriber)
      expect(sub.pushable).to eq(subscriber)
      expect(subscriber.push_subscriptions).to include(sub)
    end
  end

  describe "scopes" do
    describe ".active" do
      it "returns only active subscriptions" do
        active = create(:push_subscription, active: true)
        inactive = create(:push_subscription, active: false)

        expect(PushSubscription.active).to include(active)
        expect(PushSubscription.active).not_to include(inactive)
      end
    end
  end

  describe "#deactivate!" do
    it "marks the subscription as inactive" do
      sub = create(:push_subscription)
      sub.deactivate!
      expect(sub.reload.active).to be false
    end
  end
end
```

### 7.2.1 Service Specs

#### `spec/services/web_push_service_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebPushService do
  let(:push_subscription) { create(:push_subscription) }

  describe "#send_notification" do
    let(:payload) do
      {
        title: "PlantãoMed",
        body: "Amanhã: Dia — Grajaú, Noite — Lefort",
        icon: "/icon-192.png",
        url: "/calendar/2026/3"
      }
    end

    it "sends a web push notification" do
      service = described_class.new(push_subscription)

      expect(WebPush).to receive(:payload_send).with(
        hash_including(
          message: payload.to_json,
          endpoint: push_subscription.endpoint,
          p256dh: push_subscription.p256dh_key,
          auth: push_subscription.auth_key
        )
      )

      service.send_notification(payload)
    end

    context "when subscription is expired (410 Gone)" do
      it "deactivates the subscription" do
        service = described_class.new(push_subscription)

        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::ExpiredSubscription)

        service.send_notification(payload)
        expect(push_subscription.reload.active).to be false
      end
    end

    context "when subscription is invalid (404)" do
      it "deactivates the subscription" do
        service = described_class.new(push_subscription)

        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::InvalidSubscription)

        service.send_notification(payload)
        expect(push_subscription.reload.active).to be false
      end
    end
  end
end
```

### 7.3 Request Specs

#### `spec/requests/calendar_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Calendar", type: :request do
  let(:user) { create(:user) }

  before { sign_in(user) }

  describe "GET /" do
    it "redirects to the current month calendar" do
      get root_path
      today = Date.today
      expect(response).to redirect_to(calendar_path(today.year, today.month))
    end
  end

  describe "GET /calendar/:year/:month" do
    it "returns success" do
      get calendar_path(2026, 3)
      expect(response).to have_http_status(:ok)
    end

    it "displays shifts for the requested month" do
      shift = create(:shift, user: user, date: Date.new(2026, 3, 15))

      get calendar_path(2026, 3)
      expect(response.body).to include(shift.workplace.name)
    end

    it "does not display shifts from other months" do
      april_shift = create(:shift, user: user, date: Date.new(2026, 4, 1))

      get calendar_path(2026, 3)
      expect(response.body).not_to include(april_shift.workplace.name)
    end

    it "handles invalid month gracefully" do
      get calendar_path(2026, 13)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "unauthenticated access" do
    before { sign_out }

    it "redirects to login" do
      get calendar_path(2026, 3)
      expect(response).to redirect_to(root_path)
    end
  end
end
```

#### `spec/requests/shifts_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Shifts", type: :request do
  let(:user) { create(:user) }
  let(:workplace) { create(:workplace, user: user) }
  let(:category) { user.categories.find_by(default: true) }

  before { sign_in(user) }

  describe "POST /shifts" do
    let(:valid_params) do
      {
        shift: {
          date: "2026-03-15",
          period: "day",
          workplace_id: workplace.id,
          category_id: category.id,
          notes: "19h-23h, cobrindo Letícia"
        }
      }
    end

    it "creates a shift and responds with turbo_stream" do
      expect {
        post shifts_path, params: valid_params,
             headers: { "Accept" => "text/vnd.turbo-stream.html" }
      }.to change(Shift, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    end

    it "rejects duplicate period on the same day" do
      create(:shift, user: user, date: "2026-03-15", period: :day)

      expect {
        post shifts_path, params: valid_params
      }.not_to change(Shift, :count)
    end

    it "allows creating both day and night shifts on the same date" do
      create(:shift, user: user, date: "2026-03-15", period: :day)

      night_params = valid_params.deep_merge(shift: { period: "night" })
      expect {
        post shifts_path, params: night_params
      }.to change(Shift, :count).by(1)
    end
  end

  describe "PATCH /shifts/:id" do
    let(:shift) { create(:shift, user: user) }

    it "updates the shift" do
      new_workplace = create(:workplace, user: user, name: "Novo Local")
      patch shift_path(shift), params: {
        shift: { workplace_id: new_workplace.id }
      }
      expect(shift.reload.workplace).to eq(new_workplace)
    end

    it "does not allow updating another user's shift" do
      other_user = create(:user, email: "other@example.com",
                          uid: "other_uid")
      other_shift = create(:shift, user: other_user)

      patch shift_path(other_shift), params: {
        shift: { notes: "hacked" }
      }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /shifts/:id" do
    it "destroys the shift" do
      shift = create(:shift, user: user)
      expect {
        delete shift_path(shift)
      }.to change(Shift, :count).by(-1)
    end
  end
end
```

#### `spec/requests/shared_calendar_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "SharedCalendar", type: :request do
  let(:user) { create(:user) }
  let(:share_link) { create(:share_link, user: user) }

  describe "GET /shared/:token" do
    context "with a valid, active token" do
      it "returns success" do
        get shared_calendar_path(share_link.token)
        expect(response).to have_http_status(:ok)
      end

      it "displays the current month calendar in read-only mode" do
        shift = create(:shift, user: user, date: Date.today)
        get shared_calendar_path(share_link.token)
        expect(response.body).to include(shift.workplace.name)
        expect(response.body).not_to include("Editar")
      end
    end

    context "with a revoked token" do
      before { share_link.revoke! }

      it "returns not found" do
        get shared_calendar_path(share_link.token)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "with an invalid token" do
      it "returns not found" do
        get shared_calendar_path("invalid_token")
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
```

#### `spec/requests/push_subscriptions_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PushSubscriptions", type: :request do
  let(:user) { create(:user) }

  before { sign_in(user) }

  describe "POST /push_subscriptions" do
    let(:valid_params) do
      {
        push_subscription: {
          endpoint: "https://fcm.googleapis.com/fcm/send/abc123",
          p256dh_key: Base64.urlsafe_encode64(SecureRandom.random_bytes(65)),
          auth_key: Base64.urlsafe_encode64(SecureRandom.random_bytes(16)),
          user_agent: "Chrome/122"
        }
      }
    end

    it "creates a push subscription for the current user" do
      expect {
        post push_subscriptions_path, params: valid_params
      }.to change(user.push_subscriptions, :count).by(1)

      expect(response).to have_http_status(:created)
    end

    it "returns existing subscription if endpoint already exists" do
      create(:push_subscription,
             pushable: user,
             endpoint: valid_params[:push_subscription][:endpoint])

      expect {
        post push_subscriptions_path, params: valid_params
      }.not_to change(PushSubscription, :count)

      expect(response).to have_http_status(:ok)
    end

    it "reactivates an inactive subscription for the same endpoint" do
      sub = create(:push_subscription,
                   pushable: user,
                   endpoint: valid_params[:push_subscription][:endpoint],
                   active: false)

      post push_subscriptions_path, params: valid_params
      expect(sub.reload.active).to be true
    end
  end

  describe "DELETE /push_subscriptions/:id" do
    it "destroys the push subscription" do
      sub = create(:push_subscription, pushable: user)

      expect {
        delete push_subscription_path(sub)
      }.to change(PushSubscription, :count).by(-1)
    end

    it "does not allow deleting another user's subscription" do
      other = create(:user, email: "other@example.com", uid: "other")
      sub = create(:push_subscription, pushable: other)

      delete push_subscription_path(sub)
      expect(response).to have_http_status(:not_found)
    end
  end
end
```

#### `spec/requests/pwa_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PWA", type: :request do
  describe "GET /manifest" do
    it "returns the web app manifest as JSON" do
      get pwa_manifest_path

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/json")

      manifest = JSON.parse(response.body)
      expect(manifest["name"]).to eq("PlantãoMed")
      expect(manifest["display"]).to eq("standalone")
      expect(manifest["start_url"]).to eq("/")
      expect(manifest["icons"]).to be_present
    end
  end

  describe "GET /service-worker" do
    it "returns JavaScript" do
      get pwa_service_worker_path

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("javascript")
    end

    it "includes push event handler" do
      get pwa_service_worker_path
      expect(response.body).to include("push")
    end
  end
end
```

### 7.4 Job Specs

#### `spec/jobs/daily_notification_job_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe DailyNotificationJob, type: :job do
  let(:user) { create(:user, notify_self: true, notify_push: true, notify_email: false) }

  describe "#perform" do
    context "when tomorrow has shifts" do
      let!(:day_shift) do
        create(:shift, user: user, date: Date.tomorrow, period: :day)
      end
      let!(:night_shift) do
        create(:shift, user: user, date: Date.tomorrow, period: :night)
      end

      context "push notifications" do
        let!(:push_sub) { create(:push_subscription, pushable: user) }

        it "sends push notification to owner" do
          expect(WebPushService).to receive(:new)
            .with(push_sub).and_call_original
          allow_any_instance_of(WebPushService)
            .to receive(:send_notification)

          described_class.perform_now
        end

        it "includes shift details in the push payload" do
          allow_any_instance_of(WebPushService)
            .to receive(:send_notification) do |_service, payload|
              expect(payload[:body]).to include(day_shift.workplace.name)
              expect(payload[:body]).to include(night_shift.workplace.name)
            end

          described_class.perform_now
        end

        it "sends push to all active devices of the owner" do
          push_sub_2 = create(:push_subscription, pushable: user)
          inactive = create(:push_subscription,
                           pushable: user, active: false)

          expect(WebPushService).to receive(:new).twice.and_call_original
          allow_any_instance_of(WebPushService)
            .to receive(:send_notification)

          described_class.perform_now
        end
      end

      context "email fallback" do
        before { user.update!(notify_push: false, notify_email: true) }

        it "sends email notification to owner" do
          expect {
            described_class.perform_now
          }.to change { ActionMailer::Base.deliveries.count }.by(1)
        end

        it "includes shift details in the email" do
          described_class.perform_now
          mail = ActionMailer::Base.deliveries.last
          expect(mail.body.encoded).to include(day_shift.workplace.name)
        end
      end

      context "both channels enabled" do
        let!(:push_sub) { create(:push_subscription, pushable: user) }
        before { user.update!(notify_push: true, notify_email: true) }

        it "sends both push and email" do
          allow_any_instance_of(WebPushService)
            .to receive(:send_notification)

          expect {
            described_class.perform_now
          }.to change { ActionMailer::Base.deliveries.count }.by(1)
        end
      end

      context "subscriber notifications" do
        let(:link) { create(:share_link, user: user) }

        it "sends push to subscribers with push enabled" do
          subscriber = create(:subscriber,
                             share_link: link, notify_push: true)
          push_sub = create(:push_subscription, pushable: subscriber)

          allow_any_instance_of(WebPushService)
            .to receive(:send_notification)

          # Owner (push) + Subscriber (push)
          expect(WebPushService).to receive(:new).twice.and_call_original

          create(:push_subscription, pushable: user)
          described_class.perform_now
        end

        it "sends email to subscribers with email enabled" do
          create(:subscriber,
                 share_link: link,
                 notify_push: false, notify_email: true)

          user.update!(notify_push: false, notify_email: true)

          expect {
            described_class.perform_now
          }.to change { ActionMailer::Base.deliveries.count }.by(2)
        end

        it "does not notify subscribers of revoked links" do
          link.update!(active: false)
          subscriber = create(:subscriber,
                             share_link: link, notify_push: true)
          create(:push_subscription, pushable: subscriber)

          expect(WebPushService).not_to receive(:new)
            .with(having_attributes(pushable: subscriber))

          # Only the owner's push subscription
          create(:push_subscription, pushable: user)
          allow_any_instance_of(WebPushService)
            .to receive(:send_notification)
          described_class.perform_now
        end
      end
    end

    context "when tomorrow is a day off" do
      let!(:push_sub) { create(:push_subscription, pushable: user) }

      it "sends a 'folga' push notification" do
        allow_any_instance_of(WebPushService)
          .to receive(:send_notification) do |_service, payload|
            expect(payload[:body]).to include("folga")
          end

        described_class.perform_now
      end

      it "sends 'folga' email when email is enabled" do
        user.update!(notify_push: false, notify_email: true)
        described_class.perform_now
        mail = ActionMailer::Base.deliveries.last
        expect(mail.body.encoded).to include("folga")
      end
    end

    context "when owner has notify_self disabled" do
      before { user.update!(notify_self: false) }
      let!(:push_sub) { create(:push_subscription, pushable: user) }

      it "does not send to owner" do
        create(:shift, user: user, date: Date.tomorrow)

        expect(WebPushService).not_to receive(:new)
        expect {
          described_class.perform_now
        }.not_to(change { ActionMailer::Base.deliveries.count })
      end
    end

    context "push failure with email fallback" do
      let!(:push_sub) { create(:push_subscription, pushable: user) }
      before { user.update!(notify_push: true, notify_email: true) }

      it "still sends email even if push fails" do
        create(:shift, user: user, date: Date.tomorrow)

        allow_any_instance_of(WebPushService)
          .to receive(:send_notification)
          .and_raise(WebPush::ExpiredSubscription)

        expect {
          described_class.perform_now
        }.to change { ActionMailer::Base.deliveries.count }.by(1)
      end
    end
  end
end
```

### 7.5 Mailer Specs

#### `spec/mailers/notification_mailer_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe NotificationMailer, type: :mailer do
  let(:user) { create(:user) }

  describe "#daily_shifts" do
    let(:shifts) do
      [
        create(:shift, user: user, date: Date.tomorrow,
               period: :day),
        create(:shift, user: user, date: Date.tomorrow,
               period: :night)
      ]
    end

    let(:mail) do
      described_class.daily_shifts(
        email: user.email,
        name: user.name,
        date: Date.tomorrow,
        shifts: shifts
      )
    end

    it "sends to the correct recipient" do
      expect(mail.to).to eq([user.email])
    end

    it "includes the date in the subject" do
      formatted = I18n.l(Date.tomorrow, format: :long)
      expect(mail.subject).to include(formatted)
    end

    it "includes workplace names in the body" do
      shifts.each do |shift|
        expect(mail.body.encoded).to include(shift.workplace.name)
      end
    end

    it "includes period labels" do
      expect(mail.body.encoded).to include("Dia")
      expect(mail.body.encoded).to include("Noite")
    end

    it "includes notes when present" do
      shifts.first.update!(notes: "19h-23h")
      expect(mail.body.encoded).to include("19h-23h")
    end
  end

  describe "#daily_day_off" do
    let(:mail) do
      described_class.daily_day_off(
        email: user.email,
        name: user.name,
        date: Date.tomorrow
      )
    end

    it "includes 'folga' in the body" do
      expect(mail.body.encoded).to include("folga")
    end
  end
end
```

### 7.6 System Specs

#### `spec/system/shift_management_spec.rb`

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Shift Management", type: :system do
  let(:user) { create(:user) }

  before do
    driven_by(:rack_test)
    sign_in(user)
    create(:workplace, user: user, name: "Grajaú")
  end

  it "creates a day shift by clicking on a calendar day" do
    visit calendar_path(2026, 3)

    within("#day-2026-03-15") do
      click_on "+"
    end

    select "Dia", from: "Período"
    select "Grajaú", from: "Local"
    select "Plantão", from: "Categoria"
    fill_in "Anotações", with: "Cobrindo Letícia"
    click_on "Salvar"

    within("#day-2026-03-15") do
      expect(page).to have_content("Grajaú")
      expect(page).to have_content("D")
    end
  end

  it "edits an existing shift" do
    create(:shift, user: user, date: "2026-03-15", period: :day,
           workplace: Workplace.find_by(name: "Grajaú"))
    new_workplace = create(:workplace, user: user, name: "Lefort")

    visit calendar_path(2026, 3)

    within("#day-2026-03-15") do
      click_on "Grajaú"
    end

    select "Lefort", from: "Local"
    click_on "Salvar"

    within("#day-2026-03-15") do
      expect(page).to have_content("Lefort")
      expect(page).not_to have_content("Grajaú")
    end
  end

  it "deletes a shift" do
    create(:shift, user: user, date: "2026-03-15", period: :day,
           workplace: Workplace.find_by(name: "Grajaú"))

    visit calendar_path(2026, 3)

    within("#day-2026-03-15") do
      click_on "Grajaú"
    end

    accept_confirm do
      click_on "Excluir"
    end

    within("#day-2026-03-15") do
      expect(page).not_to have_content("Grajaú")
    end
  end
end
```

### 7.7 Factories

#### `spec/factories/`

```ruby
# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    provider { "google_oauth2" }
    sequence(:uid) { |n| "uid_#{n}" }
    name { "Dr. Murilo" }
    sequence(:email) { |n| "murilo#{n}@example.com" }
    avatar_url { "https://example.com/avatar.jpg" }
    notify_self { true }
    notify_time { "19:00" }
    notify_push { true }
    notify_email { false }

    after(:create) do |user|
      if user.categories.empty?
        create(:category, user: user, name: "Plantão",
               color: "#FFFFFF", default: true)
        create(:category, user: user, name: "Troca",
               color: "#FBBF24")
        create(:category, user: user, name: "Plantão PG",
               color: "#34D399")
        create(:category, user: user, name: "Coringa",
               color: "#22D3EE")
      end
    end
  end
end

# spec/factories/workplaces.rb
FactoryBot.define do
  factory :workplace do
    user
    sequence(:name) { |n| "Hospital #{n}" }
    color { "#6B7280" }
    active { true }
  end
end

# spec/factories/categories.rb
FactoryBot.define do
  factory :category do
    user
    sequence(:name) { |n| "Categoria #{n}" }
    color { "#6B7280" }
    default { false }
  end
end

# spec/factories/shifts.rb
FactoryBot.define do
  factory :shift do
    user
    workplace { association :workplace, user: user }
    category { user.categories.find_by(default: true) || association(:category, user: user, default: true) }
    date { Date.today }
    period { :day }
    notes { nil }
  end
end

# spec/factories/share_links.rb
FactoryBot.define do
  factory :share_link do
    user
    token { SecureRandom.urlsafe_base64(16) }
    active { true }
  end
end

# spec/factories/subscribers.rb
FactoryBot.define do
  factory :subscriber do
    share_link
    name { "Maria" }
    sequence(:email) { |n| "subscriber#{n}@example.com" }
    notify_push { true }
    notify_email { false }
  end
end

# spec/factories/push_subscriptions.rb
FactoryBot.define do
  factory :push_subscription do
    association :pushable, factory: :user
    sequence(:endpoint) { |n| "https://fcm.googleapis.com/fcm/send/#{SecureRandom.hex(32)}_#{n}" }
    p256dh_key { Base64.urlsafe_encode64(SecureRandom.random_bytes(65)) }
    auth_key { Base64.urlsafe_encode64(SecureRandom.random_bytes(16)) }
    active { true }
    user_agent { "Mozilla/5.0 (Linux; Android 14) Chrome/122" }
  end
end
```

---

## 8. Configuração de Deploy (VPS Hostinger)

### 8.1 Requisitos da VPS

| Recurso | Mínimo recomendado |
|---------|-------------------|
| RAM | 1 GB (2 GB recomendado) |
| CPU | 1 vCPU |
| Disco | 20 GB SSD |
| SO | Ubuntu 22.04 ou 24.04 LTS |
| Docker | 24+ (instalado via Kamal) |

### 8.2 Kamal — Configuração

```yaml
# config/deploy.yml

service: plantaomed

image: seu-usuario/plantaomed

servers:
  web:
    hosts:
      - <IP_DA_VPS_HOSTINGER>
    options:
      memory: 512m
    labels:
      traefik.http.routers.plantaomed.rule: Host(`plantaomed.seudominio.com.br`)
      traefik.http.routers.plantaomed.tls.certresolver: letsencrypt

proxy:
  ssl: true
  host: plantaomed.seudominio.com.br

registry:
  server: ghcr.io
  username: seu-usuario-github
  password:
    - KAMAL_REGISTRY_PASSWORD

env:
  clear:
    RAILS_ENV: production
    RAILS_LOG_TO_STDOUT: "1"
    RAILS_SERVE_STATIC_FILES: "1"
    LANG: pt_BR.UTF-8
  secret:
    - SECRET_KEY_BASE
    - GOOGLE_CLIENT_ID
    - GOOGLE_CLIENT_SECRET
    - APPLE_CLIENT_ID
    - APPLE_CLIENT_SECRET
    - VAPID_PUBLIC_KEY
    - VAPID_PRIVATE_KEY
    - VAPID_SUBJECT
    - SMTP_ADDRESS
    - SMTP_USERNAME
    - SMTP_PASSWORD

volumes:
  - "plantaomed_storage:/rails/storage"

asset_path: /rails/public/assets

readiness_delay: 5
```

### 8.3 Dockerfile

```dockerfile
# Dockerfile
ARG RUBY_VERSION=3.3
FROM ruby:${RUBY_VERSION}-slim AS base

WORKDIR /rails

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test"

# Build stage
FROM base AS build

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential git pkg-config \
    node-terser libsqlite3-dev && \
    rm -rf /var/lib/apt/lists/*

COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache

COPY . .

RUN SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

# Final stage
FROM base

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl libsqlite3-0 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build /rails /rails

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash && \
    chown -R rails:rails db log storage tmp

USER 1000:1000

ENTRYPOINT ["/rails/bin/docker-entrypoint"]

EXPOSE 3000
CMD ["./bin/rails", "server"]
```

### 8.4 docker-entrypoint

```bash
#!/bin/bash -e

# Roda migrations automaticamente no deploy
if [ "${*}" == "./bin/rails server" ]; then
  ./bin/rails db:prepare
fi

exec "${@}"
```

### 8.5 Backup do SQLite

```bash
# Script de backup (cron diário na VPS)
# /opt/scripts/backup-plantaomed.sh

#!/bin/bash
BACKUP_DIR="/opt/backups/plantaomed"
CONTAINER_NAME="plantaomed-web"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

docker exec "$CONTAINER_NAME" \
  sqlite3 /rails/storage/production.sqlite3 ".backup /tmp/backup.db"

docker cp "$CONTAINER_NAME:/tmp/backup.db" \
  "$BACKUP_DIR/plantaomed_${DATE}.sqlite3"

# Mantém apenas os últimos 30 backups
ls -t "$BACKUP_DIR"/*.sqlite3 | tail -n +31 | xargs -r rm

echo "Backup criado: plantaomed_${DATE}.sqlite3"
```

### 8.6 Checklist de Deploy

1. **VPS:** Provisionar VPS na Hostinger com Ubuntu 24.04
2. **DNS:** Apontar domínio/subdomínio para o IP da VPS
3. **Docker:** Instalar Docker na VPS (`curl -fsSL https://get.docker.com | sh`)
4. **SSH:** Configurar chave SSH para acesso sem senha
5. **Secrets:** Configurar `.kamal/secrets` com todas as variáveis de ambiente
6. **OAuth:** Registrar app no Google Cloud Console e Apple Developer Portal
7. **VAPID:** Gerar par de chaves VAPID (`bundle exec rails web_push:generate_keys`) e adicionar ao `.kamal/secrets`
8. **SMTP:** Configurar provedor de e-mail (recomendado: Brevo free tier ou Mailgun)
8. **Deploy:** `kamal setup` (primeiro deploy) ou `kamal deploy` (atualizações)
9. **Backup:** Configurar cron para backup diário do SQLite
10. **Monitoramento:** Configurar healthcheck com UptimeRobot (free)

---

## 9. Gems do Projeto

```ruby
# Gemfile

source "https://rubygems.org"

ruby "~> 3.3"

gem "rails", "~> 8.0"
gem "sqlite3", "~> 2.0"
gem "puma", ">= 5.0"
gem "propshaft"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "jbuilder"
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "kamal", require: false
gem "thruster", require: false
gem "bootsnap", require: false

# Autenticação OAuth
gem "omniauth"
gem "omniauth-google-oauth2"
gem "omniauth-apple"
gem "omniauth-rails_csrf_protection"

# Web Push Notifications (VAPID)
gem "web-push"

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false

  # Testing
  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails"
  gem "shoulda-matchers"
  gem "faker"
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
end
```

---

## 10. Cronograma de Implementação (Sugestão)

### Fase 1 — Fundação (Semanas 1-2)
- Setup do projeto Rails 8 com RSpec, FactoryBot e Shoulda Matchers
- Modelagem: migrations, models, validações (incluindo push_subscriptions)
- Rodar e passar todos os model specs
- Autenticação com OmniAuth (Google)

### Fase 2 — CRUD e Calendário (Semanas 3-4)
- CalendarController com visualização mensal
- ShiftsController com CRUD via Turbo Frames
- WorkplacesController e CategoriesController
- UI mobile-first com Tailwind
- Request specs passando

### Fase 3 — PWA e Notificações Push (Semana 5)
- PWA: manifest.json, Service Worker, ícones, splash screens
- Web Push: VAPID keys, PushSubscriptionsController, WebPushService
- Stimulus controller para solicitar permissão e registrar push subscription
- DailyNotificationJob com Solid Queue (push + email fallback)
- Push subscription, job e service specs passando

### Fase 4 — Compartilhamento (Semana 6)
- ShareLinksController e SharedCalendarController
- SubscribersController com opção de push/email
- SubscriberPushSubscriptionsController
- Notificações para subscribers (push + email)
- Request e system specs passando

### Fase 5 — Deploy e Polimento (Semana 7)
- Configuração Kamal + Dockerfile
- Deploy na VPS Hostinger
- Backup automatizado do SQLite
- System specs (Capybara)
- Testes de aceitação finais

---

## 11. PWA — Detalhes de Implementação

### 11.1 Web App Manifest

```json
// GET /manifest → app/views/pwa/manifest.json.erb
{
  "name": "PlantãoMed",
  "short_name": "Plantão",
  "description": "Agenda de plantões médicos",
  "start_url": "/",
  "display": "standalone",
  "orientation": "portrait",
  "theme_color": "#1E40AF",
  "background_color": "#F8FAFC",
  "icons": [
    { "src": "/icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "/icon-512.png", "sizes": "512x512", "type": "image/png" },
    { "src": "/icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ]
}
```

### 11.2 Service Worker (Estrutura)

```javascript
// GET /service-worker → app/views/pwa/service_worker.js.erb

const CACHE_NAME = "plantaomed-v1";
const OFFLINE_URLS = ["/", "/offline"];

// Install — cache assets essenciais
self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(OFFLINE_URLS))
  );
  self.skipWaiting();
});

// Activate — limpa caches antigos
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k))
      )
    )
  );
  self.clients.claim();
});

// Fetch — network first, fallback to cache
self.addEventListener("fetch", (event) => {
  if (event.request.mode === "navigate") {
    event.respondWith(
      fetch(event.request).catch(() => caches.match("/offline"))
    );
  }
});

// Push — exibe notificação nativa
self.addEventListener("push", (event) => {
  const data = event.data?.json() || {};
  const options = {
    body: data.body || "Você tem plantões amanhã",
    icon: "/icon-192.png",
    badge: "/badge-72.png",
    data: { url: data.url || "/" },
    vibrate: [200, 100, 200],
    tag: "plantaomed-daily",
    renotify: true
  };

  event.waitUntil(
    self.registration.showNotification(data.title || "PlantãoMed", options)
  );
});

// Notification click — abre a app
self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const url = event.notification.data?.url || "/";
  event.waitUntil(
    clients.matchAll({ type: "window" }).then((windowClients) => {
      const existing = windowClients.find((c) => c.url.includes(url));
      return existing ? existing.focus() : clients.openWindow(url);
    })
  );
});
```

### 11.3 WebPushService

```ruby
# app/services/web_push_service.rb

class WebPushService
  def initialize(push_subscription)
    @subscription = push_subscription
  end

  def send_notification(payload)
    WebPush.payload_send(
      message: payload.to_json,
      endpoint: @subscription.endpoint,
      p256dh: @subscription.p256dh_key,
      auth: @subscription.auth_key,
      vapid: {
        subject: ENV.fetch("VAPID_SUBJECT"),
        public_key: ENV.fetch("VAPID_PUBLIC_KEY"),
        private_key: ENV.fetch("VAPID_PRIVATE_KEY")
      },
      ttl: 86_400 # 24 horas
    )
  rescue WebPush::ExpiredSubscription, WebPush::InvalidSubscription
    @subscription.deactivate!
  rescue WebPush::PayloadTooLarge => e
    Rails.logger.error("Push payload too large: #{e.message}")
  end
end
```

### 11.4 Stimulus Controller para Push Registration

```javascript
// app/javascript/controllers/push_controller.js

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    vapidPublicKey: String,
    subscribeUrl: String
  }

  async connect() {
    if (!("serviceWorker" in navigator) || !("PushManager" in window)) {
      this.element.style.display = "none"
      return
    }
  }

  async subscribe() {
    try {
      const permission = await Notification.requestPermission()
      if (permission !== "granted") return

      const registration = await navigator.serviceWorker.ready
      const subscription = await registration.pushManager.subscribe({
        userVisibleOnly: true,
        applicationServerKey: this.urlBase64ToUint8Array(this.vapidPublicKeyValue)
      })

      const json = subscription.toJSON()
      const csrfToken = document.querySelector("meta[name='csrf-token']")?.content

      await fetch(this.subscribeUrlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": csrfToken
        },
        body: JSON.stringify({
          push_subscription: {
            endpoint: json.endpoint,
            p256dh_key: json.keys.p256dh,
            auth_key: json.keys.auth,
            user_agent: navigator.userAgent
          }
        })
      })

      this.element.textContent = "Notificações ativadas ✓"
      this.element.disabled = true
    } catch (error) {
      console.error("Push subscription failed:", error)
    }
  }

  urlBase64ToUint8Array(base64String) {
    const padding = "=".repeat((4 - base64String.length % 4) % 4)
    const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/")
    const rawData = atob(base64)
    return Uint8Array.from([...rawData].map((char) => char.charCodeAt(0)))
  }
}
```

### 11.5 Compatibilidade

| Plataforma | Web Push | PWA Install |
|------------|----------|-------------|
| Android (Chrome) | Sim | Sim |
| iOS (Safari 16.4+) | Sim | Sim (via "Add to Home Screen") |
| Desktop (Chrome/Edge/Firefox) | Sim | Sim |
| Desktop (Safari) | Sim (macOS Ventura+) | Não |

**Nota:** No iOS, Web Push só funciona quando a PWA está instalada (adicionada à tela inicial). A aplicação deve guiar o usuário com instruções de instalação antes de solicitar permissão de push.

---

## 12. Guia de Migração SQLite → PostgreSQL

Esta seção documenta o caminho de migração para quando/se a aplicação precisar escalar além do cenário single-user.

### 12.1 Quando Migrar

A migração para PostgreSQL é recomendada quando:
- A aplicação passar a suportar múltiplos médicos com acesso simultâneo
- O volume de dados ultrapassar 1 GB
- Houver necessidade de funcionalidades exclusivas do PostgreSQL (full-text search avançado, JSONB, etc.)

### 12.2 Práticas Adotadas para Facilitar a Migração

O projeto já segue práticas que tornam a migração transparente:

- **Sem SQL raw específico do SQLite:** Todas as queries usam a interface do ActiveRecord.
- **Tipos padrão nas migrations:** `string`, `text`, `integer`, `boolean`, `date`, `datetime`, `time` — todos mapeiam diretamente entre SQLite e PostgreSQL.
- **Enum via integer:** O campo `period` usa `enum` do Rails com valor integer, compatível com ambos.
- **Sem triggers ou stored procedures:** Toda lógica de negócio está nos models Ruby.
- **Índices via migrations:** Criados de forma agnóstica ao banco.

### 12.3 Passo a Passo

```bash
# 1. Alterar Gemfile
# Substituir:  gem "sqlite3", "~> 2.0"
# Por:         gem "pg", "~> 1.5"
bundle install

# 2. Atualizar config/database.yml
# production:
#   adapter: postgresql
#   encoding: unicode
#   pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
#   url: <%= ENV["DATABASE_URL"] %>

# 3. Criar o banco PostgreSQL
rails db:create RAILS_ENV=production

# 4. Rodar migrations no novo banco
rails db:migrate RAILS_ENV=production

# 5. Migrar dados do SQLite para PostgreSQL
# Opção A — via pgloader (recomendado para grandes volumes):
pgloader sqlite:///rails/storage/production.sqlite3 \
         postgresql://user:pass@host/plantaomed_production

# Opção B — via seeds/export (para volumes pequenos):
# Exportar dados do SQLite com um rake task customizado
# e importar via Rails console ou db:seed

# 6. Atualizar Solid Queue/Cache para PostgreSQL
# Alterar config/queue.yml e config/cache.yml para usar
# o adapter postgresql ao invés de sqlite

# 7. Atualizar deploy.yml (Kamal)
# Adicionar DATABASE_URL aos secrets
# Remover volume do SQLite

# 8. Rodar a suite de testes
RAILS_ENV=test rails db:create db:migrate
bundle exec rspec
```

### 12.4 Estimativa de Esforço

Para o escopo atual (single-user, volume baixo), a migração é estimada em **2–4 horas** de trabalho, incluindo testes. O principal risco é na migração de dados, que deve ser validada com cuidado.

