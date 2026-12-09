# LaborHub

Aplicativo Flutter que conecta **clientes** a **prestadores de serviço**.

- **Cliente** (pessoa física ou jurídica): cria conta, encontra profissionais (com destaque para os mais bem avaliados do seu estado), vê detalhes e avaliações, solicita serviços, acompanha agendamentos e histórico e avalia o profissional ao final.
- **Profissional**: cadastra e edita seus serviços e o tipo de cobrança, recebe solicitações pendentes, aceita ou recusa, acompanha clientes ativos, finaliza o serviço informando valor e descrição e consulta histórico, agenda e avaliações recebidas.
- **Geral**: login com sessão, recuperação de senha por e-mail, edição de perfil com preenchimento de endereço por CEP, notificações push (Firebase) e cópia local em SQLite para abrir offline.

**Stack:** Flutter/Dart · API PHP 8.3 · MySQL 8 · Docker Compose (API, MySQL, phpMyAdmin, Mailpit) · SQLite · Firebase Cloud Messaging.

## Como rodar

**Pré-requisitos:** Flutter (SDK `^3.13.0`) e Docker com Compose.

1. Suba o backend (API + banco):

   ```sh
   cp .env.example .env          # troque as senhas e preencha APP_SECRET (openssl rand -hex 32)
   docker compose up -d --build
   ```

2. Instale as dependências e rode o app:

   ```sh
   flutter pub get
   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080 --dart-define=ALLOW_LOCAL_HTTP=true
   ```

   No **emulador Android**, use `API_BASE_URL=http://10.0.2.2:8080`.

Detalhes do ambiente, contrato da API, banco e problemas comuns: [docs/ambiente.md](docs/ambiente.md).

## Quem fez o quê

Levantamento feito a partir do histórico de commits (`git log`) da branch `main`, até 08/12/2026.

| Integrante | Commits* | Principais contribuições |
| --- | --- | --- |
| **Felipe Gomes** ([felipeferreiraag0](mailto:felipeferreiraag0@gmail.com)) | 95 | Entidades, models, DAOs e repositories de usuário, pessoa física/jurídica, endereço e serviços; telas de escolha de usuário e cadastro de cliente (PF/PJ) e endereço; cadastro de serviços do profissional; tela de detalhes do profissional e modal de solicitação de serviço; home do profissional com solicitações pendentes, aceitar/recusar, clientes ativos e finalização com valor e descrição; notificações push (Firebase); listagem de comentários/avaliações; home do cliente com profissionais mais avaliados do mesmo estado; busca de CEP na edição de perfil; correções de regras de negócio e ajustes finais de UI/UX. |
| **Dheniel Rodrigues Luis** ([@dheniiel](https://github.com/dheniiel)) | 43 | Criação e estrutura inicial do projeto Flutter; classe padrão de formulários e padronização de elementos; tela de login e home do cliente; model e repository de profissional; telas de editar perfil, agendamento, histórico de agendamentos e encontrar profissionais; integração dos repositories e da API com dados reais; implementação da API de CEP; migration e telas de avaliação de profissionais; novo layout e navegação entre telas; ajustes para rodar em Windows e Android; documentação da API. |
| **Carlos Eduardo** ([@KaduDLF](https://github.com/KaduDLF)) | 4 | Telas de histórico e agendamentos do profissional; correção do fluxo de solicitações; ajustes no servidor. |

\* Commits próprios, sem contar merges.

**Commits gerados por ferramentas de IA** (revisados e integrados pela equipe via pull request):

- **Codex**: recuperação de senha por e-mail (PR #10) e correção do envio de senha no cadastro (PR #11).
- **Claude**: migração do backend para API PHP + MySQL em Docker, SMTP, sessão e SQLite offline (PR #22).
