# 1. Contexto: Identity

Responsável pela identidade dos usuários, pela autenticação e pela proteção de acesso ao sistema.

## 1.1. Entidades

### User

**Descrição:**

Representa a identidade de um usuário dentro do sistema.

**Responsabilidades:**
- Gerenciar as credenciais de acesso.
- Controlar o estado da conta.
- Permitir a autenticação do usuário.

### UserSession

**Descrição:**

Representa uma sessão autenticada de um usuário em um dispositivo.

**Responsabilidades:**
- Controlar a validade e a última atividade da sessão.
- Permitir a revogação da sessão.

### UserSecurityState

**Descrição:**

Representa o estado de segurança de um usuário, usado no bloqueio por tentativas de login malsucedidas.

**Responsabilidades:**
- Contar as tentativas falhas consecutivas.
- Definir e liberar o bloqueio temporário da conta.

### LoginAttempt

**Descrição:**

Representa o registro de uma tentativa de login, utilizado para auditoria e detecção de abuso.

**Responsabilidades:**
- Registrar o resultado de cada tentativa.
- Fornecer o histórico para as regras de bloqueio.

## 1.2. Value-Objects

- `Email`: representa o endereço de e-mail, garantindo formato válido e unicidade.
- `UserName`: representa o nome do usuário.
- `PasswordHash`: representa a senha armazenada de maneira segura.
- `UserStatus`: representa o estado da conta, como ativa ou inativa.
- `SessionTokenHash`: representa o token da sessão armazenado de forma segura.
- `DeviceName`: representa o nome do dispositivo.
- `ClientInfo`: representa o endereço IP e o user agent do cliente.
- `SessionExpiration`: representa a data de expiração da sessão.
- `Revocation`: representa a data e o motivo da revogação de uma sessão.
- `FailedAttemptCount`: representa a quantidade de tentativas falhas consecutivas.
- `AccountLock`: representa a data até a qual a conta permanece bloqueada.
- `LoginIdentifier`: representa o identificador informado na tentativa de login.
- `LoginResult`: representa o resultado da tentativa (sucesso ou falha) e o motivo da falha.

## 1.3. Agregados

### Agregado: User

**Descrição:**

Responsável por manter a identidade do usuário e as regras de bloqueio de acesso.

**Entidade Raiz:**
- User

**Entidades Internas:**
- UserSecurityState

**ValueObjects:**
- `Email`
- `UserName`
- `PasswordHash`
- `UserStatus`
- `FailedAttemptCount`
- `AccountLock`

### Agregado: UserSession

**Descrição:**

Responsável pelo ciclo de vida de uma sessão autenticada. Referencia o usuário apenas por identificador.

**Entidade Raiz:**
- UserSession

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `SessionTokenHash`
- `DeviceName`
- `ClientInfo`
- `SessionExpiration`
- `Revocation`

### Agregado: LoginAttempt

**Descrição:**

Registro imutável de uma tentativa de login. O usuário é opcional, pois o identificador informado pode não existir.

**Entidade Raiz:**
- LoginAttempt

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `LoginIdentifier`
- `ClientInfo`
- `LoginResult`

---

# 2. Contexto: Portfolio

Responsável pelo gerenciamento dos investimentos realizados pelos usuários, incluindo posições, movimentações e contas de custódia.

O contexto mantém o estado atual dos investimentos e seu histórico de operações.

## 2.1. Entidades

### Portfolio

**Descrição:**

Representa um agrupamento de investimentos pertencente a um usuário.

**Responsabilidades:**
- Organizar os investimentos.
- Identificar o proprietário por meio do `OwnerId`.
- Permitir a separação dos investimentos por estratégias ou objetivos.

### CustodyAccount

**Descrição:**

Representa uma conta mantida pelo usuário em uma instituição financeira, na qual seus investimentos estão registrados.

**Responsabilidades:**
- Identificar a instituição responsável pela custódia.
- Separar investimentos mantidos em diferentes instituições.
- Permitir a organização das posições por conta.

### Position

**Descrição:**

Representa a quantidade de determinada oferta mantida pelo usuário em uma conta de custódia.

**Responsabilidades:**
- Manter o estado atual do investimento.
- Controlar a quantidade disponível.
- Registrar o preço médio e o valor investido.
- Refletir os efeitos das movimentações realizadas.

