# Adoção de Arquitetura Monolíta Modular

Descrição: Definição do estilo arquitetural e da organização estrutural da aplicação Investme.

Data: 29/11/2026

Status: Aceito

## Contexto

O Investme necessita de uma arquitetura que permita organizar diferentes domínios de negócio, como usuários, contas, transações, orçamentos e investimentos, mantendo a separação de responsabilidades e facilitando a evolução do sistema.

Além disso, o projeto prevê a integração entre diferentes dispositivos e serviços externos, exigindo uma estrutura que facilite a manutenção, a expansão das funcionalidades e a modularidade com sistemas externos.

## Decisão

Adotar a arquitetura de Monólito Modular, organizando a aplicação em módulos independentes por domínio de negócio.

Cada módulo deverá possuir suas próprias responsabilidades, respeitando a separação entre as camadas de domínio, aplicação, infraestrutura e interface. A organização seguirá os principios da Onion Archtecture e da Clean Architecture, priorizando a independência das regras de negócio em relação a frameworks, tecnologias e detalhes de implementação.

A exceção será o modulo de Autentificação que adotará a Arquitetura Hexagonal. Essa escolha considera a possibilidade de extraí-lo futuramente para um sistema independente, além da necessidade de isolar suas regras de negócio e integrações externas. Sua estrutura será mantida proporcional à complexidade de suas responsabilidades, evitando abstrações desnecessárias.

A comunicação entre módulos deverá ocorrer por meio de contratos bem definidos, evitando o acoplamento direto entre suas implementações internas. 

As integrações com sistemas externos também deverão seguir os princípios da Arquitetura Hexagonal, utilizando portas para definir os contratos de comunicação e adaptadores para implementar as integrações.

## Alternativas
1. Microsserviços: divisão da aplicação em serviços independentes, cada um responsável por um domínio específico.

2. Monólito tradicional: aplicação centralizada, sem uma separação explícita entre os módulos de negócio.

## Consequencia
- Maior organização e separação das responsabilidades.

- Redução do acoplamento entre os domínios de negócio.

- Facilidade de manutenção, testes e evolução da aplicação.

- Menor complexidade operacional quando comparada a uma arquitetura de microsserviços.

- Possibilidade de extrair módulos para serviços independentes futuramente, caso exista necessidade.

- Exige disciplina na definição dos limites e contratos entre os módulos.

- Maior esforço inicial na definição da estrutura e das responsabilidades de cada módulo.

- Possibilidade de aumento da complexidade estrutural caso sejam criadas abstrações desnecessárias.