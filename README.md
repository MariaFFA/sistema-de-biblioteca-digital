# Desafio Backend Rails - Sistema de Biblioteca Digital

API RESTful desenvolvida em Ruby on Rails para gerenciar uma plataforma de biblioteca digital, permitindo o cadastro e gerenciamento de materiais (livros, artigos, vídeos) associados a autores (pessoas ou instituições).

## 💻 Sobre o Projeto

* **Linguagem:** Ruby 3.1.2
* **Framework:** Ruby on Rails 7.2.2.2 (API-only mode)
* **Banco de Dados:** PostgreSQL
* **Autenticação:** Devise + Devise-JWT (Tokens JWT)
* **Paginação:** Gem Kaminari
* **Testes:** Minitest (Framework padrão do Rails)

## ✨ Funcionalidades Implementadas

* [x] Autenticação de usuários via e-mail e senha (JWT).
* [x] Cadastro de Autores (Pessoa e Instituição) com validações.
* [x] Cadastro de Materiais (Livro, Artigo, Vídeo) usando STI, com validações genéricas e específicas.
* [x] Associação polimórfica entre Materiais e Autores.
* [x] Associação entre Material e Usuário criador.
* [x] Busca de Materiais por título, descrição ou nome do autor.
* [x] Paginação nos resultados da busca.
* [x] Regra de permissão: Apenas o criador pode alterar ou remover um material.
* [x] Validação de status para Materiais.
* [x] Consumo de API externa (OpenLibrary) para auto-preenchimento de dados de Livros via ISBN.
* [x] Testes automatizados para Modelos e Controllers.
* [x] Documentação (este README).
* [x] Deploy online.
* [ ] (Opcional) GraphQL.
* [ ] (Opcional) Documentação Interativa (Swagger/Rswag).
* [ ] (Opcional) Mini Frontend.

## ⚙️ Configuração do Ambiente de Desenvolvimento

Instruções para configurar o ambiente e rodar o projeto localmente.