### Movement

**Descrição:**

Representa uma operação realizada pelo usuário que afeta seus investimentos.

**Responsabilidades:**
- Registrar compras, vendas, aportes e resgates.
- Registrar proventos, amortizações, come-cotas, bonificações, desdobramentos e vencimentos.
- Preservar o histórico das operações.
- Fornecer informações para atualização das posições.

## 2.2. Value-Objects

- `Money`: representa valores monetários com moeda definida.
- `Quantity`: representa a quantidade de um instrumento financeiro.
- `OwnerId`: representa o identificador do usuário proprietário, vindo do contexto Identity.
- `PortfolioName`: representa o nome da carteira.
- `DefaultPortfolio`: indica se a carteira é a padrão do usuário.
- `BrokerId`: representa a referência à corretora do contexto Catalog.
- `AccountNickname`: representa o apelido da conta de custódia.
- `AccountStatus`: representa o estado da conta de custódia.
- `OfferId`: representa a referência à oferta do contexto Catalog.
- `AveragePrice`: representa o preço médio de aquisição.
- `InvestedAmount`: representa o valor total investido.
- `FirstInvestmentDate`: representa a data do primeiro investimento.
- `MovementType`: representa o tipo da movimentação, como compra, venda, aporte, resgate, provento, amortização, come-cotas, bonificação, desdobramento ou vencimento.
- `OperationDate`: representa a data da operação.
- `UnitPrice`: representa o preço unitário da operação.
- `GrossAmount`: representa o valor bruto da operação.
- `Fees`: representa as taxas cobradas na operação.
- `WithheldTax`: representa o imposto retido na operação.

## 2.3. Agregados

### Agregado: Portfolio

**Descrição:**

Responsável por organizar as carteiras do usuário e suas contas de custódia. O nome da carteira é único por usuário e existe no máximo uma carteira padrão.

**Entidade Raiz:**
- Portfolio

**Entidades Internas:**
- CustodyAccount

**ValueObjects:**
- `OwnerId`
- `PortfolioName`
- `DefaultPortfolio`
- `BrokerId`
- `AccountNickname`
- `AccountStatus`

### Agregado: Position

**Descrição:**

Responsável por manter o estado de um investimento e o histórico de operações que o originaram. Existe uma posição por conta de custódia e oferta, e a quantidade nunca é negativa.

**Entidade Raiz:**
- Position

**Entidades Internas:**
- Movement

**ValueObjects:**
- `OfferId`
- `Quantity`
- `AveragePrice`
- `InvestedAmount`
- `FirstInvestmentDate`
- `MovementType`
- `OperationDate`
- `UnitPrice`
- `GrossAmount`
- `Fees`
- `WithheldTax`
- `Money`

---

# 3. Contexto: Planning

Responsável pelo gerenciamento dos objetivos financeiros e pela definição da distribuição desejada dos investimentos.

Também fornece uma visão analítica da carteira atual, permitindo comparar a alocação existente com os objetivos definidos.

## 3.1. Entidades

### Goal

**Descrição:**

Representa uma meta financeira que o usuário deseja alcançar.

**Responsabilidades:**
- Registrar objetivos financeiros.
- Definir valores desejados e prazos.
- Vincular parcelas de posições ao objetivo.
- Acompanhar o progresso da meta.

### AllocationPlan

**Descrição:**

Representa a distribuição desejada dos investimentos de um usuário entre as classes de ativo.

**Responsabilidades:**
- Definir os percentuais desejados por classe de ativo.
- Garantir que a distribuição some 100%.
- Permitir a comparação entre a alocação atual e a desejada.

### PortfolioSnapshot

**Descrição:**

Representa uma projeção dos dados da carteira em uma data, utilizada pelo Planning para analisar a distribuição dos investimentos.

**Responsabilidades:**
- Consolidar o valor da carteira na data de referência.
- Manter o histórico da carteira.
- Calcular a distribuição percentual por classe de ativo.
- Permitir comparações com as alocações desejadas.

### Projection

**Descrição:**

Representa uma simulação da evolução do patrimônio e da rentabilidade, com ou sem um objetivo associado.

