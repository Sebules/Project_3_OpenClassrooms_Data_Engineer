# DataImmo — POC de base de données immobilières

> Documentation rédigée à partir du notebook `ulesie_sebastien_3_notebook_052026.ipynb` et de la présentation `ulesie_sebastien_1_presentation_052026.pptx`.

## Français

### Présentation

DataImmo est un projet de preuve de faisabilité (POC) réalisé pour Laplace Immo, un réseau d’agences immobilières. L’objectif est de structurer des données de transactions pour suivre les prix au mètre carré, comparer les territoires et répondre à des questions métier avec des requêtes reproductibles. Le périmètre étudié porte principalement sur les ventes du premier semestre 2020.

Le projet construit une base relationnelle PostgreSQL normalisée, charge des données immobilières et territoriales, puis exploite cette base avec 12 analyses SQL. Des cartes interactives exploratoires sont également produites à partir des coordonnées des communes.

### Données

Trois fichiers Excel constituent les sources décrites dans les documents :

| Source | Taille décrite | Contenu |
| --- | ---: | --- |
| `donnees_communes.xlsx` | 34 991 lignes, 9 colonnes | Codes administratifs, noms des communes et population municipale, comptée à part et totale. |
| `fr-esr-referentiel-geographique.xlsx` | 38 916 lignes, 37 colonnes | Référentiel des régions, départements et communes, avec coordonnées géographiques et autres attributs territoriaux. |
| `Valeurs-foncières.xlsx` | 34 169 lignes, 46 colonnes | Mutations immobilières : date, valeur foncière, adresse, type de bien, surface et nombre de pièces, entre autres. |

Le notebook examine les fichiers, écarte les colonnes entièrement nulles des valeurs foncières, identifie les colonnes redondantes et sélectionne les attributs nécessaires aux analyses. La présentation précise que les données personnelles (par exemple les noms) ne sont pas conservées, que les éléments géographiques sont séparés en latitude et longitude, et que la modélisation évite les dépendances transitives.

### Modèle et méthode

Les données préparées alimentent huit tables PostgreSQL : `region`, `departement`, `commune`, `geolocalisation`, `population`, `bien`, `vente` et `bien_vente`. La dernière est une table de liaison entre biens et ventes. Les clés primaires et étrangères relient les niveaux territoriaux, les biens, les ventes, la population et la géolocalisation. Le schéma utilise des contraintes d’intégrité référentielle avec `NO ACTION` pour les suppressions et mises à jour concernées.

Le processus documenté est le suivant :

1. Examiner les trois sources et sélectionner les champs utiles aux questions métier.
2. Définir le schéma relationnel, puis créer les tables dans PostgreSQL à partir du script SQL généré avec SQL Power Architect.
3. Préparer les fichiers CSV et les importer dans PostgreSQL. La présentation recommande un encodage UTF-8, l’import avec en-tête et le contrôle des chargements par `SELECT` et `COUNT(*)`.
4. Interroger les tables avec SQL (jointures, agrégations, filtres temporels et classements), puis consulter les résultats dans le notebook.
5. Pour les cartes, utiliser PostGIS pour créer des géométries ponctuelles à partir des coordonnées et Folium pour produire des cartes HTML interactives.

Il ne s’agit pas d’un projet d’apprentissage automatique : aucun modèle prédictif n’est entraîné et aucune métrique de performance de modèle (telle que précision ou RMSE) n’est rapportée. Les résultats sont des agrégats et classements SQL.

### Résultats clés consignés

Les valeurs ci-dessous sont reprises des sorties exécutées du notebook ou des résultats explicitement indiqués dans la présentation. Elles décrivent les données de ce POC, pas une estimation du marché actuel.

