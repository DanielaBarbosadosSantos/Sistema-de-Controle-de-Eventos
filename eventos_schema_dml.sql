-- ####################################################################
-- # SISTEMA DE CONTROLE DE EVENTOS E INSCRIÇÕES
-- # MODELO LÓGICO IMPLEMENTADO COM SQL (DDL + DML)
-- # Descrição: Implementação do modelo relacional para gestão de eventos,
-- #            inscrições, e controle de presença.
-- ####################################################################


-- ====================================================================
-- 1. DATA DEFINITION LANGUAGE (DDL)
-- Criação do Schema e Tabelas, definindo Chaves Primárias (PK) e
-- Chaves Estrangeiras (FK) com integridade referencial (ON DELETE CASCADE).
-- ====================================================================

-- Configurações iniciais de segurança e ambiente
SET GLOBAL sql_mode=(SELECT REPLACE(@@sql_mode,'ONLY_FULL_GROUP_BY',''));
SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS eventos_db;
CREATE DATABASE eventos_db;
USE eventos_db;
SET FOREIGN_KEY_CHECKS = 1;


-- 1.1 Tabela EVENTO
-- Entidade Principal: Gerencia informações básicas do evento.
CREATE TABLE EVENTO (
    ID_Evento INT PRIMARY KEY AUTO_INCREMENT,
    Título VARCHAR(255) NOT NULL COMMENT 'Nome completo do evento.',
    Data DATE NOT NULL COMMENT 'Data de realização do evento.',
    Local VARCHAR(255) COMMENT 'Local onde o evento será realizado.'
);

-- 1.2 Tabela PALESTRANTE
-- Entidade Principal: Gerencia os dados dos palestrantes.
CREATE TABLE PALESTRANTE (
    ID_Palestrante INT PRIMARY KEY AUTO_INCREMENT,
    Nome VARCHAR(255) NOT NULL,
    Bio TEXT COMMENT 'Breve biografia ou currículo.',
    Email VARCHAR(150) UNIQUE NOT NULL
);

-- 1.3 Tabela PARTICIPANTE
-- Entidade Principal: Gerencia os dados pessoais dos participantes.
CREATE TABLE PARTICIPANTE (
    CPF CHAR(11) PRIMARY KEY COMMENT 'Chave Primária e identificador único.',
    Nome_Completo VARCHAR(255) NOT NULL,
    E_mail VARCHAR(150) UNIQUE NOT NULL,
    Telefone VARCHAR(20)
);

-- 1.4 Tabela ATIVIDADES
-- Depende de EVENTO (1:N).
CREATE TABLE ATIVIDADES (
    ID_Atividade INT PRIMARY KEY AUTO_INCREMENT,
    ID_Evento INT NOT NULL COMMENT 'FK: Referencia o Evento.',
    Título_Palestra VARCHAR(255) NOT NULL,
    Hora_Inicio TIME,
    Duração_Minutos INT,
    FOREIGN KEY (ID_Evento) REFERENCES EVENTO(ID_Evento) ON DELETE CASCADE
);

-- 1.5 Tabela LOTE_INGRESSO
-- Depende de EVENTO (1:N). Gerencia o controle financeiro por lote.
CREATE TABLE LOTE_INGRESSO (
    ID_Lote INT PRIMARY KEY AUTO_INCREMENT,
    ID_Evento INT NOT NULL COMMENT 'FK: Referencia o Evento.',
    Nome_Lote VARCHAR(100) NOT NULL,
    Preço DECIMAL(10, 2) NOT NULL,
    Periodo_Venda VARCHAR(50) COMMENT 'Período de disponibilidade do lote.',
    Quantidade INT COMMENT 'Controle de vagas e estoque.',
    FOREIGN KEY (ID_Evento) REFERENCES EVENTO(ID_Evento) ON DELETE CASCADE
);

-- 1.6 Tabela INSCRICAO
-- Depende de PARTICIPANTE e LOTE_INGRESSO. Registro da compra.
CREATE TABLE INSCRICAO (
    ID_Inscricao INT PRIMARY KEY AUTO_INCREMENT,
    CPF_Participante CHAR(11) NOT NULL COMMENT 'FK: Participante que realizou a inscrição.',
    ID_Lote INT NOT NULL COMMENT 'FK: Lote de ingresso comprado.',
    Data_Inscricao DATE NOT NULL,
    Valor_Pago DECIMAL(10, 2),
    Status_Pagamento VARCHAR(50) NOT NULL,
    FOREIGN KEY (CPF_Participante) REFERENCES PARTICIPANTE(CPF) ON DELETE CASCADE,
    FOREIGN KEY (ID_Lote) REFERENCES LOTE_INGRESSO(ID_Lote) ON DELETE CASCADE
);

