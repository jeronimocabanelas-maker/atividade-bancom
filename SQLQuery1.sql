-- ============================================================
-- SISTEMA DE CONTROLE DE ESTOQUE
-- SQL SERVER (T-SQL)
-- ============================================================

-- ============================================================
-- APAGAR TABELAS EXISTENTES
-- ============================================================

IF OBJECT_ID('dbo.ItensPedido', 'U') IS NOT NULL DROP TABLE dbo.ItensPedido;
IF OBJECT_ID('dbo.PedidosCompra', 'U') IS NOT NULL DROP TABLE dbo.PedidosCompra;
IF OBJECT_ID('dbo.Movimentacoes', 'U') IS NOT NULL DROP TABLE dbo.Movimentacoes;
IF OBJECT_ID('dbo.Produtos', 'U') IS NOT NULL DROP TABLE dbo.Produtos;
IF OBJECT_ID('dbo.Funcionarios', 'U') IS NOT NULL DROP TABLE dbo.Funcionarios;
IF OBJECT_ID('dbo.Categorias', 'U') IS NOT NULL DROP TABLE dbo.Categorias;
IF OBJECT_ID('dbo.Fornecedores', 'U') IS NOT NULL DROP TABLE dbo.Fornecedores;
GO

-- ============================================================
-- TABELA FORNECEDORES
-- ============================================================

CREATE TABLE Fornecedores (
    id_fornecedor INT NOT NULL,
    razao_social VARCHAR(150) NOT NULL,
    cnpj CHAR(18) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),

    CONSTRAINT PK_Fornecedores PRIMARY KEY (id_fornecedor),
    CONSTRAINT UQ_Fornecedores_CNPJ UNIQUE (cnpj),
    CONSTRAINT UQ_Fornecedores_Email UNIQUE (email)
);
GO

-- ============================================================
-- TABELA CATEGORIAS
-- ============================================================

CREATE TABLE Categorias (
    id_categoria INT NOT NULL,
    nome_categoria VARCHAR(100) NOT NULL,

    CONSTRAINT PK_Categorias PRIMARY KEY (id_categoria),
    CONSTRAINT UQ_Categorias_Nome UNIQUE (nome_categoria)
);
GO

-- ============================================================
-- TABELA PRODUTOS
-- ============================================================

CREATE TABLE Produtos (
    id_produto INT NOT NULL,
    nome_produto VARCHAR(150) NOT NULL,
    codigo_barras VARCHAR(50) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    quantidade_estoque INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    id_fornecedor INT NOT NULL,

    CONSTRAINT PK_Produtos PRIMARY KEY (id_produto),
    CONSTRAINT UQ_Produtos_CodigoBarras UNIQUE (codigo_barras),

    CONSTRAINT FK_Produtos_Categorias
        FOREIGN KEY (id_categoria)
        REFERENCES Categorias(id_categoria),

    CONSTRAINT FK_Produtos_Fornecedores
        FOREIGN KEY (id_fornecedor)
        REFERENCES Fornecedores(id_fornecedor)
);
GO

-- ============================================================
-- TABELA FUNCIONARIOS
-- ============================================================

CREATE TABLE Funcionarios (
    id_funcionario INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(14) NOT NULL,
    email VARCHAR(100) NOT NULL,

    CONSTRAINT PK_Funcionarios PRIMARY KEY (id_funcionario),
    CONSTRAINT UQ_Funcionarios_CPF UNIQUE (cpf),
    CONSTRAINT UQ_Funcionarios_Email UNIQUE (email)
);
GO

-- ============================================================
-- TABELA MOVIMENTACOES
-- ============================================================

CREATE TABLE Movimentacoes (
    id_movimentacao INT NOT NULL,
    id_produto INT NOT NULL,
    id_funcionario INT NOT NULL,
    tipo_movimentacao VARCHAR(10) NOT NULL,
    quantidade INT NOT NULL,
    data_movimentacao DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_Movimentacoes PRIMARY KEY (id_movimentacao),

    CONSTRAINT FK_Movimentacoes_Produtos
        FOREIGN KEY (id_produto)
        REFERENCES Produtos(id_produto),

    CONSTRAINT FK_Movimentacoes_Funcionarios
        FOREIGN KEY (id_funcionario)
        REFERENCES Funcionarios(id_funcionario),

    CONSTRAINT CK_Movimentacoes_Tipo
        CHECK (tipo_movimentacao IN ('ENTRADA','SAIDA'))
);
GO

