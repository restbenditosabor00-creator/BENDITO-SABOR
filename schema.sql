-- ============================================================
-- SCHEMA DO SISTEMA BENDITO SABOR
-- Rode este arquivo no SQL Editor do Supabase
-- Seguro para rodar mesmo se voce ja criou as tabelas antes
-- ============================================================

-- 1. Configuracoes gerais (saldo inicial da conta)
CREATE TABLE IF NOT EXISTS configuracoes (
  chave TEXT PRIMARY KEY,
  valor TEXT NOT NULL
);

INSERT INTO configuracoes (chave, valor)
VALUES ('saldo_inicial', '0')
ON CONFLICT (chave) DO NOTHING;

-- 2. Mesas (apenas desativadas, nunca apagadas)
CREATE TABLE IF NOT EXISTS mesas (
  id SERIAL PRIMARY KEY,
  nome TEXT NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT true,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Categorias de Contas / Despesas (apenas desativadas, nunca apagadas)
CREATE TABLE IF NOT EXISTS categorias_despesa (
  id SERIAL PRIMARY KEY,
  nome TEXT NOT NULL UNIQUE,
  ativo BOOLEAN NOT NULL DEFAULT true,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO categorias_despesa (nome) VALUES
  ('Insumos'),
  ('Bebidas'),
  ('Aluguel e Contas'),
  ('Pessoal'),
  ('Manutencao'),
  ('Embalagens'),
  ('Outros')
ON CONFLICT (nome) DO NOTHING;

-- 4. Cardapio com unidade (apenas desativado, nunca apagado)
CREATE TABLE IF NOT EXISTS cardapio (
  id SERIAL PRIMARY KEY,
  nome TEXT NOT NULL,
  categoria TEXT NOT NULL DEFAULT 'Geral',
  unidade TEXT NOT NULL DEFAULT 'Unid',
  preco NUMERIC(10, 2) NOT NULL DEFAULT 0,
  ativo BOOLEAN NOT NULL DEFAULT true,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE cardapio ADD COLUMN IF NOT EXISTS unidade TEXT NOT NULL DEFAULT 'Unid';

-- 5. Comandas (status: 'aberta', 'fechada', 'paga')
-- aberta = cliente consumindo no atendimento
-- fechada = pedido fechado no atendimento, aguardando pagamento no Caixa da Gestao
-- paga = pago no Caixa da Gestao, mesa liberada e zerada no atendimento
CREATE TABLE IF NOT EXISTS comandas (
  id SERIAL PRIMARY KEY,
  mesa_id INTEGER REFERENCES mesas(id),
  tipo TEXT NOT NULL DEFAULT 'mesa',
  identificacao TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'aberta',
  aberta_em TIMESTAMPTZ NOT NULL DEFAULT now(),
  fechada_em TIMESTAMPTZ
);

-- 6. Itens lancados em cada comanda
CREATE TABLE IF NOT EXISTS comanda_itens (
  id SERIAL PRIMARY KEY,
  comanda_id INTEGER NOT NULL REFERENCES comandas(id) ON DELETE CASCADE,
  cardapio_id INTEGER REFERENCES cardapio(id),
  nome_item TEXT NOT NULL,
  unidade TEXT NOT NULL DEFAULT 'Unid',
  preco_unitario NUMERIC(10, 2) NOT NULL,
  quantidade INTEGER NOT NULL DEFAULT 1,
  observacao TEXT DEFAULT '',
  enviar_cozinha BOOLEAN NOT NULL DEFAULT true,
  status_cozinha TEXT NOT NULL DEFAULT 'pendente',
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE comanda_itens ADD COLUMN IF NOT EXISTS unidade TEXT NOT NULL DEFAULT 'Unid';

-- 7. Pagamentos (realizados na aba Caixa do app Gestao)
CREATE TABLE IF NOT EXISTS pagamentos (
  id SERIAL PRIMARY KEY,
  comanda_id INTEGER NOT NULL REFERENCES comandas(id) ON DELETE CASCADE,
  forma_pagamento TEXT NOT NULL,
  valor_aplicado NUMERIC(10, 2) NOT NULL,
  valor_recebido NUMERIC(10, 2) NOT NULL,
  troco NUMERIC(10, 2) NOT NULL DEFAULT 0,
  pago_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 8. Despesas da gestao financeira
CREATE TABLE IF NOT EXISTS despesas (
  id SERIAL PRIMARY KEY,
  data DATE NOT NULL DEFAULT CURRENT_DATE,
  descricao TEXT NOT NULL,
  categoria TEXT NOT NULL,
  valor NUMERIC(10, 2) NOT NULL,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Desativa RLS para funcionamento direto com a chave anon public
ALTER TABLE configuracoes DISABLE ROW LEVEL SECURITY;
ALTER TABLE mesas DISABLE ROW LEVEL SECURITY;
ALTER TABLE categorias_despesa DISABLE ROW LEVEL SECURITY;
ALTER TABLE cardapio DISABLE ROW LEVEL SECURITY;
ALTER TABLE comandas DISABLE ROW LEVEL SECURITY;
ALTER TABLE comanda_itens DISABLE ROW LEVEL SECURITY;
ALTER TABLE pagamentos DISABLE ROW LEVEL SECURITY;
ALTER TABLE despesas DISABLE ROW LEVEL SECURITY;

-- Dados iniciais de exemplo (so insere se as tabelas estiverem vazias)
INSERT INTO mesas (nome)
SELECT v.nome FROM (VALUES ('Mesa 01'), ('Mesa 02'), ('Mesa 03'), ('Mesa 04')) AS v(nome)
WHERE NOT EXISTS (SELECT 1 FROM mesas LIMIT 1);

INSERT INTO cardapio (nome, categoria, unidade, preco)
SELECT v.nome, v.categoria, v.unidade, v.preco FROM (VALUES
  ('Refrigerante Lata', 'Bebidas', 'Lata', 6.00),
  ('Agua Mineral', 'Bebidas', 'Unid', 4.00),
  ('Prato Feito Tradicional', 'Refeicoes', 'Prato', 22.00),
  ('Porcao de Batata Frita', 'Porcoes', 'Porcao', 20.00),
  ('Fatia de Bolo Caseiro', 'Sobremesas', 'Fatia', 8.00)
) AS v(nome, categoria, unidade, preco)
WHERE NOT EXISTS (SELECT 1 FROM cardapio LIMIT 1);
