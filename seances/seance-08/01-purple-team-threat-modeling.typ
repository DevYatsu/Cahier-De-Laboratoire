// Purple team - threat modeling d'une infrastructure conteneurisée (devoir individuel).
#import "/template.typ": *

== Purple team : threat modeling d'une infrastructure conteneurisée

#encadre("Objectifs")[
  - Auditer l'architecture d'une application métier interne (CI/CD, VM Docker
    Compose, supervision, cluster SQL) en raisonnant comme un attaquant, pour
    proposer des défenses.
  - Identifier le maximum de risques, visibles sur le schéma ou implicites
    (formulés en question au client), et relever ce qui est bien fait.
  - Prioriser avec une matrice probabilité × impact, puis retenir cinq risques
    selon la réduction de risque rapportée à l'effort.
  - Proposer pour ces cinq risques des mesures vérifiables, avec leur risque
    résiduel.
  - Confronter trois constats à CVSS 4.0 et en nommer les limites.
]

=== Métiers pertinents

- *Auditeur / pentester (purple team) :* mène la revue d'architecture, rédige
  les constats et leurs scénarios, et les défend devant le client.
- *Architecte sécurité :* modélise les menaces dès la conception (frontières de
  confiance, segmentation, secrets) et choisit les mesures.
- *RSSI / risk manager :* arbitre les priorités avec la matrice
  probabilité × impact et accepte les risques résiduels.
- *Ingénieur DevSecOps / SRE :* applique les remédiations (branches protégées,
  conteneurs non-root, gestion des secrets) et prouve qu'elles sont en place.
- *Analyste SOC / ingénieur de détection :* relie les scénarios aux techniques
  MITRE ATT&CK pour écrire des détections.
- *DPO :* suit les risques sur les données personnelles (LINDDUN).

=== Déroulement

- Consigne : travail individuel, un PDF au format d'un rapport d'audit (synthèse,
  périmètre et méthode, tableau des constats, fiches), à rendre le 4.12.2026 à
  8 h 30, plus le cahier de laboratoire.
- Contexte : une application interne qui traite des données personnelles ;
  GitLab → Nexus → IBM DevOps Deploy → agent sur une VM ; un seul
  `docker compose` pour l'application et la supervision ; nginx, WAF, Reverse
  proxy / IAM ; cluster SQL géré par une autre équipe.
- Méthode : les quatre questions du Threat Modeling Manifesto, STRIDE sur chaque
  composant et chaque flèche, LINDDUN pour les données personnelles,
  ATT&CK pour rendre les scénarios réalistes. Frontières de confiance
  examinées : Internet → WAF, Reverse proxy / IAM → Load balancer, WAF → nginx,
  chaîne CI/CD → VM, Application → WAF, VM → Cluster SQL.
- Analyse sur le schéma seulement, sans test technique : un risque implicite est
  une question au client, et sa gravité suppose une mauvaise réponse.
- 14 constats (C1 à C14), dont 12 avec une question au client. Gravité : 8
  élevées, 6 moyennes, aucune critique. Règle écrite dans le rapport : élevée ×
  élevé = critique ; moyenne × élevé ou élevée × moyen = élevée ; etc.
- Constat le plus marquant (C2) : la supervision passe par le même nginx que
  l'Application, et la liste blanche IP de l'équipe IT contourne le
  Reverse proxy / IAM. Un `Host` forgé suffirait à atteindre l'Application sans
  authentification.
- Autres constats clés : pas de MFA garanti (C1), self-merge possible vers la
  production (C4), images sans signature (C5), secrets non protégés (C7),
  conteneurs en root et réseau unique (C8), VM unique donc SPOF (C9).
- Bien fait (6 éléments) : authentification centralisée, WAF sur les flux
  sortants, Nexus comme point d'entrée unique des images, séparation merge /
  déploiement, supervision non ouverte à tout Internet, cluster SQL hors de la
  VM.
- Top 5 retenu : C2, C4, C1, C8, C7. Les trois premiers sont de simples
  réglages (nginx, GitLab, IAM), d'où leur rang.