-- 1.7 Tabela Associativa MINISTRA
-- Resolve relacionamento N:N entre PALESTRANTE e ATIVIDADES.
CREATE TABLE MINISTRA (
    ID_Atividade INT NOT NULL,
    ID_Palestrante INT NOT NULL,
    PRIMARY KEY (ID_Atividade, ID_Palestrante),
    FOREIGN KEY (ID_Atividade) REFERENCES ATIVIDADES(ID_Atividade) ON DELETE CASCADE,
    FOREIGN KEY (ID_Palestrante) REFERENCES PALESTRANTE(ID_Palestrante) ON DELETE CASCADE
);

-- 1.8 Tabela Associativa REGISTRO_PRESENÇA
-- Resolve relacionamento N:N entre INSCRICAO e ATIVIDADES para controle pós-evento.
CREATE TABLE REGISTRO_PRESENÇA (
    ID_Inscricao INT NOT NULL,
    ID_Atividade INT NOT NULL,
    Data_Hora_Registro DATETIME,
    PRIMARY KEY (ID_Inscricao, ID_Atividade),
    FOREIGN KEY (ID_Inscricao) REFERENCES INSCRICAO(ID_Inscricao) ON DELETE CASCADE,
    FOREIGN KEY (ID_Atividade) REFERENCES ATIVIDADES(ID_Atividade) ON DELETE CASCADE
);


-- ====================================================================
-- 2. DATA MANIPULATION LANGUAGE (DML) - POVOAMENTO
-- Comandos INSERT para popular as tabelas, seguindo a ordem de dependência.
-- ====================================================================

-- EVENTOS
INSERT INTO EVENTO (ID_Evento, Título, Data, Local) VALUES
(1, 'Congresso Anual de Big Data', '2025-10-20', 'Auditório Principal'),
(2, 'Workshop de Segurança da Informação', '2025-11-05', 'Sala 201');

-- PALESTRANTES
INSERT INTO PALESTRANTE (ID_Palestrante, Nome, Bio, Email) VALUES
(101, 'Dr. Alicia Santos', 'Doutora em Machine Learning.', 'alicia.santos@exemplo.com'),
(102, 'Eng. Bruno Costa', 'Especialista em Cibersegurança.', 'bruno.costa@exemplo.com'),
(103, 'Ms. Clara Lopes', 'Desenvolvedora Full Stack.', 'clara.lopes@exemplo.com');

-- PARTICIPANTES
INSERT INTO PARTICIPANTE (CPF, Nome_Completo, E_mail, Telefone) VALUES
('11122233344', 'Daniela Pereira', 'daniela@email.com', '11987654321'),
('55566677788', 'Eduardo Ferreira', 'eduardo@email.com', '21998765432'),
('99900011122', 'Fernanda Oliveira', 'fernanda@email.com', '31987651234');

-- ATIVIDADES
INSERT INTO ATIVIDADES (ID_Atividade, ID_Evento, Título_Palestra, Hora_Inicio, Duração_Minutos) VALUES
(201, 1, 'Tendências em Data Lakes', '09:00:00', 60),
(202, 1, 'Ética e IA', '11:00:00', 45),
(203, 2, 'Criptografia Pós-Quântica', '14:00:00', 90);

-- MINISTRA
INSERT INTO MINISTRA (ID_Atividade, ID_Palestrante) VALUES
(201, 101),
(202, 103),
(203, 102),
(203, 103);

-- LOTES DE INGRESSO
INSERT INTO LOTE_INGRESSO (ID_Lote, ID_Evento, Nome_Lote, Preço, Periodo_Venda, Quantidade) VALUES
(301, 1, 'Lote Promocional', 150.00, '2025-08-01 a 2025-09-01', 100),
(302, 1, 'Lote Final', 250.00, '2025-09-02 a 2025-10-19', 200),
(303, 2, 'Lote Único', 80.00, '2025-09-01 a 2025-11-04', 50);

-- INSCRIÇÕES
INSERT INTO INSCRICAO (ID_Inscricao, CPF_Participante, ID_Lote, Data_Inscricao, Valor_Pago, Status_Pagamento) VALUES
(401, '11122233344', 301, '2025-08-15', 150.00, 'Confirmado'),
(402, '55566677788', 301, '2025-08-16', 150.00, 'Confirmado'),
(403, '99900011122', 303, '2025-09-05', 80.00, 'Pendente'),
(404, '11122233344', 302, '2025-10-01', 250.00, 'Confirmado');

