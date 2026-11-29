# Adoção do padrão CQRS

Descrição: Definição da separação entre operações de leitura e escrita nos módulos de negócio do Investme.
Data: 29/11/2026

Status: Proposto

## Contexto

O Investme possui diferentes domínios de negócio que envolvem operações de escrita e consultas de informações financeiras.

Módulos como Transações e Investimentos podem apresentar consultas complexas, como históricos de movimentações, consolidação de saldos, rentabilidade e relatórios financeiros.

A utilização de uma estrutura única para leitura e escrita pode dificultar a organização das responsabilidades e a otimização dessas operações conforme a aplicação evolui.

Dessa forma, busca-se uma abordagem que permita separar as responsabilidades de leitura e escrita, mantendo a simplicidade operacional da arquitetura de Monólito Modular.

## Decisão

Adotar o padrão CQRS (Command Query Responsibility Segregation) de maneira lógica nos módulos de negócio que apresentarem necessidade de separação entre operações de leitura e escrita.

As operações serão divididas em:

- Commands: responsáveis por executar operações que alteram o estado do sistema, como criação, atualização e exclusão de registros.

- Queries: responsáveis por consultar informações sem modificar o estado do sistema.

Inicialmente, ambas as operações utilizarão o mesmo banco de dados PostgreSQL, sem a necessidade de separar os modelos de persistência ou utilizar bancos de dados distintos.

A adoção do padrão não implica a utilização de Event Sourcing, sendo mantido o modelo tradicional de persistência dos dados.

## Alternativas
- Arquitetura tradicional em camadas: utilização de uma estrutura compartilhada para operações de leitura e escrita, sem separação explícita entre Commands e Queries.

- CQRS com modelos de persistência separados: utilização de modelos e estruturas de armazenamento independentes para leitura e escrita, permitindo otimizações específicas para cada operação.

- Event Sourcing: armazenamento das alterações do sistema como uma sequência de eventos, permitindo reconstruir o estado das entidades a partir do histórico de eventos.

## Consequencia
- Separação das responsabilidades de leitura e escrita.

- Maior organização dos casos de uso e das regras de negócio.

- Possibilidade de desenvolver consultas específicas e otimizadas para cada necessidade.

- Maior facilidade para evoluir independentemente as operações de leitura e escrita.

- Manutenção da simplicidade operacional por utilizar inicialmente um único banco de dados.

- Aumento da quantidade de classes e estruturas necessárias para organizar Commands e Queries.

- Necessidade de disciplina para evitar a criação de abstrações desnecessárias em operações simples.

- Possibilidade de evoluir futuramente para modelos de leitura e escrita separados, caso exista necessidade de desempenho ou escalabilidade.