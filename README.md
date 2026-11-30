<h1 align="center">Investme</h1>

<p align="center">
  <!-- 🖼️ IMAGEM DE CAPA: adicionar o arquivo em docs/images/capa.png (sugestão: 1200x400px) -->
  <img src="docs/images/capa.png" alt="Capa do Investme" width="100%">
</p>

<p align="center">
  <em>Gerencie seus investimentos e acompanhe o caminho até os seus objetivos financeiros.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/status-em%20planejamento-yellow" alt="Status: em planejamento">
  <img src="https://img.shields.io/badge/Java-Spring%20Boot-6DB33F?logo=springboot&logoColor=white" alt="Java e Spring Boot">
  <img src="https://img.shields.io/badge/React-TypeScript-61DAFB?logo=react&logoColor=black" alt="React e TypeScript">
  <img src="https://img.shields.io/badge/Vite-646CFF?logo=vite&logoColor=white" alt="Vite">
  <img src="https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white" alt="PostgreSQL">
  <a href="LICENSE"><img src="https://polyformproject.org/licenses/noncommercial/1.0.0" alt="Licença PolyForm Noncommercial License 1.0.0"></a>
</p>

---

## Índice

- [Descrição do Projeto](#descrição-do-projeto)
- [Status do Projeto](#status-do-projeto)
- [Funcionalidades e Demonstração da Aplicação](#funcionalidades-e-demonstração-da-aplicação)
- [Acesso ao Projeto](#acesso-ao-projeto)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Pessoas Contribuidoras](#pessoas-contribuidoras)
- [Pessoas Desenvolvedoras do Projeto](#pessoas-desenvolvedoras-do-projeto)
- [Licença](#licença)

---

## Descrição do Projeto

O **Investme** é um sistema desenvolvido pelo grupo GL para ajudar as pessoas a gerenciarem seus investimentos e a atingirem seus objetivos financeiros.

A plataforma permite armazenar e acompanhar a carteira do usuário, disponibiliza a atualização dos índices financeiros utilizados e oferece uma visualização clara da evolução do patrimônio. Com isso, busca proporcionar uma melhor compreensão da situação financeira atual e apoiar decisões conscientes e assertivas.

## Status do Projeto

🚧 **Em planejamento.** O desenvolvimento ainda não foi iniciado.

| Etapa | Situação |
| --- | --- |
| Levantamento de requisitos | ✅ Concluído |
| Decisões de arquitetura (ADRs) | ✅ Registradas (ADR-005 e ADR-006 ainda como *Proposto*) |
| Desenvolvimento | ⏳ Não iniciado |

**Evoluções previstas para o futuro** (fora do escopo inicial):

- Serviço de autenticação independente (SSO, OAuth 2.0 e OpenID Connect)
- Integração com instituições financeiras e Open Finance Brasil
- Arquitetura multiusuário

## Funcionalidades e Demonstração da Aplicação

Funcionalidades previstas, conforme o documento de requisitos:

| Módulo | O que vai fazer |
| --- | --- |
| **Ativos e operações** | Cadastro de ativos (ações, FIIs, ETFs, renda fixa, fundos e criptomoedas); registro de compras, vendas, proventos, resgates e vencimentos; cálculo automático de posição e preço médio; importação de operações via CSV (corretoras e B3) |
| **Carteira** | Visão consolidada com quantidade, preço médio, valor investido, valor atual e resultado em R$ e %; filtros e ordenação por classe, corretora e período; gestão de fundos e cotas |
| **Imposto de Renda** | Cálculo de IR por tipo de ativo, compensação de prejuízos, apuração mensal com data do DARF, resumo anual para a declaração, regras tributárias configuráveis (sem valores fixos no código), come-cotas e tabela regressiva com IOF |
| **Projeção** | Simulação de rentabilidade com aportes, retorno esperado, prazo e inflação; cenários conservador, moderado e otimista; valores brutos e líquidos de IR; estimativa de renda passiva |
| **Diversificação** | Comparativo entre alocação atual e desejada; gráficos de distribuição por classe; sugestão de rebalanceamento e de novos aportes; alertas de desvio |
| **Objetivos financeiros** | Metas com valor-alvo, prazo e prioridade; registro de aportes e retiradas; progresso, valor restante e planejamento de aportes mensais; vínculo com investimentos |
| **Mercado** | Coleta agendada ou sob demanda de indicadores (Ibovespa, S&P 500, dólar, Selic, CDI e IPCA) e cotações; histórico de variações; impacto das altas e quedas no patrimônio; coleta de notícias (opcional) |
| **Resumos** | Resumo patrimonial, resumo financeiro e evolução do patrimônio ao longo do tempo |
| **Backup e dados** | Exportação em JSON ou CSV, backup local (inclusive automático via `pg_dump`), restauração em nova instância e alerta de backup desatualizado |
| **Acesso** | Login e senha, proteção das rotas da API e interface responsiva instalável como PWA |

### Demonstração

> 🚧 A aplicação ainda não possui telas. Esta seção será preenchida durante o desenvolvimento.

<!-- 🖼️ IMAGENS DA DEMONSTRAÇÃO (adicionar quando houver telas):
<p align="center"><img src="docs/images/demo-dashboard.png" alt="Dashboard" width="80%"></p>
<p align="center"><img src="docs/images/demo-carteira.png" alt="Carteira" width="80%"></p>
-->

## Acesso ao Projeto

O projeto ainda não está disponível para uso. As instruções de instalação e execução serão adicionadas assim que o desenvolvimento começar.

## Tecnologias Utilizadas

| Camada | Tecnologia |
| --- | --- |
| **Backend** | Java, Spring Boot (APIs REST, Spring Security, Spring Data JPA/Hibernate) |
| **Frontend** | React, TypeScript e Vite |
| **Banco de dados** | PostgreSQL |
| **Dados de mercado** | [BRAPI](https://brapi.dev) (cotações e indicadores) |

**Arquitetura:** monólito modular organizado por domínio, seguindo Onion Architecture e Clean Architecture. O módulo de autenticação e as integrações externas usam Arquitetura Hexagonal (Ports and Adapters). O uso de CQRS lógico nos módulos de negócio está proposto.

As decisões de arquitetura estão registradas nos ADRs:

- ADR-001: Arquitetura de monólito modular
- ADR-002: PostgreSQL como banco de dados
- ADR-003: Java e Spring Boot no backend
- ADR-004: React no frontend
- ADR-005: CQRS *(proposto)*
- ADR-006: Integração com a BRAPI *(proposto)*

## Pessoas Contribuidoras

Ainda não há pessoas contribuidoras. Contribuições serão bem-vindas quando o projeto estiver aberto a colaboração.

<!-- Quando houver contribuições, usar:
<a href="https://github.com/USUARIO/REPOSITORIO/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=USUARIO/REPOSITORIO" alt="Contribuidores">
</a>
-->

## Pessoas Desenvolvedoras do Projeto

<table>
  <tr>
    <td align="center">
      <!-- 🖼️ FOTO DE PERFIL: adicionar em docs/images/dev-mahas.png (ou usar a foto do GitHub) -->
      <img src="https://avatars.githubusercontent.com/u/178673727?v=4" width="100" alt="Foto de Mahas"><br>
      <b>Mahas</b><br>
      <a href="https://github.com/MahmoudFGhazal">GitHub</a>
    </td>
  </tr>
</table>

## Licença

Este projeto está licenciado sob a [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0).

Você pode usar, estudar e modificar o Investme para fins não comerciais. O uso comercial, incluindo a venda do projeto ou de versões modificadas, não é permitido sem autorização prévia das desenvolvedoras.

Veja o arquivo [LICENSE](https://polyformproject.org/licenses/noncommercial/1.0.0) para o texto completo.
