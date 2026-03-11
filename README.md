# CSTV

Aplicativo iOS em SwiftUI para listar partidas de Counter-Strike a partir da API da PandaScore, visualizar detalhes do confronto e consultar os elencos dos times.

## Como rodar o projeto

1. Clone este repositório.
2. Abra .xcodeproj no Xcode.
3. Configure a variável de ambiente da PandaScore:
   `Product > Scheme > Edit Scheme...`
   `Run > Arguments > Environment Variables`
4. Adicione a variável abaixo:

```text
Name: PANDASCORE_API_TOKEN
Value: SUA_CHAVE_DA_PANDASCORE
```

5. Certifique-se de que a variável está marcada como ativa.
6. Escolha um simulador com iOS 17+ e rode o app com `Cmd + R`.

Sem a variável `PANDASCORE_API_TOKEN`, as requisições à API falharão por falta de autenticação.

## Requisitos

- Xcode 16 ou superior
- iOS 17 ou superior
- Uma chave válida da PandaScore

## Arquitetura

Como o desafio pedia MVVM, a base da arquitetura foi construída seguindo esse modelo na camada de apresentação.

Além disso, o projeto também adota uma organização inspirada em Clean Architecture, separando responsabilidades em camadas de `Presentation`, `Domain` e `Data`, para manter o código mais modular, previsível e fácil de evoluir.

Também foram aplicados padrões complementares como:

- `Factory`, através do `AppContainer`, para centralizar a composição das dependências
- `Repository`, para isolar o acesso a dados e desacoplar regra de negócio da implementação remota

Essa escolha foi feita para deixar o projeto mais escalável, facilitando manutenção, testes e futuras extensões. Também auxilia na injeção de dependência e, na prática, simplifica a escrita de testes, já que componentes como repositórios e data sources podem ser substituídos por mocks e spies com baixo acoplamento.

### Diagrama da arquitetura

```mermaid
flowchart TD
    A["View (SwiftUI)"] --> B["ViewModel"]
    B --> C["UseCase"]
    C --> D["MatchesRepository (protocol)"]
    D --> E["MatchesRepositoryImpl"]
    E --> F["MatchesRemoteDataSource (protocol)"]
    F --> G["MatchesRemoteDataSourceImpl"]
    G --> H["PandaScore API"]
```

### Organização de pastas

```text
cstv/
├── App/
│   ├── CSTVApp.swift
│   ├── AppRootView.swift
│   └── AppContainer.swift
│
├── Core/
│   ├── Configuration/
│   ├── Decoding/
│   ├── Extensions/
│   ├── Network/
│   └── Utils/
│
├── Features/
│   └── Matches/
│       ├── Presentation/
│       │   ├── Components/
│       │   ├── States/
│       │   ├── ViewModels/
│       │   └── Views/
│       │
│       ├── Domain/
│       │   ├── Entities/
│       │   ├── Repositories/
│       │   └── UseCases/
│       │
│       └── Data/
│           ├── DataSources/
│           ├── Mappers/
│           ├── Models/
│           └── Repositories/
│
└── Resources/
    └── Fonts/
```

### Responsabilidade de cada camada

- `App`: ponto de entrada do aplicativo e composição das dependências
- `Core`: infraestrutura compartilhada, configuração, utilitários e rede
- `Presentation`: interface, componentes visuais, estado e ViewModels
- `Domain`: entidades, casos de uso e contratos da regra de negócio
- `Data`: integração com a API, mapeamento de modelos e implementações concretas
- `cstvTests`: testes unitários com mocks, spies e factories de suporte

Principais pontos da implementação:

- `MatchListViewModel` carrega partidas em andamento e futuras, faz merge sem duplicidade e controla paginação
- `MatchDetailsViewModel` busca os detalhes completos da partida selecionada
- `GetMatchesUseCase` normaliza, filtra e ordena partidas
- `MatchesRepositoryImpl` coordena a busca da partida e dos detalhes dos times
- Mappers convertem os modelos da API em entidades de domínio com fallbacks para dados ausentes

## Funcionalidades

- Lista principal de partidas
- Prioridade visual para partidas em andamento
- Pull-to-refresh
- Paginação incremental na lista com infinite scrolling
- Tela de detalhes com confronto e elenco dos times
- Tratamento de erro com retry
- Layout ajustado para telas maiores (Ipad) e landscape

## Regras Adicionais
- Fallback para imagens ausentes
- Prevenção de redirecionamento para a tela de detalhes em caso de jogo com times ainda não definidos
- Não exibição dos cards dos jogadores em caso de retorno com nickname e nome nulos
- Floating action button redirecionando para o topo da tela para auxiliar o comportamento do infinite scrolling

## Testes
Cobertura de testes:

- `GetMatchesUseCase`
- `MatchSummaryMapper`
- `MatchDetailsMapper`
- `MatchesRepositoryImpl`
- `MatchListViewModel`
- `MatchDetailsViewModel`
- `AppConfiguration`

Os testes ficam em cstvTests.

Para rodar no Xcode:

- `Product > Test`

## Decisões técnicas