- CVSS 4.0 sur C2 (9.1, critique), C4 (9.4, critique) et C9 (8.7, élevée). Le
  désaccord porte sur C2 : CVSS dit critique, ma matrice dit élevée, car la
  faille n'existe que si nginx et l'Application sont tous deux mal configurés.
  Limite de CVSS : C9 (panne de la VM unique) n'a ni vecteur ni attaquant.
- Corrections après relecture : C8 passé de « visible » à « implicite » (le
  schéma ne montre ni socket Docker monté, ni conteneurs en root) ; question au
  client et risque si la réponse est non ajoutés aux fiches ; en-têtes de
  colonnes qui débordaient ; commentaires de remédiation et de CVSS raccourcis.
- Choix de mise en forme : cinq fiches détaillées pour les constats
  prioritaires, les neuf autres restent dans le tableau.

=== Usage de l'IA

- *Outil :* Claude Code (CLI), modèle Claude Sonnet 5.5 (`claude-sonnet-5-5`),
  le 3.12.2026.
- *Prompts, tels quels :*
  + Vérification de la structure : « verifie bien quon respecte les consignes
    indiquees dans le devoir […] dans notre rendu ».
  + Reformulation : « fais des commentaires plus courts pour le tableau du CVSS
    en pratique » ; « rends la partie desaccord et limite plus courtes et plus
    faciles a lire a la fin ».
  + Réflexion : « challenge mon constat c2 avec nginx qui contourne le reverse
    proxy iam, ya quel scenario dattaque que jai oublie et quelle hypothese sur
    le schema est la plus fragile » ; « jai mis c9 la vm unique en moyenne mais
    je suis pas sur, donne moi des arguments pour mettre en elevee et ca change
    quoi si le client a un rto de 4h ».
- *Ce pour quoi je l'ai utilisée :*
  - *Reformuler* proprement, avec des termes techniques, ce que l'énoncé
    demande, après avoir formulé moi-même les constats.
  - *Vérifier la structure* du rapport contre l'énoncé : sections, colonnes,
    fiches, cinq priorités, CVSS.
  - Et principalement *Réfléchir* à des sujets concrets du schéma et ouvrir des perspectives sur
    ma propre analyse.
- *Décisions :*
  - *Corrigé, C8 :* l'IA a signalé que le socket Docker monté et les conteneurs
    en root ne sont pas sur le schéma ; C8 passe de « visible » à « implicite ».
  - *Corrigé, fiches :* question au client et risque ajoutés, comme dans
    l'exemple de rendu.
  - *Corrigé, mise en forme :* en-têtes de colonnes qui débordaient.
  - *Gardé, fiches :* cinq fiches détaillées, les neuf autres constats restent
    dans le tableau, malgré la remarque de l'IA.

=== Résultats

Rapport d'audit rendu en PDF (`pratique/3275-1-conception-et-operation-de-la-securite/06_Prevention/rendu/rendu-purple-team.pdf`, 7 pages). Mesures retenues pour les cinq priorités :

#table(
  columns: (auto, 4.6cm, 1fr, auto),
  align: (center, left, left, left),
  table.header([*Rang*], [*Constat*], [*Mesure principale*], [*Effort*]),
  [1], [C2, contournement du Reverse proxy / IAM], [nginx refuse tout `Host` inconnu ; l'Application valide un jeton signé], [faible],
  [2], [C4, self-merge vers la production], [`main` protégée, approbation par un autre utilisateur, MFA], [faible],
  [3], [C1, MFA absent], [MFA obligatoire (FIDO2) dans l'IAM], [faible],
  [4], [C8, conteneurs en root], [aucun conteneur privilégié, `USER` non-root, réseaux séparés], [moyen],
  [5], [C7, secrets non protégés], [Vault, rotation immédiate, détection de secrets], [moyen],
)

=== Interprétation des résultats

- *Standards :* la matrice probabilité × impact relève de l'analyse de risques
  d'ISO/IEC 27005 et d'ISO 27001. Les techniques ATT&CK citées servent ensuite à
  écrire des détections.
- *Amélioration continue :* les vérifications du rapport permettent de contrôler
  les mesures, puis de refaire l'analyse à chaque nouvelle version.
- *Apprentissage :* un risque implicite reste une question tant qu'il n'est
  pas vérifié. CVSS ne remplace pas le jugement sur un défaut d'architecture.
