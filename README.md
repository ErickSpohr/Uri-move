<div align="center">

<img src="front/assets/images/logo.png" alt="URI Move" width="160">

# URI Move

**Protótipo acadêmico de um app de caronas entre estudantes da URI.**

[![Acessar o site](https://img.shields.io/badge/Web-Acessar%20o%20site-0B6E99?style=for-the-badge&logo=googlechrome&logoColor=white)](https://uri-move-front.vercel.app/)
[![Baixar APK](https://img.shields.io/badge/Android-Baixar%20APK-0B6E99?style=for-the-badge&logo=android&logoColor=white)](https://github.com/ErickSpohr/Uri-move/releases/download/apk/uri-move.apk)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Laravel](https://img.shields.io/badge/Laravel-FF2D20?logo=laravel&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-green)

</div>

> [!WARNING]
> **Projeto acadêmico, sem vínculo oficial com a URI.** O URI Move foi criado por estudantes como trabalho de disciplina e **não é um serviço oficial, endossado ou mantido pela universidade**. O nome e a identidade visual da URI aparecem apenas para contextualizar o trabalho. O aplicativo é um protótipo: não há garantia de funcionamento, de disponibilidade nem de segurança dos dados, e não deve ser usado para combinar caronas reais.

---

## Sobre

Quem precisa de carona até a URI costuma depender de grupos de mensagens, onde as ofertas se perdem e não há como saber se a pessoa é mesmo da universidade. O **URI Move** organiza isso em um aplicativo exclusivo para a comunidade acadêmica: só entra quem tem e-mail institucional, as caronas são buscadas por destino e horário, e o valor é calculado para dividir o combustível de forma justa.

Projeto desenvolvido por estudantes de Ciência da Computação da **URI Santo Ângelo** nas disciplinas de Interação Humano-Computador e Projeto Integrador II (extensão), seguindo o processo de design centrado no usuário: questionário com 27 estudantes, protótipos de baixa e alta fidelidade e avaliação com usuários.

## Telas

<p align="center">
  <img src="docs/screenshots/login.jpg" width="200" alt="Tela de entrada">
  <img src="docs/screenshots/explorar.jpg" width="200" alt="Explorar caronas">
  <img src="docs/screenshots/publicar.jpg" width="200" alt="Publicar carona">
</p>
<p align="center">
  <img src="docs/screenshots/caronas.jpg" width="200" alt="Minhas caronas">
  <img src="docs/screenshots/cadastro.jpg" width="200" alt="Criar conta">
  <img src="docs/screenshots/veiculo.jpg" width="200" alt="Cadastrar veículo">
</p>

## Funcionalidades

| | |
| --- | --- |
| 🔐 **Acesso seguro** | Cadastro só com e-mail institucional da URI, verificado por código |
| 🗺️ **Busca com mapa** | Filtros por destino, data e período, com o trajeto desenhado no mapa |
| ⛽ **Preço justo** | Valor sugerido pela distância, consumo do veículo e desvio até o embarque; o motorista só pode reduzir |
| 📍 **Ponto de embarque** | O passageiro marca no mapa onde vai esperar |
| 🚗 **Acompanhar o carro** | Posição do motorista em tempo real e aviso quando ele está chegando |
| 💬 **Chat** | Conversa por carona, sem expor o telefone |
| 🔔 **Notificações** | Pedidos, aceites, mensagens e alerta "Me avise quando aparecer" |
| 🔁 **Carona semanal** | Publica a mesma carona em vários dias da semana |
| ⭐ **Confiança** | Avaliações, denúncia e bloqueio de usuários |
| 🌙 **Tema escuro** | Ativado por padrão, com opção de trocar |

## Arquitetura

```
 App Android (APK) ─┐                                   ┌─ PostgreSQL (Supabase)
                    ├─ HTTPS/JSON ─►  API Laravel  ─────┤
 Site (Vercel) ─────┘   (Sanctum)      (Render)         └─ E-mail (Brevo)
                                          │
                                          ├─ Firebase Cloud Messaging ─► notificações no APK
                                          └─ Web Push ─────────────────► notificações no site
```

O site e o APK são o mesmo código Flutter e usam a mesma API. Mapas: OpenStreetMap; rotas: OSRM; busca de endereços: Photon e Nominatim.

| Camada | Tecnologias |
| --- | --- |
| App | Flutter 3.47 (Dart), Material Design 3 |
| API | Laravel 13, PHP 8.4, Sanctum |
| Banco | PostgreSQL (Supabase) |
| Hospedagem | Render (API), Vercel (site), GitHub Releases (APK) |
| CI | GitHub Actions: testes do Flutter e do Laravel e geração do APK |

## Estrutura

- `backend/`: API Laravel, autenticação com Sanctum e PostgreSQL.
- `front/`: aplicativo Flutter, com versão web hospedada na Vercel e APK Android.
- `backend/render.yaml`: modelo de deploy da API no Render, sem credenciais reais.
- `.github/workflows/`: integração contínua e geração do APK.

Consulte o [backlog do projeto](BACKLOG.md) para acompanhar prioridades e validações pendentes.

## Executar localmente

### Windows (automático)

1. Clique duas vezes em `setup.cmd` (uma vez). Instala Git, PHP 8.4, PostgreSQL 16 (senha `postgres`), Composer e Flutter, cria os bancos `urimove` e `urimove_test`, gera o `.env` e aplica migrações com dados demo.
2. Clique duas vezes em `start.cmd` sempre que for usar. Abre a API em `http://127.0.0.1:8000` e o app no navegador.

As contas demo estão em `backend/database/seeders/DemoSeeder.php`. Com `MAIL_MAILER=log`, os códigos de verificação ficam em `backend/storage/logs/laravel.log`.

### Manual

Requisitos: PHP 8.4.1 ou superior (exigido pelo Laravel 13/Symfony 8 do `composer.lock`) com as extensões exigidas pelo Composer, Composer, PostgreSQL e Flutter 3.47.3 (Dart 3.13.3).

Na pasta `backend`:

```sh
composer install
cp .env.example .env
php artisan key:generate
```

No PowerShell, use `Copy-Item .env.example .env` para copiar o arquivo. Crie um banco PostgreSQL chamado `urimove` e configure `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME` e `DB_PASSWORD` no `.env` local. Depois execute:

```sh
php artisan migrate --seed
php artisan serve
```

Os dados demonstrativos são criados somente em ambiente `local` ou `testing`. O seeder demo rejeita execução em produção, inclusive quando chamado diretamente. Com `MAIL_MAILER=log`, os códigos locais são registrados em `backend/storage/logs/laravel.log`.

Em outro terminal, na pasta `front`:

```sh
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://127.0.0.1:8000/api/v1
```

## Verificações

Crie um banco separado chamado `urimove_test`. As configurações padrão para testes estão em `backend/phpunit.xml`: PostgreSQL local, usuário e senha de teste `postgres`. Ajuste essas configurações para seu ambiente de testes, sem apontar para um banco com dados reais: os testes recriam as tabelas.

Na pasta `backend`:

```sh
php artisan config:clear
php artisan test
php vendor/bin/pint --test
```

Na pasta `front`:

```sh
flutter analyze
flutter test
```

## Deploy

A API usa o Dockerfile de `backend`. O modelo `backend/render.yaml` deve ser configurado com as credenciais de seu próprio PostgreSQL. Para Supabase, utilize os dados de conexão do pooler e `DB_SSLMODE=require`. O arquivo `.env.production.example` mostra as variáveis disponíveis sem armazenar segredos.

Configure `APP_ENV=production`, `APP_DEBUG=false` e uma chave persistente `APP_KEY` ou `APP_KEY_BASE64` no provedor. `RUN_MIGRATIONS=true` aplica migrações e os cadastros de campus e cursos durante a inicialização. Esse processo não cria usuários demo. A rota `/up` verifica a disponibilidade da API.

Para enviar códigos pela Brevo, configure no servidor `MAIL_MAILER=brevo`, `BREVO_API_KEY`, `MAIL_FROM_ADDRESS` e `MAIL_FROM_NAME`. O remetente precisa estar verificado na sua conta Brevo. Se sua conta restringir IPs, configure os intervalos de saída do seu provedor na própria Brevo.

Na Vercel, selecione `front` como diretório raiz. Configure `API_URL` com o endereço HTTPS da sua API, incluindo `/api/v1`. O arquivo `front/vercel.json` utiliza `front/scripts/vercel-build.sh` para compilar o aplicativo.

## Credenciais e dados locais

Guarde senhas, chaves de API e conexões reais somente no `.env` local ou nas variáveis secretas do provedor. Esses arquivos, logs e capturas locais dos painéis estão excluídos do Git. Nenhuma chave do servidor deve ser passada ao Flutter: `API_URL` é um endereço público, compilado no aplicativo.

Antes de publicar novos arquivos, revise o conteúdo de `git diff --cached`. Os arquivos de exemplo devem continuar contendo somente valores genéricos.

## Licença

Este projeto é distribuído sob a licença [MIT](LICENSE). Copyright (c) 2026 foxx054. As dependências mantêm suas respectivas licenças.

---

<p align="center">Desenvolvido por estudantes de Ciência da Computação da URI Santo Ângelo · 2026</p>
