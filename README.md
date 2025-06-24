# Todo System

Sistema de gerenciamento de tarefas (ToDo) com suporte a usuários, perfis, tags e autenticação. Desenvolvido em Ruby on Rails.

## Sumário
- [Descrição](#descrição)
- [Estrutura de Diretórios](#estrutura-de-diretórios)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Instalação](#instalação)
- [Configuração](#configuração)
- [Execução](#execução)
- [Testes](#testes)
- [Como Contribuir](#como-contribuir)
- [Licença](#licença)

## Descrição
Este projeto é uma aplicação web para gerenciamento de tarefas, onde usuários podem criar, editar, remover e categorizar tarefas usando tags. Possui autenticação, perfis de usuário e interface moderna.

## Estrutura de Diretórios
```
app/
  assets/           # Imagens, estilos e JS
  controllers/      # Lógica dos endpoints (MVC)
  helpers/          # Métodos auxiliares para views
  javascript/       # JS customizado e controllers Stimulus
  jobs/             # Jobs para processamento assíncrono
  mailers/          # Lógica de envio de e-mails
  models/           # Modelos ActiveRecord (User, Task, Tag, Profile)
  views/            # Templates das páginas
bin/                # Scripts utilitários
config/             # Configurações do Rails, rotas, banco, etc
config/environments/# Configs por ambiente (dev, prod, test)
db/                 # Migrations, seeds e schema do banco
lib/                # Tarefas customizadas e libs
log/                # Logs da aplicação
public/             # Arquivos públicos (HTML de erro, ícones)
scripts/            # Scripts auxiliares
storage/            # Arquivos de banco SQLite
vendor/             # Dependências de terceiros
```

## Tecnologias Utilizadas
- Ruby on Rails 8
- SQLite3
- Importmap
- Bcrypt (autenticação)

## Instalação
1. **Pré-requisitos:** Ruby >= 3.2, Bundler, Node.js, Yarn (opcional), Docker (opcional)
2. Clone o repositório:
   ```bash
   git clone <repo-url>
   cd todo_system
   ```
3. Instale as dependências:
   ```bash
   bundle install
   ```
4. Configure o banco de dados:
   ```bash
   bin/rails db:setup
   ```

## Configuração
- Variáveis sensíveis estão em `config/credentials.yml.enc`.
- O banco padrão é SQLite (config em `config/database.yml`).
- Para rodar com Docker, utilize o `Dockerfile` e scripts em `bin/`.

## Execução
Para iniciar o servidor local:
```bash
bin/rails server
```
Acesse: http://localhost:3000

## Testes
Para rodar a suíte de testes:
```bash
bin/rails test
```

## Como Contribuir
1. Fork este repositório
2. Crie uma branch: `git checkout -b minha-feature`
3. Faça commits e push: `git push origin minha-feature`
4. Abra um Pull Request

## Licença
Este projeto está sob a licença MIT.

---

### Observações
- As rotas principais estão em `config/routes.rb`.
- Os modelos principais são: `User`, `Task`, `Tag`, `Profile`.
- O sistema utiliza autenticação segura com `has_secure_password`.
- Para dúvidas, consulte os comentários nos arquivos ou abra uma issue.

## Uso de JavaScript no Projeto

O JavaScript é utilizado para adicionar interatividade avançada à interface, manipular tarefas, usuários e tags de forma dinâmica, e integrar ações do frontend diretamente com o backend Rails via requisições AJAX (fetch API).

### Onde o JavaScript está localizado
- **`app/javascript/main.js`**: Arquivo principal de lógica JS customizada. Centraliza toda a manipulação dinâmica de tarefas, tags, usuários, modais e formulários.
- **`app/javascript/`**: Diretório destinado a scripts customizados e controllers JS (caso utilize Stimulus ou outros frameworks).

### Para que o JavaScript é usado
- Listar, criar, editar e excluir tarefas sem recarregar a página.
- Gerenciar tags associadas às tarefas, incluindo busca, filtro, criação e remoção dinâmica.
- Exibir e ocultar formulários e modais (ex: confirmação de exclusão, edição de perfil, configurações).
- Gerenciar usuários (administração, exclusão, atualização de perfil) de forma dinâmica.
- Atualizar a interface em tempo real após operações (ex: adicionar tarefa, remover tag, atualizar perfil).
- Comunicação com o backend Rails via endpoints JSON (`/tasks.json`, `/tags.json`, `/users.json` etc), utilizando fetch API e tokens CSRF para segurança.

### Como o JavaScript é utilizado
- O arquivo `main.js` define uma função `Main` que retorna um objeto com estado e métodos para manipular tarefas, tags, usuários e interface.
- O estado é reativo: arrays como `tasks`, `tags`, `users` são atualizados conforme o usuário interage.
- Métodos assíncronos (`fetchTasks`, `addTask`, `updateTask`, `deleteTask`, etc) fazem requisições AJAX para a API Rails e atualizam a interface conforme a resposta.
- O controle de modais, formulários e menus é feito por variáveis booleanas e métodos JS, sem recarregar a página.
- O JS é exposto globalmente via `window.Main = Main;` para ser acessado em templates ou outros scripts.

#### Exemplo prático
Ao adicionar uma nova tarefa:
```js
async addTask(){
    if (!this.newTaskTitle.trim()) return;
    const response = await fetch('/tasks.json', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': this.getCSRFToken()
        },
        body: JSON.stringify({ title: this.newTaskTitle, description: '', done: false })
    });
    if (response.ok) {
        const newTask = await response.json();
        this.tasks.push(newTask);
        this.newTaskTitle = '';
    }
}
```
Esse método envia a tarefa para o backend Rails, recebe a resposta e atualiza a lista de tarefas na interface, tudo sem recarregar a página.

#### Integração com HTML/ERB
O JS é utilizado em conjunto com atributos e eventos nos templates (ex: onclick, x-data, x-model, ou integração com frameworks como Alpine.js ou Stimulus, se desejado).

#### Segurança
Todas as requisições que alteram dados enviam o token CSRF, garantindo proteção contra ataques cross-site request forgery.

#### Resumo
O JavaScript do projeto é responsável por toda a experiência dinâmica e responsiva da aplicação, tornando o uso mais fluido e moderno, e está centralizado principalmente no arquivo `app/javascript/main.js`.

## O que é Alpine.js? Comparação com jQuery e outros frameworks

**Alpine.js** é um framework JavaScript minimalista para adicionar interatividade reativa diretamente no HTML, inspirado em frameworks modernos como Vue.js, mas com uma abordagem muito mais leve e simples. Ele permite criar componentes dinâmicos usando apenas atributos no HTML, sem a necessidade de uma estrutura complexa ou build tools.

### Características do Alpine.js
- Sintaxe declarativa e intuitiva, baseada em atributos (ex: `x-data`, `x-on`, `x-model`).
- Não exige build step: basta importar o script e usar.
- Ideal para adicionar pequenas interatividades em projetos server-rendered (como Rails, Laravel, Django).
- Reatividade e manipulação de estado local diretamente no HTML.
- Tamanho reduzido (~10kb minificado).

#### Exemplo de uso Alpine.js
```html
<div x-data="{ open: false }">
  <button x-on:click="open = !open">Abrir</button>
  <div x-show="open">Conteúdo do modal</div>
</div>
```

### Comparação com jQuery
| Característica         | Alpine.js                        | jQuery                      |
|-----------------------|----------------------------------|-----------------------------|
| Paradigma             | Declarativo, reativo             | Imperativo, manipulativo    |
| Sintaxe               | Atributos no HTML                | Seletores e métodos JS      |
| Tamanho               | Muito leve (~10kb)               | Médio (~90kb)               |
| Reatividade           | Sim (estado local reativo)       | Não (precisa manipular DOM) |
| Aprendizado           | Muito fácil                      | Fácil                       |
| Build step            | Não necessário                   | Não necessário              |
| Integração            | Ótima com server-rendered        | Ótima com server-rendered   |
| Componentização       | Sim (mini componentes)           | Não                         |
| Modernidade           | Atual, inspirado em Vue/React    | Mais antigo                 |

### Quando usar Alpine.js?
- Quando você quer adicionar interatividade leve e reatividade sem a complexidade de frameworks grandes (React, Vue, Angular).
- Projetos server-rendered (Rails, Laravel, etc) que precisam de um pouco de JS moderno sem SPA.
- Substituir jQuery para manipulação de UI, modais, menus, formulários dinâmicos, etc.

### Resumindo
Alpine.js é uma alternativa moderna, leve e declarativa ao jQuery para adicionar interatividade em páginas HTML, sendo ideal para projetos Rails que não querem a complexidade de SPAs, mas desejam recursos reativos e componentes simples.