- **Chargement de la base :** 19 régions, 109 départements, 3 125 communes, 38 916 lignes de géolocalisation, 34 991 lignes de population, 34 169 biens, 34 169 ventes et 34 169 associations bien-vente.
- **Appartements vendus entre janvier et juin 2020 :** 31 378.
- **Ventes d’appartements par région au premier semestre :** Île-de-France 13 995 ; Provence-Alpes-Côte d’Azur 3 649 ; Auvergne-Rhône-Alpes 3 253.
- **Ventes d’appartements par nombre de pièces :** 2 pièces, 9 783 (31,178 %) ; 3 pièces, 8 966 (28,574 %). Ces deux catégories réunissent ainsi la majorité des ventes du résultat présenté.
- **Départements aux prix moyens au mètre carré les plus élevés dans la requête :** Paris 12 052,82 €/m² ; Hauts-de-Seine 7 219,39 €/m² ; Val-de-Marne 5 343,28 €/m². Le calcul SQL est `AVG(valeur / surface_carrez)`.
- **Maisons en Île-de-France :** 3 745,09 €/m² en moyenne selon la requête du notebook.
- **Ventes par trimestre :** 16 776 au T1 et 17 393 au T2 2020, soit une hausse calculée de 3,678 %.
- **Prix moyen au mètre carré selon le nombre de pièces :** le notebook calcule 4 870,06 €/m² pour les appartements de 2 pièces et 4 243,71 €/m² pour ceux de 3 pièces, soit un écart de 14,759 % en faveur des 2 pièces.
- **Appartements de plus de 4 pièces :** classement régional en prix moyen au mètre carré, avec l’Île-de-France en tête à 8 770,44 €/m², suivie de La Réunion à 3 641,81 €/m² et de Provence-Alpes-Côte d’Azur à 3 587,65 €/m².

Les autres requêtes portent sur les biens les plus chers, les communes ayant au moins 50 ventes au T1, les communes les mieux classées par valeur moyenne dans cinq départements (06, 13, 33, 59 et 69), et les transactions pour 1 000 habitants dans les communes de plus de 10 000 habitants. Les deux documents proposent également des cartes exploratoires ; le notebook enregistre notamment les fichiers HTML `le_top_3_des_communes_des_departements_6_13_33_59_et_69.html` et `appartements_vendus_au_S1_2020.html`.

### Conclusion et limites

Le POC montre qu’il est possible de relier des données de mutations à des référentiels territoriaux dans une base PostgreSQL normalisée, puis de répondre à un ensemble varié de questions métier avec SQL. Les sorties illustrent notamment la concentration des ventes d’appartements en Île-de-France, la répartition des ventes par taille de logement et les écarts territoriaux de prix.

Les conclusions restent celles d’un exercice exploratoire limité aux données et traitements fournis. Les sources, les fichiers CSV préparés et la base PostgreSQL doivent être disponibles pour reproduire les sorties ; le notebook ne télécharge pas ni ne prépare automatiquement tous les fichiers. Certaines décisions de calcul méritent une validation métier : par exemple, le prix au mètre carré est calculé à partir de `surface_carrez`, et le notebook signale lui-même que la demande sur les départements les plus chers était ambiguë (prix moyen ou maximum). Les classements de valeurs brutes peuvent aussi être sensibles à des valeurs atypiques ou à des surfaces incohérentes. Enfin, toutes les communes du référentiel n’ont pas de coordonnées : 36 745 coordonnées sur 38 916 lignes de géolocalisation sont renseignées dans le chargement observé. Les cartes dépendent donc des coordonnées disponibles.

### Technologies

Python, Jupyter Notebook, pandas, NumPy, GeoPandas, SQLAlchemy, python-dotenv, PostgreSQL, SQL, SQL Power Architect, PostGIS, Folium et Branca. Les imports correspondants figurent dans le notebook ; l’usage de PostGIS est nécessaire aux étapes cartographiques.

### Exécution