**Responsabilidades:**
- Registrar as premissas da simulação.
- Armazenar o resultado projetado.

## 3.2. Value-Objects

- `Money`: representa valores monetários.
- `Percentage`: representa um percentual, como a participação de uma classe de ativo.
- `ReferenceDate`: representa a data de referência dos dados.
- `GoalName`: representa o nome do objetivo.
- `TargetAmount`: representa o valor que se deseja alcançar.
- `TargetDate`: representa a data prevista para atingir o objetivo.
- `GoalStatus`: representa o estado do objetivo.
- `PositionAllocation`: representa uma posição do contexto Portfolio e o percentual dela destinado ao objetivo.
- `AssetClassId`: representa a referência à classe de ativo do contexto Catalog.
- `AllocationTarget`: representa uma classe de ativo e o percentual desejado para ela.
- `PortfolioId`: representa a referência à carteira do contexto Portfolio.
- `TotalAmount`: representa o valor total da carteira na data.
- `AssetClassBreakdown`: representa o valor, o percentual atual e o percentual desejado de cada classe de ativo.
- `ProjectionAssumptions`: representa aporte mensal, taxa esperada, horizonte e cenário.
- `ProjectionResult`: representa a série de valores projetada.
- `GeneratedAt`: representa a data de geração.

## 3.3. Agregados

### Agregado: Goal

**Descrição:**

Responsável por gerenciar uma meta financeira e as parcelas de posições destinadas a ela.

**Entidade Raiz:**
- Goal

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `GoalName`
- `TargetAmount`
- `TargetDate`
- `GoalStatus`
- `PositionAllocation`
- `Money`

### Agregado: AllocationPlan

**Descrição:**

Responsável por manter a distribuição desejada do usuário, garantindo que os percentuais somem 100%.

**Entidade Raiz:**
- AllocationPlan

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `AllocationTarget`
- `AssetClassId`
- `Percentage`

### Agregado: PortfolioSnapshot

**Descrição:**

Responsável por manter a foto da carteira em uma data. Existe uma foto por carteira e data.

**Entidade Raiz:**
- PortfolioSnapshot

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `PortfolioId`
- `ReferenceDate`
- `TotalAmount`
- `AssetClassBreakdown`
- `Money`
- `Percentage`

### Agregado: Projection

**Descrição:**

Responsável por manter uma simulação gerada para uma carteira.

**Entidade Raiz:**
- Projection

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `PortfolioId`
- `ProjectionAssumptions`
- `ProjectionResult`
- `GeneratedAt`

---

# 4. Contexto: Catalog

Responsável pelo cadastro e gerenciamento dos instrumentos financeiros e das ofertas disponibilizadas pelas instituições distribuidoras.

Seu objetivo é centralizar as informações cadastrais dos produtos financeiros, permitindo que outros contextos identifiquem os instrumentos utilizados pelos usuários.

## 4.1. Entidades

### FinancialInstrument

**Descrição:**

Representa a identidade de um instrumento de investimento, independentemente da instituição pela qual ele é adquirido.

**Responsabilidades:**
- Centralizar o cadastro dos instrumentos.
- Identificar suas características.
- Informar o indexador quando o retorno for pós-fixado ou híbrido.
- Permitir que outros contextos referenciem os investimentos.

### InvestmentFund

**Descrição:**

Representa as características específicas de um fundo de investimento. A cota é o instrumento e o fundo é uma extensão dele.

**Responsabilidades:**
- Armazenar informações específicas dos fundos.
- Identificar o gestor.
- Registrar taxas, prazo de resgate e se há come-cotas.

### Offer

**Descrição:**

Representa um produto de investimento disponibilizado por uma instituição distribuidora, com condições específicas de aquisição. As condições são imutáveis: quando mudam, cria-se uma nova oferta.

**Responsabilidades:**
- Registrar as condições comerciais dos produtos.
- Vincular a oferta ao instrumento e à instituição distribuidora.
- Controlar o período de validade da oferta.
- Identificar a oferta padrão de um instrumento em uma corretora.

### Broker

**Descrição:**

Representa uma instituição que disponibiliza produtos de investimento aos investidores.

**Responsabilidades:**
- Manter o cadastro das instituições.
- Identificar os distribuidores das ofertas.

### AssetClass

