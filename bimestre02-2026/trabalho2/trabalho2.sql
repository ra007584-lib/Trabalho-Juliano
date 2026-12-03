-- =====================================================================
-- TRABALHO PRÁTICO 02 - GESTÃO DE BANCO DE DADOS (PostgreSQL)
-- Projeto: Terceira Camisa - loja de camisas esportivas importadas
-- Parte 2: Criação de funções utilizando PL/pgSQL
--
-- IMPORTANTE:
-- Execute este script depois do Trabalho Prático 01, pois as funções
-- utilizam as tabelas clientes, pedidos e itens_pedido já existentes.
-- =====================================================================


-- ---------------------------------------------------------------------
-- FUNÇÃO 1 - Consultar cliente
-- Recebe o ID de um cliente e retorna seus principais dados.
-- Se o ID não existir, informa que o cliente não foi encontrado.
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_consultar_cliente(p_id_cliente INT)
RETURNS TEXT AS $$
DECLARE
    v_nome VARCHAR(100);
    v_email VARCHAR(120);
BEGIN
    SELECT nome, email
    INTO v_nome, v_email
    FROM clientes
    WHERE id_cliente = p_id_cliente;

    IF NOT FOUND THEN
        RETURN 'Cliente não encontrado!';
    END IF;

    RETURN 'Cliente: ' || v_nome || ' - E-mail: ' || v_email;
END;
$$ LANGUAGE plpgsql;


-- Testes da função 1
SELECT fn_consultar_cliente(1);
SELECT fn_consultar_cliente(99);


-- ---------------------------------------------------------------------
-- FUNÇÃO 2 - Total de camisas de um pedido
-- Recebe o ID de um pedido e soma as quantidades de todos os seus itens.
-- COALESCE retorna zero caso o pedido não tenha itens cadastrados.
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_total_camisas_pedido(p_id_pedido INT)
RETURNS INT AS $$
DECLARE
    v_total INT;
BEGIN
    SELECT COALESCE(SUM(quantidade), 0)
    INTO v_total
    FROM itens_pedido
    WHERE id_pedido = p_id_pedido;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;


-- Testes da função 2
SELECT fn_total_camisas_pedido(1);
SELECT fn_total_camisas_pedido(99);


-- ---------------------------------------------------------------------
-- FUNÇÃO 3 - Listar pedidos de um cliente
-- Recebe o ID de um cliente e retorna seus pedidos, com data, status,
-- previsão de entrega e valor total calculado a partir dos itens.
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_listar_pedidos_cliente(p_id_cliente INT)
RETURNS TABLE (
    pedido_id INT,
    data_pedido DATE,
    status_pedido VARCHAR(25),
    previsao_entrega DATE,
    valor_total NUMERIC(10,2)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        p.id_pedido,
        p.data_pedido,
        p.status,
        p.previsao_entrega,
        COALESCE(SUM(i.quantidade * i.preco_unitario), 0)::NUMERIC(10,2)
    FROM pedidos p
    LEFT JOIN itens_pedido i ON i.id_pedido = p.id_pedido
    WHERE p.id_cliente = p_id_cliente
    GROUP BY
        p.id_pedido,
        p.data_pedido,
        p.status,
        p.previsao_entrega
    ORDER BY p.data_pedido;
END;
$$ LANGUAGE plpgsql;


-- Testes da função 3
SELECT * FROM fn_listar_pedidos_cliente(1);
SELECT * FROM fn_listar_pedidos_cliente(99);


-- =====================================================================
-- FIM DO TRABALHO PRÁTICO 02
-- =====================================================================