- SwiftUI para construção da interface
- MVVM como base da camada de apresentação
- Organização em camadas inspirada em Clean Architecture
- Casos de uso para encapsular regra de negócio
- Repositório e data source remoto para isolar acesso à API
- Injeção de dependências via `AppContainer` com papel de factory
- Contratos por protocolo para facilitar substituição de implementações e testes com mocks

## Demonstração

### Splash Screen

![Captura 1 - iPad Pro 11-inch (M4)](./docs/images/Simulator%20Screenshot%20-%20iPad%20Pro%2011-inch%20%28M4%29%20-%202026-03-11%20at%2015.29.19.png)

O app inicia exibindo a Splash Screen nativa do iOS (com logo e background passadas na documentação) antes da aplicação redirecionar para a tela principal de listagem dos jogos

### Tela Padrão de Erro
![Captura 1 - iPhone 16e](./docs/images/Simulator%20Screenshot%20-%20iPhone%2016e%20-%202026-03-11%20at%2014.30.27.png)

Em caso de ocorrência de erro de comunicação com a API do Panda Score, tela customizada de fallback é exibida para o usuário

### Tela Listagem de Partidas

![iPhone 16e Tela Inicial Portrait](./docs/images/Simulator%20Screenshot%20-%20iPhone%2016e%20-%202026-03-11%20at%2015.25.19.png)

![iPhone 16e Tela Inicial Landscape](./docs/images/Simulator%20Screenshot%20-%20iPhone%2016e%20-%202026-03-11%20at%2015.25.24.png)

![iPad Pro 11-inch (M4) Tela Inicial Portrait](./docs/images/Simulator%20Screenshot%20-%20iPad%20Pro%2011-inch%20%28M4%29%20-%202026-03-11%20at%2015.43.22.png)

![iPad Pro 11-inch (M4) Tela Inicial Landscape](./docs/images/Simulator%20Screenshot%20-%20iPad%20Pro%2011-inch%20%28M4%29%20-%202026-03-11%20at%2015.43.26.png)

A tela de listagem exibe as partidas de Counter-Strike retornadas pela API da PandaScore. A ordenação prioriza sempre os jogos já iniciados no topo da tela, seguida pelas demais partidas. A tela também oferece suporte a pull-to-refresh e paginação com infinite scrolling.

Para melhorar a navegação em listas maiores, foi adicionado um floating action button que leva o usuário de volta ao topo da tela. Em termos de responsividade, os cards das partidas possuem largura máxima definida, evitando ocupar espaço excessivo em dispositivos como iPads e em navegação landscape.

Além disso, em partidas futuras cujos times ainda não foram definidos, a ação de toque e o redirecionamento para a tela de detalhes foram desabilitados, evitando a abertura de uma tela sem informações relevantes para exibição.

### Tela de Detalhes da Partida

![iPhone 16e](./docs/images/Simulator%20Screenshot%20-%20iPhone%2016e%20-%202026-03-11%20at%2015.26.10.png)

![Captura 5 - iPhone 16e](./docs/images/Simulator%20Screenshot%20-%20iPhone%2016e%20-%202026-03-11%20at%2015.26.16.png)

![Captura 5 - iPad Pro 11-inch (M4)](./docs/images/Simulator%20Screenshot%20-%20iPad%20Pro%2011-inch%20%28M4%29%20-%202026-03-11%20at%2016.10.44.png)

![Captura 6 - iPad Pro 11-inch (M4)](./docs/images/Simulator%20Screenshot%20-%20iPad%20Pro%2011-inch%20%28M4%29%20-%202026-03-11%20at%2016.10.47.png)

Nos cards de jogadores, entradas sem informações mínimas de identificação, como nickname e nome ausentes, não são exibidas. Além disso, as imagens possuem fallback para casos de ausência ou falha de carregamento, assim como um estado visual perceptível durante o loading e uma transição suave quando a imagem é carregada com sucesso. Esse mesmo comportamento também é aplicado na tela principal de listagem de partidas. 

A formatação de data segue o comportamento proposto no Figma: partidas em andamento exibem Agora, partidas do dia atual exibem Hoje, partidas dos demais dias da mesma semana mostram o nome do dia (Quinta, Sexta, etc.) e, para datas posteriores, o formato padrão passa a ser dd/MM.

A tela também define uma largura máxima para os cards de jogadores, garantindo um resultado mais equilibrado em landscape e em dispositivos com telas maiores, como iPads, mesmo quando utilizados em portrait. Como esses cards deixam de ficar colados às bordas da tela nesses contextos e passam a ocupar uma área centralizada, foi aplicado radius em ambos os lados para preservar a simetria visual e manter a consistência do layout.

## Dispositivos testados

O projeto foi validado nos seguintes simuladores/dispositivos durante o desenvolvimento:

- iPhone 11 (17.5 e 18.3)
- iPhone 16e (18.3)
- iPhone 17 Pro Max (26.0)
- iPad Pro 11-inch (17.5 e 18.3)

## Melhorias futuras

- Ampliação da cobertura de testes, incluindo fluxos de UI e testes end-to-end
- Refinos adicionais de UX para estados de erro, loading e empty state

## Contato

Caso seja necessário, fico à disposição para esclarecer decisões de implementação, arquitetura ou detalhes do projeto.

- Email: fd03.05@gmail.com
- LinkedIn: https://www.linkedin.com/in/diasneto-fernando/






