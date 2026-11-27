# 🥪 Cantec — Gerenciador de Cardápio para Cantinas

Projeto Final (P2) — Desenvolvimento de Software Multiplataforma · Fatec Osasco
Aluna: Michelle Kaolin Vieira Souza

## 📌 Descrição do aplicativo

O **Cantec** é um aplicativo mobile feito em Flutter para que o responsável por uma cantina
cadastre e gerencie os produtos do seu cardápio (nome, descrição, categoria, preço e estoque).
Ele é a parte de gestão do projeto integrador Cantec (plataforma de pedidos para cantinas).

## ✅ Funcionalidades principais

- **Cadastro de usuário** (nome, e-mail e senha com confirmação)
- **Login** e **logout**
- **Proteção de telas**: Home e formulário só abrem com usuário autenticado (`AuthGuard`)
- **CRUD completo de produtos**
  - **C**riar: botão *Novo produto*
  - **R**ler: lista de produtos com busca por nome
  - **U**pdate: toque no produto para editar
  - **D**eletar: ícone de lixeira, com confirmação
- Cada usuário enxerga **apenas os seus próprios produtos**
- Validação de formulários e tratamento de erros (campos vazios, e-mail inválido,
  senha curta, senhas diferentes, login inválido, e-mail já cadastrado)

## 🛠 Tecnologias utilizadas

| Tecnologia | Uso |
|---|---|
| Flutter / Dart | Aplicativo e interface (Material 3) |
| SQLite (`sqflite`) | Banco de dados local |
| `shared_preferences` | Guardar a sessão do usuário logado |
| `crypto` | Hash SHA-256 das senhas |
| `path` | Caminho do arquivo do banco |

## 🗂 Estrutura do projeto

```
lib/
├── main.dart                  # Tema e rotas
├── routes.dart                # Nomes das rotas
├── models/
│   ├── usuario.dart
│   └── produto.dart
├── services/
│   ├── auth_service.dart      # Cadastro, login, logout, sessão
│   └── database_service.dart  # SQLite e CRUD
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   └── produto_form_screen.dart
├── widgets/
│   ├── auth_guard.dart        # Proteção de telas
│   ├── campo_texto.dart
│   └── produto_card.dart
└── utils/
    └── validators.dart        # Validações dos formulários
```

A lógica está separada em **UI** (`screens` e `widgets`), **serviços** (`services`) e **modelos** (`models`).

## ▶️ Como executar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e um
emulador Android/iOS ou celular conectado (`flutter doctor` deve estar sem erros).

```bash
git clone <https://github.com/MichelleKaolin/Cantec_in_Flutter.git>
cd cantec_flutter

# Gera as pastas de plataforma (android, ios, ...), caso ainda não existam
flutter create . --project-name cantec_flutter --platforms=android,ios

flutter pub get
flutter run
```

Para rodar os testes: `flutter test`

> ⚠️ O SQLite (`sqflite`) funciona em **Android e iOS**. Não use `flutter run -d chrome`.

## 🔐 Autenticação

A autenticação é **local** (sem servidor):

1. No **cadastro**, o e-mail é verificado (não pode repetir) e a senha é transformada em um
   **hash SHA-256 com salt aleatório**; a senha em texto puro nunca é salva.
2. No **login**, o app recalcula o hash da senha digitada e compara com o salvo no banco.
3. A **sessão** é guardada com o id do usuário no `shared_preferences`. O **logout** apaga esse id.
4. O `AuthGuard` verifica a sessão antes de abrir as telas protegidas e, se não houver
   usuário logado, redireciona para o login.

## 🗄 Banco de dados

SQLite local (arquivo `cantec.db`, criado automaticamente na primeira execução) com 2 tabelas:

- `usuarios` (`id`, `nome`, `email` único, `senha_hash`, `salt`)
- `produtos` (`id`, `usuario_id` → `usuarios.id`, `nome`, `descricao`, `preco`, `estoque`, `categoria`)

Todas as operações de CRUD ficam em `lib/services/database_service.dart`.
