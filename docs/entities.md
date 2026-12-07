# 1. Contexto: Autenticação

Responsável pelo gerenciamento da identidade dos usuários, autenticação e controle de acesso ao sistema.

## 1.1. Entidades

### Usuário

Representa a identidade de um usuário dentro do sistema de autenticação.

**Responsabilidades:**
- Gerenciar as credenciais de acesso.
- Controlar o estado da conta.
- Permitir a autenticação do usuário.
- Gerenciar informações relacionadas à identidade e ao acesso.

**Objetos de Valor:**
- `Email`: representa o endereço de e-mail, garantindo seu formato válido.
- `PasswordHash`: representa a senha armazenada de maneira segura.
- `UserStatus`: representa o estado da conta, como ativa, pendente ou bloqueada.

---

# 2. Contexto: Portfolio

Responsável pelo gerenciamento dos investimentos realizados pelos usuários, incluindo posições, movimentações e contas de custódia.

O contexto mantém o estado atual dos investimentos e seu histórico de operações.

## 2.1. Entidades

### Usuário

Representa o proprietário das carteiras dentro deste contexto.

**Responsabilidades:**
- Identificar o proprietário das carteiras.
- Estabelecer a relação entre o usuário e seus investimentos.

### Carteira

Representa um agrupamento de investimentos pertencente a um usuário.

**Responsabilidades:**
- Organizar os investimentos.
- Agrupar as posições.
- Permitir a separação dos investimentos por estratégias ou objetivos.

**Objetos de Valor:**
- `PortfolioName`: representa o nome da carteira.
- `Description`: representa sua descrição.

### Posição

Representa a quantidade de determinado instrumento financeiro mantida pelo usuário em uma carteira e conta de custódia.

**Responsabilidades:**
- Manter o estado atual do investimento.
- Controlar a quantidade disponível.
- Registrar o preço médio.
- Refletir os efeitos das movimentações realizadas.

**Objetos de Valor:**
- `Quantity`: representa a quantidade do instrumento financeiro.
- `AveragePrice`: representa o preço médio de aquisição.
- `Money`: representa valores monetários com moeda definida.

### Movimentação

Representa uma operação realizada pelo usuário que afeta seus investimentos.

**Responsabilidades:**
- Registrar operações de compra e venda.
- Registrar recebimentos de proventos.
- Registrar resgates e vencimentos.
- Preservar o histórico das operações.
- Fornecer informações para atualização das posições.

**Objetos de Valor:**
- `MovementType`: representa o tipo de movimentação, como compra, venda, dividendo, JCP, resgate ou vencimento.
- `Quantity`: representa a quantidade movimentada.
- `Money`: representa valores monetários.
- `OperationDate`: representa a data da operação.
- `SettlementDate`: representa a data de liquidação.

### Conta de Custódia

Representa uma conta mantida pelo usuário em uma instituição financeira, na qual seus investimentos estão registrados.

**Responsabilidades:**
- Identificar a instituição responsável pela custódia.
- Separar investimentos mantidos em diferentes instituições.
- Permitir a organização das posições por conta.

**Objetos de Valor:**
- `AccountIdentifier`: representa a identificação da conta.
- `CustodyAccountType`: representa o tipo de conta.
- `AccountStatus`: representa o estado da conta.

---

# 3. Contexto: Planejamento

Responsável pelo gerenciamento dos objetivos financeiros e pela definição da distribuição desejada dos investimentos.

Também fornece uma visão analítica da carteira atual, permitindo comparar a alocação existente com os objetivos definidos.

## 3.1. Entidades

### Objetivo

Representa uma meta financeira que o usuário deseja alcançar.

**Responsabilidades:**
- Registrar objetivos financeiros.
- Definir valores desejados.
- Estabelecer prazos.
- Acompanhar o progresso das metas.

**Objetos de Valor:**
- `Money`: representa o valor financeiro desejado.
- `TargetDate`: representa a data prevista para atingir o objetivo.
- `ObjectiveStatus`: representa o estado do objetivo.

### Alocação Alvo

Representa a distribuição desejada dos investimentos entre classes, categorias ou instrumentos financeiros.

**Responsabilidades:**
- Definir percentuais desejados.
- Estabelecer a distribuição pretendida.
- Permitir a comparação entre a alocação atual e a desejada.

**Objetos de Valor:**
- `Percentage`: representa um percentual de alocação.
- `Money`: representa o valor financeiro desejado.
- `AssetClassification`: representa a classe ou categoria do ativo.

