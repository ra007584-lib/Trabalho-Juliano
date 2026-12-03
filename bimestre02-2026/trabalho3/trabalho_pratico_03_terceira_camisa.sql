-- =====================================================================
-- TRABALHO PRÁTICO 03 - GESTÃO DE BANCO DE DADOS (PostgreSQL)
-- Projeto: Terceira Camisa - loja de camisas esportivas importadas
-- Aluno: (preencher)          RA: (preencher)
--
-- Parte 3 - Consultas utilizando operadores e funções SQL
-- Execute este arquivo depois do Trabalho Prático 01.
-- =====================================================================


-- QUESTÃO 1: Consultar pedidos entregues ou aguardando pagamento
-- realizados a partir de 20/10/2026.
-- Os parênteses garantem que o filtro de data seja aplicado aos dois status.

SELECT
    id_pedido,
    data_pedido,
    status
FROM pedidos
WHERE (status = 'entregue'
       OR status = 'aguardando_pagamento')
  AND data_pedido >= DATE '2026-10-20';


-- QUESTÃO 2: Consultar pedidos que não foram cancelados e que possuem
-- previsão de entrega informada.
-- O NOT exclui os pedidos cancelados e o IS NOT NULL verifica a previsão.

SELECT
    id_pedido,
    status,
    previsao_entrega
FROM pedidos
WHERE NOT (status = 'cancelado')
  AND previsao_entrega IS NOT NULL;


-- QUESTÃO 3: Consultar produtos com preço de venda entre R$ 300 e R$ 500
-- que pertencem a determinados fornecedores.
-- O BETWEEN define o intervalo de preço e o IN seleciona os fornecedores.

SELECT
    id_produto,
    clube_selecao,
    preco_venda,
    id_fornecedor
FROM produtos
WHERE preco_venda BETWEEN 300 AND 500
  AND id_fornecedor IN (1, 2, 3);


-- QUESTÃO 4
-- A: Buscar produtos cujo nome do clube ou seleção possui a palavra
-- "city" no nome.
-- O ILIKE permite procurar sem diferenciar letras maiúsculas e minúsculas.

SELECT
    id_produto,
    clube_selecao,
    temporada
FROM produtos
WHERE clube_selecao ILIKE '%city%';


-- QUESTÃO 4
-- B: Consultar clientes cujo CPF começa com 111 e possui 11 caracteres.
-- O underline (_) representa exatamente um caractere no LIKE.

SELECT
    id_cliente,
    nome,
    cpf
FROM clientes
WHERE cpf LIKE '111________';


-- QUESTÃO 5: Simular um aumento de 10% no preço de venda das camisas.
-- O ROUND arredonda o resultado para duas casas decimais.
-- O TRUNC corta as casas decimais sem arredondar.

SELECT
    clube_selecao,
    preco_venda AS preco_atual,
    ROUND(preco_venda * 1.10, 2) AS preco_arredondado,
    TRUNC(preco_venda * 1.10, 2) AS preco_sem_arredondamento
FROM produtos;


-- QUESTÃO 6
-- A: Separar os produtos de acordo com o número do seu ID.
-- O MOD verifica o resto da divisão por 2 para identificar pares e ímpares.

SELECT
    id_produto,
    clube_selecao,
    CASE
        WHEN MOD(id_produto, 2) = 0 THEN 'PAR'
        ELSE 'ÍMPAR'
    END AS classificacao
FROM produtos;


-- QUESTÃO 6
-- B: Selecionar aleatoriamente um cliente cadastrado.
-- O RANDOM() escolhe um registro de forma aleatória e o LIMIT retorna
-- apenas um cliente.

SELECT
    id_cliente,
    nome
FROM clientes
ORDER BY RANDOM()
LIMIT 1;


-- QUESTÃO 7: Exibir uma descrição dos produtos, o nome do clube em
-- maiúsculo e o início da temporada.
-- O CONCAT junta os textos, o UPPER transforma o nome em maiúsculo
-- e o LEFT retorna os quatro primeiros caracteres da temporada.

SELECT
    CONCAT(clube_selecao, ' - Temporada: ', temporada) AS descricao_produto,
    UPPER(clube_selecao) AS clube_maiusculo,
    LEFT(temporada, 4) AS inicio_temporada
FROM produtos;


-- QUESTÃO 8: Consultar os pedidos realizados nos últimos 60 dias.
-- O EXTRACT permite identificar o ano da data do pedido.
-- O INTERVAL define o período utilizado no filtro.

SELECT
    id_pedido,
    data_pedido,
    EXTRACT(YEAR FROM data_pedido) AS ano_pedido
FROM pedidos
WHERE data_pedido >= CURRENT_DATE - INTERVAL '60 days';


-- QUESTÃO 9: Consultar há quanto tempo os pedidos foram realizados
-- e estimar uma data 14 dias após o pedido.
-- O AGE calcula o tempo entre a data atual e a data do pedido.
-- O INTERVAL permite projetar a data futura.

SELECT
    id_pedido,
    data_pedido,
    AGE(CURRENT_DATE, data_pedido) AS tempo_desde_pedido,
    data_pedido + INTERVAL '14 days' AS data_estimada
FROM pedidos;


-- QUESTÃO 10: Gerar um relatório dos pedidos com os dados dos clientes.
-- O INNER JOIN relaciona os pedidos aos clientes.
-- O TO_CHAR formata a data e o LPAD completa o código com zeros.

SELECT
    LPAD(p.id_pedido::TEXT, 4, '0') AS codigo_pedido,
    c.nome AS cliente,
    TO_CHAR(p.data_pedido, 'DD/MM/YYYY') AS data_pedido,
    p.status,
    TO_CHAR(
        COALESCE((
            SELECT SUM(i.quantidade * i.preco_unitario)
            FROM itens_pedido i
            WHERE i.id_pedido = p.id_pedido
        ), 0),
        'FM999990.00'
    ) AS valor_total
FROM pedidos p
INNER JOIN clientes c
    ON c.id_cliente = p.id_cliente;


-- =====================================================================
-- FIM DO TRABALHO PRÁTICO 03
-- =====================================================================
