# Integração com a BRAPI

Descrição: Definição da utilização da BRAPI como fonte externa de dados do mercado financeiro.

Data: 29/11/2026

Status: Proposto

## Contexto

O Investme necessita consultar informações do mercado financeiro para complementar os dados cadastrados pelos usuários e permitir o acompanhamento de seus investimentos.

Entre essas informações estão cotações de ativos, preços de mercado e outros indicadores financeiros disponibilizados por fontes externas.

Desenvolver e manter uma infraestrutura própria para obtenção desses dados aumentaria a complexidade do projeto, exigindo integrações com diferentes provedores e mecanismos para atualização das informações.

Dessa forma, é necessário utilizar um serviço externo que disponibilize esses dados por meio de uma API.

## Decisão

Adotar a BRAPI como provedora externa de dados do mercado financeiro, utilizando sua API para consultar informações sobre ativos e suas respectivas cotações.

A integração será realizada por meio do módulo de Investimentos, seguindo os princípios da Arquitetura Hexagonal (Ports and Adapters):

- Port: definição de um contrato interno para consulta dos dados financeiros.

- Adapter: implementação responsável pela comunicação com a API da BRAPI.

- Application: casos de uso responsáveis por consumir os dados disponibilizados pelo contrato, sem depender diretamente da implementação da BRAPI.

As credenciais de acesso, quando necessárias, serão armazenadas em variáveis de ambiente, evitando sua exposição no código-fonte.

Também será considerada a utilização de mecanismos de cache para reduzir requisições externas e melhorar o desempenho das consultas.

## Alternativas
- Integração direta com a B3: obtenção de informações diretamente da infraestrutura ou dos serviços disponibilizados pela bolsa de valores, conforme as possibilidades de acesso e contratação.

- Outros provedores de dados financeiros: utilização de serviços como Alpha Vantage ou outros provedores que disponibilizem APIs para consulta de informações do mercado financeiro.

- Implementação de infraestrutura própria: desenvolvimento de mecanismos próprios para obtenção, processamento e armazenamento dos dados financeiros.

## Consequencia
- Redução da complexidade inicial para obtenção de dados do mercado financeiro.

- Facilidade de integração por meio de uma API externa.

- Menor necessidade de desenvolver e manter infraestrutura própria para coleta de cotações.

- Dependência da disponibilidade e das condições de utilização da BRAPI.

- Possibilidade de limitações relacionadas à quantidade de requisições, planos e disponibilidade dos dados.

- Necessidade de tratar falhas de comunicação, indisponibilidade e respostas inesperadas da API.

- Necessidade de considerar a atualização e a validade das informações recebidas.

- A utilização de uma camada de abstração permite substituir ou adicionar provedores futuramente sem acoplar as regras de negócio diretamente à BRAPI.