### Visão da Carteira

Representa uma projeção dos dados da Carteira, utilizada pelo Planejamento para analisar a distribuição atual dos investimentos.

**Responsabilidades:**
- Consolidar as informações das posições.
- Disponibilizar os valores atuais dos investimentos.
- Calcular a distribuição percentual.
- Permitir comparações com as alocações desejadas.

**Objetos de Valor:**
- `Money`: representa os valores de mercado.
- `Percentage`: representa a distribuição percentual.
- `ReferenceDate`: representa a data de referência dos dados.

---

# 4. Contexto: Catálogo

Responsável pelo cadastro e gerenciamento dos instrumentos financeiros e das ofertas disponibilizadas pelas instituições distribuidoras.

Seu objetivo é centralizar as informações cadastrais dos produtos financeiros, permitindo que outros contextos identifiquem os instrumentos utilizados pelos usuários.

## 4.1. Entidades

### Instrumento Financeiro

Representa a identidade de um instrumento de investimento, independentemente da instituição pela qual ele é adquirido.

**Responsabilidades:**
- Centralizar o cadastro dos instrumentos.
- Identificar suas características.
- Permitir que outros contextos referenciem os investimentos.
- Disponibilizar informações cadastrais.

**Objetos de Valor:**
- `Ticker`: representa o código de negociação.
- `Currency`: representa a moeda.
- `Issuer`: representa as informações cadastrais do emissor.
- `InstrumentType`: representa o tipo do instrumento financeiro.
- `InstrumentStatus`: representa seu estado.

### Fundo de Investimento

Representa as características específicas de um fundo de investimento.

**Responsabilidades:**
- Armazenar informações específicas dos fundos.
- Identificar administradores e gestores.
- Registrar características regulatórias e cadastrais.

**Objetos de Valor:**
- `CNPJ`: representa o cadastro nacional da pessoa jurídica.
- `FundCategory`: representa a categoria do fundo.
- `Benchmark`: representa o índice ou referência de desempenho.

### Oferta

Representa um produto de investimento disponibilizado por uma instituição distribuidora, com condições específicas de aquisição.

**Responsabilidades:**
- Registrar as condições comerciais dos produtos.
- Identificar a instituição distribuidora.
- Vincular a oferta ao instrumento financeiro correspondente.
- Controlar a disponibilidade das ofertas.

**Objetos de Valor:**
- `InterestRate`: representa a taxa de rentabilidade.
- `FinancialIndex`: representa o indexador utilizado.
- `MaturityDate`: representa o vencimento.
- `MinimumInvestment`: representa o valor mínimo de aplicação.
- `Liquidity`: representa as condições de liquidez.
- `OfferStatus`: representa o estado da oferta.

### Corretora / Instituição Distribuidora

Representa uma instituição que disponibiliza produtos de investimento aos investidores.

**Responsabilidades:**
- Manter o cadastro das instituições.
- Identificar os distribuidores das ofertas.
- Fornecer informações cadastrais utilizadas pelos demais contextos.

**Objetos de Valor:**
- `CNPJ`.
- `InstitutionName`.
- `InstitutionStatus`.

### Classificação Tributária

Representa as informações de classificação fiscal associadas aos instrumentos financeiros.

**Responsabilidades:**
- Identificar a classificação tributária dos instrumentos.
- Manter referências às classificações fornecidas pelo contexto Tributação.
- Disponibilizar informações cadastrais necessárias para a integração com Tributação.

**Objetos de Valor:**
- `TaxClassificationCode`.
- `TaxCategory`.

## 4.2. Agregados

### Agregado: Instrumento Financeiro

**Descrição:**

Responsável por manter a identidade e as características cadastrais de um instrumento financeiro.

**Entidade Raiz:**
- Instrumento Financeiro.

**Entidades:**
- Fundo de Investimento (quando aplicável, como especialização ou extensão).

---

# 5. Contexto: Mercado

Responsável pelo gerenciamento das informações de mercado dos instrumentos financeiros, incluindo cotações, históricos de preços e integração com provedores externos.

## 5.1. Entidades

### Cotação

Representa o preço de mercado de um instrumento financeiro em determinado momento.

**Responsabilidades:**
- Registrar preços de mercado.
- Manter o histórico de cotações.
- Identificar a fonte dos dados.
- Disponibilizar informações utilizadas no cálculo do valor de mercado dos investimentos.

