# Adoção do PostgreSQL como Banco de Dados

Descrição: Definição do sistema gerenciador de banco de dados utilizado para persistência das informações do Investme.

Data: 29/11/2026

Status: Aceito

## Contexto

O Investme necessita armazenar e gerenciar informações financeiras, como usuários, contas, transações, investimentos e movimentações.

Essas informações possuem relacionamentos e exigem consistência e integridade dos dados, principalmente em operações financeiras que envolvem múltiplas entidades.

Também é necessário utilizar um banco de dados que ofereça suporte a consultas complexas, transações e mecanismos de integridade referencial.

## Decisão

Adotar o PostgreSQL como sistema gerenciador de banco de dados relacional (SGBD).

A escolha considera seu suporte a transações ACID, integridade referencial, consultas SQL e recursos avançados de gerenciamento e manipulação de dados.

A organização interna deverá respeitar a arquitetura modular definida no ADR-001.

## Alternativas
1. MySQL: banco de dados relacional amplamente utilizado, com suporte a transações e integridade referencial.

2. Oracle Database: banco de dados relacional robusto, com recursos avançados para ambientes corporativos.

## Consequencia
- Garantia de integridade referencial por meio de restrições e relacionamentos.

- Suporte a transações ACID, proporcionando maior consistência nas operações financeiras.

- Possibilidade de realizar consultas complexas utilizando SQL.

- Disponibilidade de recursos avançados, como índices, views e JSONB.

- Tecnologia open source, sem necessidade de licenciamento comercial para utilização.

- A estrutura relacional exige planejamento prévio para alterações significativas no modelo de dados.