1.  **Pré-requisitos:**
    * Ruby (versão 3.1.2, instalada via rbenv/asdf é recomendado)
    * Bundler (`gem install bundler`)
    * Node.js (LTS recomendado)
    * Yarn (`npm install -g yarn`)
    * PostgreSQL (serviço rodando e usuário criado - veja [um guia de exemplo](https://www.digitalocean.com/community/tutorials/how-to-install-and-use-postgresql-on-ubuntu-22-04) se precisar)

2.  **Clonar o Repositório:**
    ```bash
    git clone [https://github.com/MariaFFA/sistema-de-biblioteca-digital.git](https://github.com/MariaFFA/sistema-de-biblioteca-digital.git)
    cd sistema-de-biblioteca-digital
    ```

3.  **Instalar Dependências:**
    ```bash
    bundle install
    yarn install
    ```

4.  **Configurar Variáveis de Ambiente e Segredos:**
    * O segredo JWT é gerenciado pelo `config/credentials.yml.enc`. Se precisar gerar um novo (ex: em outra máquina), rode:
        ```bash
        # 1. Abra para edição (adicione a chave :devise_jwt_secret_key se não existir)
        EDITOR="code --wait" rails credentials:edit
        # 2. Gere um novo segredo em outro terminal
        rails secret
        # 3. Cole o segredo no arquivo aberto e salve/feche.
        ```
    * Verifique o arquivo `config/database.yml`. A configuração padrão deve funcionar se você criou um usuário Postgres com o mesmo nome do seu usuário Linux/WSL. Se não, ajuste o `username` e `password`.

5.  **Criar e Migrar o Banco de Dados:**
    ```bash
    rails db:create
    rails db:migrate
    ```

6.  **Rodar a Aplicação:**
    ```bash
    rails s
    ```
    A API estará disponível em `http://localhost:3000`.

## ▶️ Exemplos de Uso (Endpoints da API)

Todos os endpoints (exceto `/signup` e `/login`) requerem um Token JWT no header `Authorization: Bearer <seu_token>`.

### Autenticação

* **`POST /signup`**: Cadastrar um novo usuário.
    * **Body (JSON):**
        ```json
        {
          "user": {
            "email": "seu_email@example.com",
            "password": "sua_senha",
            "password_confirmation": "sua_senha"
          }
        }
        ```
    * **Resposta (200 OK):** JSON com os dados do usuário criado.

* **`POST /login`**: Autenticar um usuário.
    * **Body (JSON):**
        ```json
        {
          "user": {
            "email": "seu_email@example.com",
            "password": "sua_senha"
          }
        }
        ```
    * **Resposta (200 OK):** JSON com dados do usuário. O **Token JWT** estará no header `Authorization` da resposta. Copie este token!

* **`DELETE /logout`**: Invalidar o Token JWT.
    * **Header:** `Authorization: Bearer <seu_token>`
    * **Resposta (200 OK):** Mensagem de sucesso.

### Autores

* **`POST /api/v1/people`**: Criar um autor do tipo Pessoa.
    * **Header:** `Authorization: Bearer <seu_token>`
    * **Body (JSON):**
        ```json
        {
          "person": {
            "nome": "Nome do Autor",
            "data_nascimento": "YYYY-MM-DD"
          }
        }
        ```
    * **Resposta (201 Created):** JSON com os dados da pessoa criada.

* **`POST /api/v1/institutions`**: Criar um autor do tipo Instituição.
    * **Header:** `Authorization: Bearer <seu_token>`
    * **Body (JSON):**
        ```json
        {
          "institution": {
            "nome": "Nome da Instituição",
            "cidade": "Cidade da Instituição"
          }
        }
        ```
    * **Resposta (201 Created):** JSON com os dados da instituição criada.

### Materiais

* **`POST /api/v1/materials`**: Criar um material (Livro, Artigo ou Vídeo).
    * **Header:** `Authorization: Bearer <seu_token>`
    * **Body (JSON - Exemplo Livro):**
        ```json
        {
          "material": {
            "type": "Book",
            "title": "Título do Livro (Opcional se ISBN fornecido)",
            "description": "Descrição opcional...",
            "status": "rascunho",
            "author_id": 1,
            "author_type": "Person",
            "isbn": "978XXXXXXXXXX (Obrigatório para Livro)",
            "numero_de_paginas": 150
          }
        }
        ```
    * **Body (JSON - Exemplo Artigo):**
        ```json
        {
          "material": {
            "type": "Article",
            "title": "Título do Artigo",
            "status": "publicado",
            "author_id": 2,
            "author_type": "Institution",
            "doi": "10.1234/seu-doi-aqui"
          }
        }
        ```
    * **Body (JSON - Exemplo Vídeo):**
        ```json
        {
          "material": {
            "type": "Video",
            "title": "Título do Vídeo",
            "status": "rascunho",
            "author_id": 1,
            "author_type": "Person",
            "duracao_minutos": 15
          }
        }
        ```
    * **Resposta (201 Created):** JSON com os dados do material criado (com `title` e `numero_de_paginas` preenchidos via API externa, se aplicável para Livro).

* **`GET /api/v1/materials`**: Listar materiais (com busca e paginação).
    * **Header:** `Authorization: Bearer <seu_token>`
    * **Query Params (Opcionais):**
        * `q=termo_busca`: Busca por título, descrição ou nome do autor.
        * `page=2`: Número da página desejada.
        * `per_page=10`: Quantidade de itens por página (padrão 25).
    * **Exemplo:** `GET /api/v1/materials?q=Rails&page=1`
    * **Resposta (200 OK):** JSON contendo `{ "materials": [...], "meta": { ... } }`.

* **`PATCH /api/v1/materials/:id`**: Atualizar um material.
    * **Header:** `Authorization: Bearer <seu_token>` (Deve ser o token do **criador** do material).
    * **Body (JSON):** Apenas os campos a serem atualizados.
        ```json
        {
          "material": {
            "title": "Novo Título",
            "status": "publicado"
          }
        }
        ```
    * **Resposta (200 OK):** JSON com os dados atualizados. (Retorna 403 Forbidden se não for o criador).

* **`DELETE /api/v1/materials/:id`**: Deletar um material.
    * **Header:** `Authorization: Bearer <seu_token>` (Deve ser o token do **criador** do material).
    * **Resposta (204 No Content):** Sucesso, sem corpo na resposta. (Retorna 403 Forbidden se não for o criador).

## 📜 Regras de Negócio Implementadas

* **Autenticação Obrigatória:** Quase todos endpoints requerem um token JWT válido.
* **Propriedade de Material:** Apenas o usuário que criou um material pode alterá-lo ou deletá-lo.
* **Validações:** Todos os campos obrigatórios e formatos (ISBN, DOI, data, etc.) são validados conforme especificado.
* **Unicidade:** ISBN e DOI devem ser únicos.
* **Integridade Referencial:** Não é possível associar um material a um autor inexistente. Um autor não pode ser deletado se tiver materiais associados.
* **STI:** O tipo de material (`Book`, `Article`, `Video`) é validado na criação e campos específicos de outros tipos não são permitidos.
* **API Externa:** Busca automática de dados na OpenLibrary para livros sem título/páginas, se ISBN for fornecido.

## 🧪 Testes

Os testes automatizados cobrem as validações dos modelos e as ações dos controllers (incluindo autenticação, permissões, busca e paginação).

Para rodar todos os testes:
```bash
rails test
````

Para rodar testes de um arquivo específico:

```bash
rails test test/models/nome_do_modelo_test.rb
rails test test/controllers/api/v1/nome_do_controller_test.rb
```


## 🚀 Deploy

A API está disponível online através do Render:
[https://sistema-de-biblioteca-digital.onrender.com/](https://sistema-de-biblioteca-digital.onrender.com/) 

Lembre-se que endpoints como `/api/v1/materials` requerem um token JWT obtido via `POST /login`.