-- ============================================================
-- TABELA PEDIDOS DE COMPRA
-- ============================================================

CREATE TABLE PedidosCompra (
    id_pedido INT NOT NULL,
    id_fornecedor INT NOT NULL,
    data_pedido DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    valor_total DECIMAL(12,2) NOT NULL,

    CONSTRAINT PK_PedidosCompra PRIMARY KEY (id_pedido),

    CONSTRAINT FK_PedidosCompra_Fornecedores
        FOREIGN KEY (id_fornecedor)
        REFERENCES Fornecedores(id_fornecedor),

    CONSTRAINT CK_PedidosCompra_Valor
        CHECK (valor_total > 0)
);
GO

-- ============================================================
-- TABELA ITENS PEDIDO
-- ============================================================

CREATE TABLE ItensPedido (
    id_item INT NOT NULL,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    valor_unitario DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_ItensPedido PRIMARY KEY (id_item),

    CONSTRAINT FK_ItensPedido_Pedidos
        FOREIGN KEY (id_pedido)
        REFERENCES PedidosCompra(id_pedido),

    CONSTRAINT FK_ItensPedido_Produtos
        FOREIGN KEY (id_produto)
        REFERENCES Produtos(id_produto),

    CONSTRAINT CK_ItensPedido_Quantidade
        CHECK (quantidade > 0)
);
GO

-- ============================================================
-- INSERÇÃO DE DADOS
-- ============================================================

INSERT INTO Fornecedores VALUES
(1,'TechDistribuidora Ltda','12.345.678/0001-90','contato@techdist.com.br','(11)98765-4321'),
(2,'Suprimentos Global S.A.','98.765.432/0001-10','vendas@supglobal.com.br','(21)93456-7890'),
(3,'Importados Brasil Comercial','55.444.333/0001-22','comercial@impbrasil.com.br','(31)99887-6655');
GO

INSERT INTO Categorias VALUES
(1,'Eletrônicos'),
(2,'Informática'),
(3,'Papelaria'),
(4,'Limpeza');
GO

INSERT INTO Produtos VALUES
(1,'Notebook Dell Inspiron 15','7891234560001',3499.90,10,2,1),
(2,'Mouse Sem Fio Logitech','7891234560002',89.90,50,2,1),
(3,'Smartphone Samsung A54','7891234560003',1899.00,20,1,2),
(4,'Cabo HDMI 2m','7891234560004',29.90,80,2,2),
(5,'Resma de Papel A4 500fls','7891234560005',32.50,200,3,3),
(6,'Caneta Esferográfica (cx12)','7891234560006',14.90,150,3,3),
(7,'Detergente Líquido 500ml','7891234560007',5.80,300,4,3),
(8,'Headset USB Gamer','7891234560008',249.90,35,1,1);
GO

INSERT INTO Funcionarios VALUES
(1,'Ana Paula Souza','123.456.789-01','ana.souza@empresa.com.br'),
(2,'Carlos Eduardo Lima','987.654.321-09','carlos.lima@empresa.com.br'),
(3,'Mariana Oliveira','456.789.123-05','mariana.oliveira@empresa.com.br');
GO

INSERT INTO Movimentacoes VALUES
(1,1,1,'ENTRADA',10,'2025-06-01 08:00:00'),
(2,2,1,'ENTRADA',50,'2025-06-01 08:30:00'),
(3,3,2,'ENTRADA',20,'2025-06-02 09:00:00'),
(4,4,2,'ENTRADA',80,'2025-06-02 09:15:00'),
(5,5,3,'ENTRADA',200,'2025-06-03 10:00:00'),
(6,1,1,'SAIDA',3,'2025-06-05 11:00:00'),
(7,2,2,'SAIDA',15,'2025-06-06 14:00:00'),
(8,3,3,'SAIDA',5,'2025-06-07 15:30:00'),
(9,7,1,'ENTRADA',300,'2025-06-10 08:00:00'),
(10,8,2,'SAIDA',10,'2025-06-12 16:00:00');
GO

-- ============================================================
-- CONSULTAS PARA TESTE
-- ============================================================

SELECT * FROM Fornecedores;
SELECT * FROM Categorias;
SELECT * FROM Produtos;
SELECT * FROM Funcionarios;
SELECT * FROM Movimentacoes;
GO