-- REGISTRO DE PRESENÇA
INSERT INTO REGISTRO_PRESENÇA (ID_Inscricao, ID_Atividade, Data_Hora_Registro) VALUES
(401, 201, '2025-10-20 09:10:00'),
(402, 201, '2025-10-20 09:12:00'),
(401, 202, '2025-10-20 11:05:00');


-- ====================================================================
-- 3. DATA MANIPULATION LANGUAGE (DML) - OPERAÇÕES
-- Comandos de SELECT, UPDATE e DELETE para demonstrar a manipulação dos dados.
-- ====================================================================

-- 3.1 COMANDOS SELECT (CONSULTAS)

-- SELECT 1: Listar todas as atividades do 'Congresso Anual de Big Data', ordenadas pelo horário (JOIN, WHERE, ORDER BY).
SELECT
    A.Título_Palestra,
    A.Hora_Inicio
FROM ATIVIDADES A
JOIN EVENTO E ON A.ID_Evento = E.ID_Evento
WHERE E.Título = 'Congresso Anual de Big Data'
ORDER BY A.Hora_Inicio;

-- SELECT 2: Mostrar o nome dos participantes que se inscreveram no Lote Promocional (JOIN, WHERE, LIMIT).
SELECT
    P.Nome_Completo,
    I.Data_Inscricao
FROM PARTICIPANTE P
JOIN INSCRICAO I ON P.CPF = I.CPF_Participante
WHERE I.ID_Lote = 301
ORDER BY I.Data_Inscricao
LIMIT 2;

-- SELECT 3: Listar os palestrantes e as atividades que eles ministram (JOIN em Tabela N:N).
SELECT
    P.Nome AS Nome_Palestrante,
    A.Título_Palestra AS Atividade_Ministrada
FROM PALESTRANTE P
JOIN MINISTRA M ON P.ID_Palestrante = M.ID_Palestrante
JOIN ATIVIDADES A ON M.ID_Atividade = A.ID_Atividade
ORDER BY P.Nome_Palestrante, A.Título_Palestra;

-- SELECT 4: Verificar o status de pagamento de todos os participantes do 'Workshop de Segurança da Informação' (JOIN Múltiplo).
SELECT
    P.Nome_Completo,
    I.Status_Pagamento
FROM PARTICIPANTE P
JOIN INSCRICAO I ON P.CPF = I.CPF_Participante
JOIN LOTE_INGRESSO L ON I.ID_Lote = L.ID_Lote
WHERE L.ID_Evento = 2
ORDER BY P.Nome_Completo;

-- SELECT 5: Calcular a arrecadação total confirmada para o Evento de ID 1 (JOIN, GROUP BY, SUM).
SELECT
    E.Título AS Evento,
    SUM(I.Valor_Pago) AS Arrecadacao_Total_Confirmada
FROM INSCRICAO I
JOIN LOTE_INGRESSO L ON I.ID_Lote = L.ID_Lote
JOIN EVENTO E ON L.ID_Evento = E.ID_Evento
WHERE E.ID_Evento = 1 AND I.Status_Pagamento = 'Confirmado'
GROUP BY E.Título;


-- 3.2 COMANDOS UPDATE

-- UPDATE 1: Atualizar o status de pagamento pendente para confirmado (Inscrição 403)
UPDATE INSCRICAO
SET Status_Pagamento = 'Confirmado', Valor_Pago = 80.00
WHERE ID_Inscricao = 403 AND Status_Pagamento = 'Pendente';

-- UPDATE 2: Aplicar uma correção/aumento de 10% no preço do Lote Final (ID 302)
UPDATE LOTE_INGRESSO
SET Preço = Preço * 1.10
WHERE ID_Lote = 302;

-- UPDATE 3: Atualizar a biografia de um palestrante (ID 102)
UPDATE PALESTRANTE
SET Bio = 'Engenheira de Cibersegurança, especialista em criptografia e Blockchain.'
WHERE ID_Palestrante = 102;


-- 3.3 COMANDOS DELETE

-- DELETE 1: Excluir um registro de presença incorreto (Simulando um erro de registro N:N)
DELETE FROM REGISTRO_PRESENÇA
WHERE ID_Inscricao = 401 AND ID_Atividade = 202;

-- DELETE 2: Excluir a inscrição ID 404 (Simulando um cancelamento).
-- A integridade é mantida pelas FKs.
DELETE FROM INSCRICAO
WHERE ID_Inscricao = 404;

-- DELETE 3: Excluir um palestrante (ID 101). A sua exclusão é propagada automaticamente
-- para a tabela associativa MINISTRA (ON DELETE CASCADE), mantendo a integridade.
DELETE FROM PALESTRANTE
WHERE ID_Palestrante = 101;