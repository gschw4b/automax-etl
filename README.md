# Automax ETL – Fake Store API

Pipeline completo de ETL desenvolvido em **Pentaho Data Integration (PDI)** para extração, transformação e carga dos dados da Fake Store API, com armazenamento em banco relacional e criação de uma **view analítica por usuário**.

---

## 📁 Estrutura do Projeto

```
AUTOMAX-ETL/
├─ config/
│  ├─ dev.properties                 # Configurações de ambiente
│  ├─ ddl_tables.sql                 # Estrutura das tabelas
│  ├─ ddl_indexes.sql                # Índices recomendados
│  └─ view_v_user_cart_analytics.sql # View analítica final
│
├─ etl/
│  ├─ jobs/
│  │  └─ root.kjb                 # Job principal (orquestrador)
│  └─ transformations/
│     ├─ init/init.ktr            # Lê dev.properties e define variáveis
│     ├─ users.ktr                # ETL de usuários
│     ├─ products.ktr             # ETL de produtos
│     ├─ carts.ktr                # ETL de carrinhos
│     └─ cart_items.ktr           # ETL de itens dos carrinhos
│
└─ README.md                      # Este arquivo
```

---

## ⚙️ Configuração do Ambiente

1. **Banco de Dados**  
   Crie a estrutura executando os scripts SQL:
   ```bash
   mysql -u root -p < config/ddl_tables.sql
   mysql -u root -p < config/ddl_indexes.sql
   ```

2. **Configuração do ETL**  
   Edite o arquivo `config/dev.properties` com os parâmetros do seu ambiente:
   ```properties
   ENV=dev

   # API endpoints
   API_USERS_URL=https://fakestoreapi.com/users
   API_PRODUCTS_URL=https://fakestoreapi.com/products
   API_CARTS_URL=https://fakestoreapi.com/carts

   # Banco de dados
   DB_HOST=changeme
   DB_PORT=changeme
   DB_NAME=changeme
   DB_USER=changeme
   DB_PASS=changeme
   DB_SCHEMA=changeme
   ```

3. **Configuração das variáveis no PDI**  
   - O `init.ktr` lê o arquivo `config/dev.properties`.
   - Em seguida, o step **Set Variables** define todas as chaves do arquivo como variáveis globais (`Scope: Valid in the root job`).  
   - Todos os outros `.ktr` consomem essas variáveis com `${NOME_DA_VARIAVEL}`.

---

## ▶️ Execução

1. **Abra o Pentaho Data Integration (Spoon)**.  
2. Carregue o job principal em `etl/jobs/root.kjb`.  
3. Execute o job — ele fará automaticamente:
   - Leitura de `dev.properties` (init.ktr)
   - Extração de `users`, `products`, `carts` e `cart_items`
   - Inserção/atualização (`Insert/Update`) no banco de dados
4. Após a execução, crie a view analítica executando:
   ```bash
   mysql -u root -p < config/view_v_user_cart_analytics.sql
   ```

---

## 📊 Estrutura de Dados

**Tabelas Principais**
- `users` – informações de usuários  
- `products` – catálogo de produtos  
- `carts` – carrinhos de compra (por usuário)  
- `cart_items` – produtos vinculados aos carrinhos  

**View Analítica: `v_user_cart_analytics`**
| Campo | Descrição |
|-------|------------|
| `user_id` | ID do usuário |
| `total_carts` | Número total de carrinhos |
| `total_products` | Número de produtos distintos em todos os carrinhos |
| `avg_products_per_cart` | Média de produtos por carrinho |
| `distinct_categories` | Número de categorias distintas |
| `most_expensive_product` | Preço do produto mais caro do usuário |
| `total_value` | Soma dos preços dos produtos (1 unidade cada) |

---

## 🧩 Decisões Técnicas

- **Orquestração por Job (`root.kjb`)**  
  Garante execução ordenada e controle de falhas. Se qualquer transformação falhar, o job é abortado.

- **Transformação `init.ktr`**  
  Centraliza configuração e leitura do arquivo `dev.properties`, evitando dependência de `kettle.properties`.

- **ETL Idempotente**  
  Todas as transformações utilizam o step **Insert/Update**, garantindo que o processo possa ser reexecutado sem duplicar dados.

- **Carimbos de Carga**  
  As tabelas contém `ingestion_ts` e `update_ts` para auditoria e versionamento de cargas.

- **Validação e Logs**  
  Passos de validação (como `Status=200?`, `User/Product not found`) registram logs e evitam inconsistências.

---

## 💡 Execução via Linha de Comando (opcional)

Para rodar sem abrir o Spoon:

```bash
/opt/pentaho/data-integration/kitchen.sh   -file=etl/jobs/root.kjb   -level=Basic
```

O job `init.ktr` cuidará de carregar as configurações automaticamente.

---

## 📦 Entregáveis

- Código-fonte (todas as `.ktr` e `.kjb`)
- Scripts SQL (`config/`)
- Arquivo `dev.properties` (parametrização de ambiente)
- View analítica pronta (`view_v_user_cart_analytics.sql`)
- Vídeo demonstrativo do pipeline em execução

---

## 🧠 Autor

**Automax – Desafio Técnico Engenheiro de Dados**  
Desenvolvido por: *Gabriel Schwab*  
Ferramenta: Pentaho Data Integration 9.4  
Banco: MySQL 8+