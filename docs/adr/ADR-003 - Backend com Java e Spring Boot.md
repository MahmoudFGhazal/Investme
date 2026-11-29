# Adoção do Java e Spring Boot para o Backend

Descrição: Definição da linguagem de programação e do framework utilizados no desenvolvimento do backend do Investme.

Data: 29/11/2026

Status: Aceito

## Contexto

O Investme necessita de uma estrutura de backend capaz de implementar regras de negócio, disponibilizar APIs para comunicação com o frontend, gerenciar autenticação e realizar integrações com serviços externos.

A aplicação também exige uma estrutura que favoreça a organização do código, a separação de responsabilidades, a testabilidade e a manutenção a longo prazo.

## Decisão

Adotar Java como linguagem de programação e Spring Boot como framework principal para o desenvolvimento do backend.

O Spring Boot será utilizado para estruturar a aplicação, disponibilizar APIs REST, gerenciar injeção de dependências, implementar mecanismos de segurança e facilitar a integração com o banco de dados e serviços externos.

A organização interna deverá respeitar a arquitetura modular definida no ADR-001.

## Alternativas
1. C# com ASP.NET Core: alternativa baseada no ecossistema .NET, com recursos para desenvolvimento de APIs e aplicações corporativas.

2. TypeScript com Node.js: alternativa baseada em JavaScript/TypeScript, permitindo utilizar a mesma linguagem no frontend e backend.

## Consequencia
- Aproveitamento do ecossistema Spring para desenvolvimento de aplicações corporativas.

- Suporte à injeção de dependências e inversão de controle.

- Facilidade de integração com PostgreSQL por meio do ecossistema Spring Data JPA e Hibernate.

- Disponibilidade de recursos para autenticação, autorização e segurança com Spring Security.

- Maior padronização na organização e implementação das regras de negócio.

- Forte tipagem estática, facilitando a identificação de determinados erros durante a compilação.

- Maior quantidade de configurações e abstrações quando comparado a frameworks mais simples.

- Necessidade de familiarização com o ecossistema Java e seus respectivos frameworks e bibliotecas.

- Possível aumento do consumo de memória e do tempo de inicialização da aplicação, dependendo da configuração e dos recursos utilizados.