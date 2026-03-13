# PlantãoMed

Gerenciador de plantões médicos com calendário compartilhável e notificações push.

## Funcionalidades

- Calendário mensal de plantões com filtro por categoria
- CRUD de plantões via Turbo Frames (sem recarregamento de página)
- Criação em série de plantões recorrentes
- Organização por locais e categorias
- Compartilhamento de calendário via link público (sem login)
- Inscrição de visualizadores para notificações push (Web Push / VAPID) ¹
- Autenticação via Google OAuth2
- PWA instalável

> ¹ As notificações push **não funcionam em desenvolvimento local** sem as chaves VAPID configuradas nas credentials. Veja a seção [Configuração de credenciais](#configuração-de-credenciais-google-oauth2-e-web-push).

## Stack

- Ruby 3.3.6 / Rails 8.1.2
- SQLite3 (Solid Queue, Solid Cache, Solid Cable)
- Hotwire (Turbo + Stimulus) + Tailwind CSS 4
- OmniAuth Google OAuth2
- Web Push (VAPID)

---

## Desenvolvimento local com Docker

### Pré-requisitos

- [Docker](https://www.docker.com/get-started) e Docker Compose instalados

### 1. Configurar variáveis de ambiente

Crie o arquivo `.env.development` na raiz do projeto (já ignorado pelo git):

```bash
cp .env.development .env.development.local
```

> O arquivo `.env.development` já existe no repositório como template com comentários.
> A app funciona normalmente sem preencher nada — o login em dev usa a rota `/dev/login`.

### 2. Build e inicialização

```bash
# Primeira vez: build da imagem (cria o banco automaticamente ao subir)
docker compose up --build
```

Nas próximas vezes, apenas:

```bash
docker compose up
```

A app estará disponível em **http://localhost:3000**.

### Login em desenvolvimento

Em desenvolvimento, o Google OAuth não é necessário. Acesse diretamente:

```
http://localhost:3000/dev/login
```

Isso cria (ou reutiliza) um usuário de teste e loga automaticamente.

### Comandos úteis

```bash
# Console Rails
docker compose run --rm web ./bin/rails console

# Rodar todos os specs
docker compose run --rm web bundle exec rspec

# Rodar um spec específico
docker compose run --rm web bundle exec rspec spec/models/shift_spec.rb

# Rodar migrations
docker compose run --rm web ./bin/rails db:migrate

# Ver logs em tempo real
docker compose logs -f

# Parar tudo
docker compose down
```

---

## Configuração de credenciais (Google OAuth2 e Web Push)

Para usar autenticação real e notificações push, adicione as chaves via Rails credentials:

```bash
docker compose run --rm web ./bin/rails credentials:edit
```

Estrutura esperada:

```yaml
google_oauth2:
  client_id: "..."
  client_secret: "..."

vapid:
  public_key: "..."
  private_key: "..."
  subject: "mailto:seu@email.com"
```

Para gerar as chaves VAPID:

```bash
docker compose run --rm web ./bin/rails runner "puts WebPush.generate_key.to_hash"
```

---

## Deploy

O projeto está configurado para deploy com [Kamal](https://kamal-deploy.org). Configure `config/deploy.yml` com os dados da sua VPS antes do primeiro deploy.