Le dépôt du projet indiqué dans le notebook est [`Sebules/Project_3_OpenClassrooms_Data_Engineer`](https://github.com/Sebules/Project_3_OpenClassrooms_Data_Engineer). Il contient les scripts et données complémentaires mentionnés par le notebook ; ce README ne les remplace pas.

1. Récupérer le dépôt et ouvrir le notebook dans Jupyter avec Python et les bibliothèques utilisées (`pandas`, `numpy`, `geopandas`, `sqlalchemy`, `python-dotenv`, `folium`, `branca`, ainsi que le pilote PostgreSQL adapté).
2. Installer et démarrer PostgreSQL, créer la base `DataImmo`, puis créer les huit tables à partir du script SQL du projet. Pour les cartes, activer également PostGIS.
3. Préparer localement les CSV du dossier `Donnees-immo` et les importer dans les tables. Les fichiers doivent correspondre aux colonnes et aux types du schéma ; vérifier les nombres de lignes avec `SELECT COUNT(*)`.
4. Configurer les identifiants de connexion localement. Le notebook contient un chemin `.env` propre à un poste Windows et utilise une connexion locale `localhost:5432` ; adapter ce chemin et la configuration à votre environnement. Ne pas enregistrer ni partager le mot de passe dans le notebook ou dans Git.
5. Exécuter les cellules dans l’ordre. Les cellules de requêtes SQL supposent que la base est créée et alimentée. Les cellules cartographiques nécessitent PostGIS et les données de géolocalisation.

## English

### Project overview

DataImmo is a proof of concept (POC) for Laplace Immo, a real-estate agency network. Its goal is to structure property transaction data so teams can track prices per square metre, compare areas, and answer business questions with repeatable queries. The analysis focuses mainly on transactions from the first half of 2020.

The project builds a normalized PostgreSQL relational database, loads property and geographic data, and uses 12 SQL analyses. It also explores interactive maps built from commune coordinates.

### Data

The three source workbooks described in the project are:

| Source | Reported size | Contents |
| --- | ---: | --- |
| `donnees_communes.xlsx` | 34,991 rows, 9 columns | Administrative codes, commune names, municipal and total population. |
| `fr-esr-referentiel-geographique.xlsx` | 38,916 rows, 37 columns | Region, department and commune reference data, coordinates, and other territorial attributes. |
| `Valeurs-foncières.xlsx` | 34,169 rows, 46 columns | Property mutations: dates, declared values, addresses, property types, areas and room counts, among other fields. |

The notebook inspects the source files, drops entirely null columns from the land-value data, identifies redundant fields, and selects attributes needed for the analyses. The presentation says personal data (such as names) is excluded, geographic coordinates are split into latitude and longitude, and the design avoids transitive dependencies.

### Data model and workflow

The prepared data is stored in eight PostgreSQL tables: `region`, `departement`, `commune`, `geolocalisation`, `population`, `bien`, `vente`, and `bien_vente`. The final table links properties to sales. Primary and foreign keys connect the territorial hierarchy, properties, sales, population, and geolocation. The schema uses referential-integrity constraints with `NO ACTION` for the relevant deletes and updates.

The documented workflow is to inspect the source files and select useful fields; design the relational schema and create it in PostgreSQL using SQL generated with SQL Power Architect; prepare CSV files and import them; validate table contents and row counts; run SQL joins, aggregates, date filters, and rankings; and use PostGIS plus Folium for exploratory interactive maps.

This is not a machine-learning project. It trains no predictive model and reports no model-performance metrics such as accuracy or RMSE. The results are SQL aggregates and rankings.

### Recorded results

The figures below are taken from executed notebook outputs or results explicitly stated in the presentation. They describe this POC dataset, not today's market.

- **Loaded database:** 19 regions, 109 departments, 3,125 communes, 38,916 geolocation rows, 34,991 population rows, 34,169 properties, 34,169 sales, and 34,169 property-sale links.
- **Apartments sold from January through June 2020:** 31,378.
- **Apartment sales by region in the first half:** Île-de-France 13,995; Provence-Alpes-Côte d’Azur 3,649; Auvergne-Rhône-Alpes 3,253.
- **Apartment sales by room count:** 2-room units, 9,783 (31.178%); 3-room units, 8,966 (28.574%). Together, these account for the majority in the reported result.
- **Highest departmental mean prices per square metre in the query:** Paris €12,052.82/m²; Hauts-de-Seine €7,219.39/m²; Val-de-Marne €5,343.28/m². The SQL calculation is `AVG(valeur / surface_carrez)`.
- **Houses in Île-de-France:** mean €3,745.09/m² in the notebook query.
- **Quarterly sales:** 16,776 in Q1 and 17,393 in Q2 2020, a calculated increase of 3.678%.
- **Mean price per square metre by apartment size:** the notebook calculates €4,870.06/m² for 2-room apartments and €4,243.71/m² for 3-room apartments, a 14.759% difference in favour of 2-room units.
- **Apartments with more than 4 rooms:** regional ranking by mean price per square metre, led by Île-de-France at €8,770.44/m², followed by Réunion at €3,641.81/m² and Provence-Alpes-Côte d’Azur at €3,587.65/m².

The other queries cover the most expensive properties, communes with at least 50 Q1 sales, average-value leaders in five departments (06, 13, 33, 59 and 69), and transactions per 1,000 residents in communes with more than 10,000 residents. The documents also show exploratory maps; the notebook saves, among others, `le_top_3_des_communes_des_departements_6_13_33_59_et_69.html` and `appartements_vendus_au_S1_2020.html`.

### Conclusion and limitations

The POC demonstrates that property transaction data can be linked to territorial reference data in a normalized PostgreSQL database and queried for a range of business questions. The outputs illustrate the concentration of apartment sales in Île-de-France, the distribution of sales by property size, and geographic differences in prices.

These are exploratory findings limited to the supplied data and processing choices. Reproducing the results requires the source files, prepared CSVs, and PostgreSQL database; the notebook does not download or prepare every input automatically. Some calculation choices need business validation: for example, price per square metre is based on `surface_carrez`, and the notebook itself notes that the question about the most expensive departments was ambiguous (mean or maximum price). Rankings of raw transaction values may also be affected by outliers or inconsistent area figures. Not all communes have coordinates: 36,745 of the 38,916 geolocation rows are populated in the observed load, so maps depend on coordinate availability.

### Technologies

Python, Jupyter Notebook, pandas, NumPy, GeoPandas, SQLAlchemy, python-dotenv, PostgreSQL, SQL, SQL Power Architect, PostGIS, Folium, and Branca. The corresponding imports appear in the notebook; the mapping steps require PostGIS.

### Running the project

The repository referenced in the notebook is [`Sebules/Project_3_OpenClassrooms_Data_Engineer`](https://github.com/Sebules/Project_3_OpenClassrooms_Data_Engineer). It contains the scripts and additional data files referenced by the notebook; this README does not replace them.

1. Clone the repository and open the notebook in Jupyter with Python and the libraries used (`pandas`, `numpy`, `geopandas`, `sqlalchemy`, `python-dotenv`, `folium`, `branca`, and a suitable PostgreSQL driver).
2. Install and start PostgreSQL, create the `DataImmo` database, then create the eight tables using the project's SQL script. Enable PostGIS as well if you want to run the mapping cells.
3. Prepare the CSV files in `Donnees-immo` locally and import them into the tables. Ensure the files match the schema's columns and types; verify row counts with `SELECT COUNT(*)`.
4. Configure database credentials locally. The notebook contains a `.env` path specific to a Windows machine and connects to `localhost:5432`; update the path and connection settings for your environment. Do not commit or share the password in the notebook or in Git.
5. Run the notebook cells in order. The SQL query cells assume that the database has already been created and populated. Mapping cells additionally require PostGIS and geolocation data.
