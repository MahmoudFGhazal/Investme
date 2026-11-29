# Adoção do React para o Frontend

Descrição: Definição da biblioteca e das tecnologias utilizadas no desenvolvimento da interface do usuário do Investme.

Data: 29/11/2026

Status: Aceito

## Contexto

O Investme necessita de uma interface web responsiva, capaz de apresentar informações financeiras, dashboards, gráficos e funcionalidades para gerenciamento de contas, transações e investimentos.

A aplicação deverá consumir os serviços disponibilizados pelo backend por meio de APIs REST, mantendo a independência entre as camadas de frontend e backend.

Também é necessário utilizar tecnologias que favoreçam a componentização, reutilização de código, organização e manutenção da interface.

## Decisão

Adotar React como biblioteca principal para o desenvolvimento do frontend, utilizando TypeScript como linguagem de programação e Vite como ferramenta de build e ambiente de desenvolvimento.

A interface será desenvolvida por meio de componentes reutilizáveis, mantendo a separação de responsabilidades e facilitando a evolução das funcionalidades.

A comunicação com o backend será realizada por meio de requisições HTTP, consumindo as APIs REST disponibilizadas pelo Spring Boot.

## Alternativas
1. Angular: framework baseado em TypeScript, que oferece uma estrutura mais opinativa e recursos integrados para o desenvolvimento de aplicações web.

2. Vue.js: framework progressivo que oferece uma abordagem simplificada para construção de interfaces.

3. Next.js: framework baseado em React que oferece recursos adicionais, como renderização no servidor (SSR), geração de páginas estáticas e roteamento integrado.

4. Flutter: framework do Google que utiliza Dart e permite desenvolver aplicações para diferentes plataformas, incluindo web, Android e iOS.

## Consequencia
- Desenvolvimento de interfaces por meio de componentes reutilizáveis.

- Grande ecossistema de bibliotecas e ferramentas disponíveis.

- Facilidade de integração com APIs REST.

- Aproveitamento do TypeScript para tipagem estática e identificação de erros durante o desenvolvimento.

- Maior flexibilidade na organização e estruturação da aplicação.

- Necessidade de definir e padronizar bibliotecas complementares para funcionalidades como roteamento e gerenciamento de estado.

- Necessidade de familiarização com os conceitos de componentização, ciclo de vida e gerenciamento de estado do React.