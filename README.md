# 🚀 Projeto de Modelagem e Implementação de Banco de Dados
## Sistema de Controle de Eventos e Inscrições

Este repositório contém os scripts SQL (DDL e DML) para a criação e manipulação do banco de dados relacional (Modelo Lógico) do minimundo "Sistema de Controle de Eventos e Inscrições", desenvolvido como parte da disciplina de Modelagem de Banco de Dados.

### 📌 Sobre o Projeto

O sistema gerencia o ciclo de vida completo de eventos (acadêmicos, corporativos ou culturais), desde a criação, definição de atividades, gestão de lotes de ingressos, controle de inscrições e registro de presença.

**Modelo Lógico:** O modelo foi validado e está totalmente normalizado (até a 3ª Forma Normal - 3FN), resolvendo relacionamentos Muitos para Muitos (N:N) através de tabelas associativas como `MINISTRA` e `REGISTRO_PRESENÇA`.

---

### ⚙️ Instruções de Execução

O banco de dados foi desenvolvido utilizando a sintaxe **MySQL**.

**Pré-requisitos:**
* Servidor MySQL instalado (ou ambiente Docker com MySQL).
* Um cliente SQL (como **MySQL Workbench** ou DBeaver) para execução.

### Passos para Configuração:

1.  **Clone o Repositório:**
    ```bash
    git clone https://github.com/DanielaBarbosadosSantos/Sistema-de-Controle-de-Eventos.git
    ```
2.  **Execute o Script:**
    * Abra seu cliente SQL e conecte-se ao seu servidor MySQL.
    * Abra o arquivo `eventos_schema_dml.sql`.
    * **Execute o script na íntegra.**
        * Ele irá automaticamente:
            * Criar o schema `eventos_db`.
            * Criar as 8 tabelas com Chaves Primárias (`PK`), Chaves Estrangeiras (`FK`) e regras de integridade (`ON DELETE CASCADE`).
            * Inserir dados de teste (DDL: `INSERT`s).
            * Executar consultas e comandos de manipulação (DML: `SELECT`s, `UPDATE`s, `DELETE`s).

---

### 🔍 Destaques do Script SQL (`eventos_schema_dml.sql`)

| Categoria | Exemplo de Comando Implementado | Objetivo |
| :--- | :--- | :--- |
| **DDL** | `CREATE TABLE LOTE_INGRESSO` | Estrutura a tabela para controle financeiro e estoque de ingressos. |
| **DML Insert** | `INSERT INTO INSCRICAO` | Povoa o banco com dados de teste. |
| **DML Select** | `SELECT ... JOIN EVENTO ... WHERE` | Demonstra a busca por atividades de um evento específico. |
| **DML Select (Avançado)** | `SELECT SUM() ... GROUP BY` | Calcula a arrecadação total confirmada para o evento (extrai **Informação** de **Dados** brutos). |
| **DML Update** | `UPDATE INSCRICAO SET Status_Pagamento = 'Confirmado'` | Simula a atualização do status de pagamento. |
| **DML Delete** | `DELETE FROM PALESTRANTE` | Testa a integridade referencial, removendo o palestrante e seus registros na tabela associativa `MINISTRA` (devido ao CASCADE). |
