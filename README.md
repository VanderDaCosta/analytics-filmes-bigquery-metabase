# Analytics de Filmes: do Cloud Storage ao dashboard

Pipeline de dados construído para estudo, com o dataset MovieLens Beliefs. Os arquivos CSV vão para o Google Cloud Storage, são tratados com SQL no BigQuery e aparecem em um dashboard no Metabase, executado localmente em Docker.

![Filmes mais avaliados e atividade dos usuários](imagens/Dashboard%20part%201.png)
![Gêneros, dispersão e top 10](imagens/Dashboard%20part%202.png)
![Heatmap de avaliações](imagens/Dashboard%20part%203.png)

## Arquitetura

```
CSVs (MovieLens)
  -> Cloud Storage (bronze)
  -> BigQuery netflix_raw (tabelas externas, tudo como STRING)
  -> BigQuery netflix_analytical (dimensão, fato e views)
  -> Metabase (Docker, porta 3000)
```

Os datasets e o projeto usam o nome "netflix" como apelido do exercício. Os dados são do MovieLens, sem relação com a Netflix.

## Tecnologias

Google Cloud Storage, BigQuery, SQL, IAM (Service Account), Docker e Metabase.

## Estrutura do repositório

| Arquivo | Conteúdo |
|---|---|
| `01_external_tables_raw.sql` | 6 tabelas externas sobre os CSVs do bucket |
| `02_analytical_models.sql` | `dim_movies` e `fact_ratings` |
| `03_viewer.sql` | 6 views para o dashboard |
| `imagens/` | capturas do dashboard |

## Dados

O [MovieLens Beliefs Dataset](https://grouplens.org/datasets/movielens/ml_belief_2024/), do GroupLens, reúne avaliações, recomendações e a nota que usuários esperavam dar a filmes ainda não vistos, coletada entre março de 2023 e maio de 2024. Os usuários são identificados apenas por um número. Os CSVs somam cerca de 500 MB e não estão no repositório.

| Arquivo | Conteúdo | Chaves |
|---|---|---|
| `movies.csv` | título e gêneros (separados por `\|`) | movieId |
| `user_rating_history.csv` | notas de 0,5 a 5,0 | userId, movieId |
| `ratings_for_additional_users.csv` | notas de um grupo adicional de usuários | userId, movieId |
| `belief_data.csv` | nota esperada, grau de certeza e se o filme foi visto | userId, movieId |
| `movie_elicitation_set.csv` | filmes sorteados para as perguntas | movieId |
| `user_recommendation_history.csv` | filmes recomendados e nota prevista | userId, movieId |

## Modelagem

Usei modelagem dimensional: a dimensão descreve o filme e a fato registra cada avaliação.

`dim_movies` converte o identificador para número e extrai o ano de lançamento do título com expressão regular.

`fact_ratings` une os dois arquivos de notas com `UNION ALL`, converte os tipos com `SAFE_CAST`, aceita data com ou sem fuso horário e descarta linhas sem usuário, filme ou data e notas fora de 0,5 a 5. A coluna `src` guarda a origem de cada linha.

| View | O que responde |
|---|---|
| `vw_user_activity` | quanto e quando cada usuário avaliou |
| `vw_movies_kpis` | volume, média e desvio padrão por filme |
| `vw_top_movies` | 10 filmes com melhor média, com pelo menos 20 avaliações |
| `vw_genre_performance` | volume e média por gênero |
| `vw_ratings_heatmap` | avaliações por mês e ano |
| `vw_scatter_popularity_vs_quality` | popularidade contra qualidade, filmes com 50 avaliações ou mais |

## Dashboard

O dashboard cobre a evolução das avaliações por mês (heatmap), o ranking dos filmes, os filmes mais avaliados, a popularidade dos gêneros, a atividade dos usuários e a relação entre popularidade e qualidade (dispersão).

No heatmap, cores mais fortes indicam meses com mais avaliações. No gráfico de dispersão, o canto superior direito reúne o que é muito avaliado e bem avaliado, e o superior esquerdo o que tem boa nota e pouco público.

O top 10 exige só 20 avaliações, por isso títulos com pouco público aparecem ao lado de clássicos. Um mínimo maior mudaria o ranking.

## Limitações

`fact_ratings` mantém todas as notas registradas, inclusive mais de uma do mesmo usuário para o mesmo filme. Por isso, na atividade dos usuários, o total de avaliações pode ser bem maior que o número de filmes distintos.

## Como reproduzir

1. Crie um projeto no Google Cloud e um bucket. Envie os CSVs para a pasta `bronze/`.
2. No BigQuery, crie os datasets `netflix_raw` e `netflix_analytical`.
3. Troque nos scripts o ID do projeto (`netflix-pipeline-vander`) e o nome do bucket (`vander-netflix-data-video`) pelos seus.
4. Execute os três arquivos SQL na ordem.
5. Crie uma Service Account com os papéis BigQuery Data Viewer, BigQuery Job User e BigQuery Metadata Viewer e gere a chave JSON.
6. Suba o Metabase:

```bash
docker run -d -p 3000:3000 --name metabase metabase/metabase
```

7. Aguarde a inicialização (acompanhe com `docker logs metabase`), abra `http://localhost:3000`, conecte o BigQuery com a chave JSON e monte as perguntas e o dashboard.

A chave JSON dá acesso ao projeto e nunca deve ser enviada ao repositório. Para pausar o Metabase use `docker stop metabase`. O comando `docker rm metabase` apaga o container e, sem volume configurado, também o dashboard.

## Dificuldades e aprendizados

Google Cloud e Metabase eram ferramentas totalmente novas para mim, então boa parte do trabalho foi entender onde cada coisa fica e como as peças se conectam.

A criação da chave JSON estava bloqueada pela política `iam.disableServiceAccountKeyCreation`. Resolvi sobrepondo a política nas configurações do GCP para este projeto de estudo. Em um ambiente de trabalho, o correto é manter o bloqueio e usar outra forma de autenticação ou pedir a liberação a quem administra a nuvem.

No Metabase, a formatação condicional do heatmap não aparecia na tabela dinâmica. Ela só foi liberada depois que coloquei a métrica no campo de valores (Measures).

Depois de montar o dashboard, notei médias negativas na atividade dos usuários. Os arquivos de notas trazem o valor -1 onde não há nota (mais de 700 mil linhas). Ele passava pelo tratamento e gerava médias negativas por usuário. Corrigi filtrando apenas notas de 0,5 a 5 na `fact_ratings`.

O gráfico de popularidade por gênero também contava combinações como `Crime|Drama` como se fossem um gênero só. Passei a usar a view `vw_genre_performance`, que separa cada gênero.

## Créditos

Projeto guiado pelo vídeo [Engenharia de Dados na Prática: Criando um Analytics de Filmes do Zero](https://youtu.be/38FhOVq3tI0), com material de apoio de vbluuiza. Material complementar do curso:

- [Requisitos, GCP, Docker, Metabase, modelagem e dataset](https://docs.google.com/document/d/1FB2CuPPU3fvO7WqRLjbX0qAqOb0E92rvmnUj5gzcR3I)

Dados: GroupLens Research, uso não comercial. Citação: Guy Aridor, Duarte Goncalves, Ruoyan Kong, Daniel Culver e Joseph A. Konstan. 2024. *The MovieLens Beliefs Dataset: Collecting Pre-Choice Data for Online Recommender Systems*. O GroupLens e as universidades envolvidas não endossam este projeto.