**Descrição:**

Representa a classe de um ativo, usada na diversificação da carteira.

**Responsabilidades:**
- Classificar os instrumentos.
- Permitir a análise da distribuição dos investimentos.

### BenchmarkIndex

**Descrição:**

Representa um indexador de referência, como CDI, Selic ou IPCA.

**Responsabilidades:**
- Identificar os indexadores utilizados pelos instrumentos.

### TaxClassification

**Descrição:**

Representa a classificação tributária associada aos instrumentos. É uma réplica do regime tributário definido no contexto Taxation e compartilha seu identificador.

**Responsabilidades:**
- Identificar a classificação tributária dos instrumentos.
- Manter a referência às classificações fornecidas pelo contexto Taxation.

## 4.2. Value-Objects

- `Money`: representa valores monetários.
- `Currency`: representa a moeda.
- `Cnpj`: representa o cadastro nacional da pessoa jurídica, com validação do formato.
- `InstrumentType`: representa o tipo do instrumento (ação, FII, ETF, BDR, renda fixa, tesouro, cota de fundo, cripto ou outro).
- `InstrumentName`: representa o nome do instrumento.
- `Ticker`: representa o código de negociação.
- `Isin`: representa o código ISIN.
- `Issuer`: representa as informações cadastrais do emissor.
- `MaturityDate`: representa a data de vencimento.
- `InstrumentStatus`: representa o estado do instrumento.
- `AssetClassId`: representa a referência à classe de ativo.
- `TaxClassificationId`: representa a referência à classificação tributária.
- `BenchmarkIndexId`: representa a referência opcional ao indexador.
- `FundCategory`: representa a categoria do fundo.
- `FundManager`: representa o gestor do fundo.
- `FundFees`: representa as taxas de administração e de performance.
- `RedemptionTerms`: representa o prazo de resgate em dias.
- `TaxPrepaymentPolicy`: indica se o fundo possui come-cotas.
- `ReturnType`: representa o tipo de retorno (prefixado, pós-fixado, híbrido ou variável).
- `IndexPercentage`: representa o percentual do indexador, como 107% do CDI.
- `FixedRate`: representa a taxa anual fixa.
- `GracePeriod`: representa o prazo de carência.
- `MinimumInvestment`: representa o valor mínimo de aplicação.
- `ValidityPeriod`: representa o período em que a oferta está disponível.
- `BrokerName`: representa o nome da instituição.
- `BrokerStatus`: representa o estado da instituição.
- `AssetClassName`: representa o nome da classe, como renda fixa, ações, FIIs, fundos, cripto ou exterior.
- `IndexCode`: representa o código do indexador.
- `IndexName`: representa o nome do indexador.
- `TaxRegimeId`: representa o identificador do regime tributário que originou a classificação.
- `ClassificationName`: representa o nome da classificação tributária.

## 4.3. Agregados

### Agregado: FinancialInstrument

**Descrição:**

Responsável por manter a identidade e as características cadastrais de um instrumento financeiro.

**Entidade Raiz:**
- FinancialInstrument

**Entidades Internas:**
- InvestmentFund (quando aplicável, como extensão do instrumento)

**ValueObjects:**
- `InstrumentType`
- `InstrumentName`
- `Ticker`
- `Isin`
- `Issuer`
- `Currency`
- `MaturityDate`
- `InstrumentStatus`
- `AssetClassId`
- `TaxClassificationId`
- `BenchmarkIndexId`
- `Cnpj`
- `FundCategory`
- `FundManager`
- `FundFees`
- `RedemptionTerms`
- `TaxPrepaymentPolicy`

### Agregado: Offer

**Descrição:**

Responsável por preservar as condições comerciais contratadas. Existe apenas uma oferta padrão por instrumento e corretora.

**Entidade Raiz:**
- Offer

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `ReturnType`
- `IndexPercentage`
- `FixedRate`
- `MaturityDate`
- `GracePeriod`
- `MinimumInvestment`
- `ValidityPeriod`
- `Money`

### Agregado: Broker

**Descrição:**

Responsável pelo cadastro de uma instituição distribuidora.

**Entidade Raiz:**
- Broker

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `Cnpj`
- `BrokerName`
- `BrokerStatus`

### Agregado: AssetClass

