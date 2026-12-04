-- =====================================================================
-- TRIGGER - LOG DE ALTERACOES DOS PEDIDOS
-- Projeto: Terceira Camisa
-- Banco de dados: PostgreSQL
--
-- Registra automaticamente INSERT, UPDATE e DELETE na tabela pedidos.
-- Execute depois do Trabalho Pratico 01.
-- =====================================================================


-- Tabela que armazena o historico das operacoes realizadas em pedidos.
-- Nao possui chave estrangeira para pedidos, para manter o historico
-- mesmo quando um pedido for excluido.

CREATE TABLE IF NOT EXISTS log_pedidos (
    id_log SERIAL PRIMARY KEY,
    id_pedido INTEGER,
    operacao VARCHAR(10) NOT NULL,
    dados_antigos JSONB,
    dados_novos JSONB,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_banco VARCHAR(100) NOT NULL DEFAULT CURRENT_USER
);


-- Funcao executada automaticamente pela trigger.

CREATE OR REPLACE FUNCTION fn_log_pedidos()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN

        INSERT INTO log_pedidos (
            id_pedido, operacao, dados_antigos, dados_novos,
            data_hora, usuario_banco
        ) VALUES (
            NEW.id_pedido, 'INSERT', NULL, TO_JSONB(NEW),
            CURRENT_TIMESTAMP, CURRENT_USER
        );

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN

        INSERT INTO log_pedidos (
            id_pedido, operacao, dados_antigos, dados_novos,
            data_hora, usuario_banco
        ) VALUES (
            NEW.id_pedido, 'UPDATE', TO_JSONB(OLD), TO_JSONB(NEW),
            CURRENT_TIMESTAMP, CURRENT_USER
        );

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        INSERT INTO log_pedidos (
            id_pedido, operacao, dados_antigos, dados_novos,
            data_hora, usuario_banco
        ) VALUES (
            OLD.id_pedido, 'DELETE', TO_JSONB(OLD), NULL,
            CURRENT_TIMESTAMP, CURRENT_USER
        );

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


-- Trigger na tabela principal pedidos.

DROP TRIGGER IF EXISTS trg_log_pedidos ON pedidos;

CREATE TRIGGER trg_log_pedidos
AFTER INSERT OR UPDATE OR DELETE
ON pedidos
FOR EACH ROW
EXECUTE FUNCTION fn_log_pedidos();


-- =====================================================================
-- TESTE DA TRIGGER
-- O bloco cria um pedido temporario, altera e depois exclui o mesmo
-- registro. Assim, as tres operacoes ficam registradas no log.
-- O cliente de ID 1 deve existir, conforme os dados do Trabalho 1.
-- =====================================================================

DO $$
DECLARE
    v_id_pedido INTEGER;
BEGIN
    INSERT INTO pedidos (id_cliente, data_pedido, status, previsao_entrega)
    VALUES (1, CURRENT_DATE, 'aguardando_pagamento', CURRENT_DATE + 30)
    RETURNING id_pedido INTO v_id_pedido;

    UPDATE pedidos
    SET status = 'encomendado'
    WHERE id_pedido = v_id_pedido;

    DELETE FROM pedidos
    WHERE id_pedido = v_id_pedido;
END;
$$;


-- Consulta o historico gerado pelos testes.

SELECT
    id_log,
    id_pedido,
    operacao,
    dados_antigos,
    dados_novos,
    data_hora,
    usuario_banco
FROM log_pedidos
ORDER BY id_log;


-- =====================================================================
-- FIM DO SCRIPT
-- =====================================================================