**Objetos de Valor:**
- `Money`: representa o preço da cotação.
- `Currency`: representa a moeda.
- `QuoteType`: representa o tipo de cotação.
- `ReferenceDate`: representa a data e hora de referência.
- `TradingVolume`: representa o volume negociado.

### Provedor de Dados

Representa uma fonte externa responsável por disponibilizar informações de mercado.

**Responsabilidades:**
- Identificar os provedores de dados.
- Manter informações de integração.
- Permitir a identificação da origem das cotações.

**Objetos de Valor:**
- `ProviderName`.
- `ProviderType`.
- `ProviderStatus`.

---

# 6. Contexto: Tributação

Responsável pelo gerenciamento das regras fiscais aplicáveis aos investimentos e pela apuração dos impostos relacionados às operações e aos rendimentos.

## 6.1. Entidades

### Regime Tributário

Representa uma modalidade ou classificação tributária utilizada para organizar os tratamentos fiscais aplicáveis aos investimentos.

**Responsabilidades:**
- Organizar os tratamentos tributários.
- Identificar modalidades de tributação.
- Relacionar regimes às regras fiscais correspondentes.

**Objetos de Valor:**
- `TaxCategory`: representa a categoria tributária.
- `ValidityPeriod`: representa o período de vigência.
- `TaxStatus`: representa o estado do regime.

### Regra Tributária

Representa uma regra específica utilizada para determinar a tributação de uma operação ou rendimento.

**Responsabilidades:**
- Definir alíquotas.
- Determinar bases de cálculo.
- Estabelecer condições de isenção.
- Definir critérios de aplicação das regras.
- Controlar a vigência das regras fiscais.

**Objetos de Valor:**
- `TaxRate`: representa a alíquota.
- `TaxBase`: representa a base de cálculo.
- `ValidityPeriod`: representa o período de vigência.
- `TaxCondition`: representa as condições para aplicação da regra.

### Apuração Tributária

Representa o processo de determinação dos impostos devidos a partir das operações e dos rendimentos do investidor.

**Responsabilidades:**
- Consolidar informações das operações.
- Aplicar as regras tributárias.
- Calcular os impostos devidos.
- Registrar os resultados da apuração.

**Objetos de Valor:**
- `Money`: representa valores monetários.
- `TaxRate`: representa alíquotas aplicadas.
- `TaxPeriod`: representa o período de apuração.
- `TaxStatus`: representa o estado da apuração.

---

# 7. Contexto: Obrigações

Responsável pelo gerenciamento das obrigações financeiras do usuário, abrangendo valores a pagar e valores a receber. Controla os valores, prazos, parcelas e pagamentos ou recebimentos, além de emitir notificações sobre vencimentos e pendências.

## 6.1. Entidades

### Obrigações Financeiras

Representa um compromisso financeiro assumido pelo usuário, seja uma dívida que ele precisa pagar ou um valor que tem direito a receber.

**Responsabilidades:**
- Registrar e gerenciar obrigações financeiras.
- Identificar as partes envolvidas, como credor e devedor.
- Definir o valor total da obrigação e seu saldo pendente.
- Gerenciar as condições financeiras, como taxas de juros, multas e descontos.
- Calcular a atualização dos valores conforme as condições estabelecidas.
- Acompanhar a situação da obrigação, como pendente, parcialmente quitada ou finalizada.

**Objetos de Valor:**
- `Money`: representa valores monetários.
- `InterestRate`: representa a taxa de juros aplicada à obrigação.
- `PaymentTerms`: representa as condições e regras de pagamento.
- `ObligationType`: representa o tipo da obrigação, indicando se é um valor a pagar ou a receber.
- `ObligationStatus`: representa o estado atual da obrigação.

### Parcelas

Representa partes que devem ser pagas separadas das obrigações financeiras.

**Responsabilidades:**
- Registrar os valores dividos em periodos para pagar a divida como um todo.
- Identificar o devedor ou o recebedor

**Objetos de Valor:**
- `Money`: representa valores monetários da parcela.
- `DueDate`: representa a data de vencimento da parcela.
- `PaymentDate`: representa a data em que a parcela foi paga ou recebida.
- `InstallmentStatus`: representa o estado atual da parcela.


## 4.2. Agregados

### Agregado: Obrigação Financeira

**Descrição:**

Responsável por gerenciar os compromissos financeiros do usuário, controlando valores a pagar e a receber, suas condições financeiras, parcelas e respectivos pagamentos ou recebimentos.

**Entidade Raiz:**
- Obrigação Financeira.

**Entidades:**
- Parcela.

---