**Descrição:**

Responsável pelo cadastro de uma classe de ativo.

**Entidade Raiz:**
- AssetClass

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `AssetClassName`

### Agregado: BenchmarkIndex

**Descrição:**

Responsável pelo cadastro de um indexador.

**Entidade Raiz:**
- BenchmarkIndex

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `IndexCode`
- `IndexName`

### Agregado: TaxClassification

**Descrição:**

Responsável por manter a réplica de uma classificação tributária.

**Entidade Raiz:**
- TaxClassification

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `TaxRegimeId`
- `ClassificationName`

---

# 5. Contexto: Market

Responsável pelo gerenciamento das informações de mercado dos instrumentos financeiros, incluindo cotações, taxas de indexadores e integração com provedores externos.

## 5.1. Entidades

### DataProvider

**Descrição:**

Representa uma fonte externa responsável por disponibilizar informações de mercado.

**Responsabilidades:**
- Identificar os provedores de dados.
- Manter informações de integração.
- Permitir a identificação da origem das cotações e das taxas.

### Quote

**Descrição:**

Representa o preço de mercado de um instrumento financeiro em determinada data, segundo um provedor.

**Responsabilidades:**
- Registrar preços de mercado.
- Manter o histórico de cotações.
- Identificar a fonte dos dados.
- Disponibilizar informações utilizadas no cálculo do valor de mercado dos investimentos.

### IndexRate

**Descrição:**

Representa a taxa de um indexador em determinado período, segundo um provedor.

**Responsabilidades:**
- Registrar as taxas dos indexadores.
- Manter o histórico das taxas.
- Guardar o código do indexador para não depender do contexto Catalog.

## 5.2. Value-Objects

- `Percentage`: representa um percentual.
- `ReferenceDate`: representa a data de referência.
- `ProviderId`: representa a referência ao provedor de dados.
- `ProviderName`: representa o nome do provedor.
- `BaseUrl`: representa o endereço base da integração.
- `ProviderStatus`: representa o estado do provedor.
- `InstrumentId`: representa a referência ao instrumento do contexto Catalog.
- `Price`: representa os preços de fechamento, abertura, máxima e mínima.
- `TradingVolume`: representa o volume negociado.
- `CollectedAt`: representa a data e hora da coleta.
- `BenchmarkIndexId`: representa a referência ao indexador do contexto Catalog.
- `IndexCode`: representa o código do indexador, copiado do Catalog.
- `RatePeriod`: representa o período da taxa (anual ou mensal).
- `RateValue`: representa o valor da taxa em percentual.

## 5.3. Agregados

### Agregado: DataProvider

**Descrição:**

Responsável pelo cadastro de uma fonte de dados de mercado.

**Entidade Raiz:**
- DataProvider

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `ProviderName`
- `BaseUrl`
- `ProviderStatus`

### Agregado: Quote

**Descrição:**

Responsável por manter uma cotação histórica. Existe uma cotação por instrumento, provedor e data.

**Entidade Raiz:**
- Quote

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `InstrumentId`
- `ProviderId`
- `ReferenceDate`
- `Price`
- `TradingVolume`
- `CollectedAt`

### Agregado: IndexRate

**Descrição:**

Responsável por manter uma taxa histórica de indexador, por provedor, data e período.

**Entidade Raiz:**
- IndexRate

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `BenchmarkIndexId`
- `IndexCode`
- `ProviderId`
- `ReferenceDate`
- `RatePeriod`
- `RateValue`
- `Percentage`
- `CollectedAt`

---

# 6. Contexto: Taxation

Responsável pelo gerenciamento das regras fiscais aplicáveis aos investimentos e pela apuração dos impostos relacionados às operações e aos rendimentos.

## 6.1. Entidades

### TaxRegime

**Descrição:**

Representa uma modalidade ou classificação tributária utilizada para organizar os tratamentos fiscais aplicáveis aos investimentos.

**Responsabilidades:**
- Organizar os tratamentos tributários.
- Identificar modalidades de tributação.
- Relacionar regimes às regras fiscais correspondentes.

### TaxRule

**Descrição:**

Representa uma regra de um regime tributário para um tipo de imposto.

**Responsabilidades:**
- Identificar o regime e o tipo de imposto a que a regra se aplica.
- Agrupar as versões da regra ao longo do tempo.

### TaxRuleVersion

**Descrição:**

Representa uma versão vigente de uma regra tributária, o que permite alterar alíquotas sem modificar o passado.

**Responsabilidades:**
- Definir alíquotas e bases de cálculo.
- Estabelecer faixas de prazo e condições de isenção.
- Controlar a vigência, sem sobreposição de períodos.

### TaxOperation

**Descrição:**

Representa uma operação tributável originada de uma movimentação, guardada como foto para o cálculo dos impostos.

**Responsabilidades:**
- Consolidar os dados da operação necessários à tributação.
- Registrar custo, lucro realizado e imposto retido.
- Permitir a anulação preservando o histórico.

### TaxAssessment

**Descrição:**

Representa o processo de determinação dos impostos devidos por um usuário em um período.

**Responsabilidades:**
- Consolidar informações das operações.
- Aplicar as regras tributárias.
- Calcular os impostos devidos.
- Registrar os resultados e o vencimento da apuração.

### TaxAssessmentItem

**Descrição:**

Representa o cálculo de uma operação dentro de uma apuração.

**Responsabilidades:**
- Registrar a regra e a alíquota aplicadas.
- Registrar compensação de prejuízo e imposto retido.
- Registrar o imposto final da operação.

## 6.2. Value-Objects

- `Money`: representa valores monetários.
- `Quantity`: representa a quantidade de um instrumento.
- `OperationDate`: representa a data da operação.
- `OwnerId`: representa o identificador do usuário, vindo do contexto Identity.
- `RegimeCode`: representa o código do regime tributário.
- `RegimeName`: representa o nome do regime.
- `RegimeStatus`: representa o estado do regime.
- `TaxRegimeId`: representa a referência ao regime tributário.
- `TaxType`: representa o tipo de imposto (imposto de renda ou imposto sobre operações financeiras).
- `CalculationBasis`: representa a base de cálculo (rendimento, lucro na venda ou valor do resgate).
- `TaxOperationType`: representa o tipo da operação (compra, venda, dividendo, JCP, rendimento de fundo, amortização, resgate, vencimento ou retenção).
- `TaxRate`: representa a alíquota.
- `HoldingPeriodRange`: representa o prazo mínimo e máximo de permanência, em dias.
- `MonthlyExemption`: representa o valor mensal isento de imposto.
- `ValidityPeriod`: representa o período de vigência.
- `SourceEventId`: representa o evento que originou a operação tributável.
- `MovementId`: representa a referência à movimentação do contexto Portfolio.
- `InstrumentId`: representa a referência ao instrumento do contexto Catalog.
- `TaxClassificationId`: representa a classificação tributária aplicada à operação.
- `GrossAmount`: representa o valor bruto da operação.
- `Fees`: representa as taxas da operação.
- `CostBasis`: representa o custo de aquisição.
- `RealizedProfit`: representa o lucro realizado.
- `WithheldTax`: representa o imposto retido.
- `VoidInfo`: representa a data e o motivo da anulação.
- `AssessmentType`: representa o tipo da apuração (mensal, come-cotas ou retenção).
- `AssessmentStatus`: representa o estado da apuração (rascunho, calculada ou confirmada).
- `TaxPeriod`: representa o período apurado, identificado pelo primeiro dia do mês.
- `TotalBasis`: representa a base de cálculo total da apuração.
- `TotalTax`: representa o imposto total da apuração.
- `DueDate`: representa o vencimento do pagamento do imposto.
- `TaxOperationId`: representa a referência à operação tributável.
- `TaxRuleVersionId`: representa a referência à versão da regra aplicada.
- `BasisAmount`: representa a base de cálculo de um item.
- `AppliedRate`: representa a alíquota efetivamente aplicada.
- `CalculatedTax`: representa o imposto calculado.
- `OffsetLoss`: representa o prejuízo compensado.
- `FinalTax`: representa o imposto final de um item.

## 6.3. Agregados

### Agregado: TaxRegime

**Descrição:**

Responsável por manter a identidade de uma modalidade tributária. Seu identificador é replicado no contexto Catalog como classificação tributária.

**Entidade Raiz:**
- TaxRegime

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `RegimeCode`
- `RegimeName`
- `RegimeStatus`

### Agregado: TaxRule

**Descrição:**

Responsável por manter uma regra tributária e suas versões, garantindo que os períodos de vigência não se sobreponham.

**Entidade Raiz:**
- TaxRule

**Entidades Internas:**
- TaxRuleVersion

**ValueObjects:**
- `TaxRegimeId`
- `TaxType`
- `CalculationBasis`
- `TaxOperationType`
- `TaxRate`
- `HoldingPeriodRange`
- `MonthlyExemption`
- `ValidityPeriod`
- `Money`

### Agregado: TaxOperation

**Descrição:**

Responsável por manter a foto de uma operação tributável. Existe uma operação por evento e por movimentação.

**Entidade Raiz:**
- TaxOperation

**Entidades Internas:**
- Nenhuma.

**ValueObjects:**
- `OwnerId`
- `SourceEventId`
- `MovementId`
- `InstrumentId`
- `TaxClassificationId`
- `TaxOperationType`
- `OperationDate`
- `Quantity`
- `GrossAmount`
- `Fees`
- `CostBasis`
- `RealizedProfit`
- `WithheldTax`
- `VoidInfo`
- `Money`

### Agregado: TaxAssessment

**Descrição:**

Responsável por consolidar o cálculo dos impostos de um usuário em um período. Existe uma apuração por usuário, tipo e período.

**Entidade Raiz:**
- TaxAssessment

**Entidades Internas:**
- TaxAssessmentItem

**ValueObjects:**
- `OwnerId`
- `AssessmentType`
- `AssessmentStatus`
- `TaxPeriod`
- `TotalBasis`
- `TotalTax`
- `DueDate`
- `TaxOperationId`
- `TaxRuleVersionId`
- `BasisAmount`
- `AppliedRate`
- `CalculatedTax`
- `OffsetLoss`
- `WithheldTax`
- `FinalTax`
- `Money`

---

# 7. Contexto: Obligation

Responsável pelo gerenciamento das obrigações financeiras do usuário, abrangendo valores a pagar e valores a receber. Controla os valores, prazos, parcelas e pagamentos ou recebimentos, além de emitir notificações sobre vencimentos e pendências.

## 7.1. Entidades

### FinancialObligation

**Descrição:**

Representa um compromisso financeiro assumido pelo usuário, seja uma dívida que ele precisa pagar ou um valor que tem direito a receber.

**Responsabilidades:**
- Registrar e gerenciar obrigações financeiras.
- Identificar as partes envolvidas, como credor e devedor.
- Definir o valor total da obrigação e seu saldo pendente.
- Gerenciar as condições financeiras, como taxas de juros, multas e descontos.
- Calcular a atualização dos valores conforme as condições estabelecidas.
- Acompanhar a situação da obrigação, como pendente, parcialmente quitada ou finalizada.

### Installment

**Descrição:**

Representa cada uma das partes em que uma obrigação financeira é dividida.

**Responsabilidades:**
- Registrar os valores devidos em cada período.
- Controlar o vencimento e o pagamento ou recebimento de cada parte.

## 7.2. Value-Objects

- `Money`: representa valores monetários.
- `InterestRate`: representa a taxa de juros aplicada à obrigação.
- `PaymentTerms`: representa as condições e regras de pagamento.
- `ObligationType`: representa o tipo da obrigação, indicando se é um valor a pagar ou a receber.
- `ObligationStatus`: representa o estado atual da obrigação.
- `DueDate`: representa a data de vencimento da parcela.
- `PaymentDate`: representa a data em que a parcela foi paga ou recebida.
- `InstallmentStatus`: representa o estado atual da parcela.

## 7.3. Agregados

### Agregado: FinancialObligation

**Descrição:**

Responsável por gerenciar os compromissos financeiros do usuário, controlando valores a pagar e a receber, suas condições financeiras, parcelas e respectivos pagamentos ou recebimentos.

**Entidade Raiz:**
- FinancialObligation

**Entidades Internas:**
- Installment

**ValueObjects:**
- `Money`
- `InterestRate`
- `PaymentTerms`
- `ObligationType`
- `ObligationStatus`
- `DueDate`
- `PaymentDate`
- `InstallmentStatus`