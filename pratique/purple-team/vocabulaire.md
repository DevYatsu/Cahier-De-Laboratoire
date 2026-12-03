# Vocabulaire - Threat modeling

## Sigles et abréviations

| Sigle | Nom complet | En bref |
|---|---|---|
| **ADR** | Architecture Decision Record | Fiche qui consigne une décision d'architecture : contexte, choix envisagés, choix retenu et raisons, choix écartés |
| **ATT&CK** (MITRE) | Adversarial Tactics, Techniques, and Common Knowledge | Catalogue public, tenu par l'organisme MITRE, des tactiques et techniques réellement observées chez les attaquants |
| **CIA** | Confidentiality, Integrity, Availability | Confidentialité, intégrité, disponibilité : les trois propriétés de sécurité d'une information |
| **CI** | Continuous Integration | Intégration continue : chaque modification du code est construite et testée automatiquement |
| **CI/CD** | Continuous Integration / Continuous Deployment | Intégration et déploiement continus : la chaîne automatisée qui va du code à la production |
| **CISA** | Cybersecurity and Infrastructure Security Agency | Agence américaine de cybersécurité ; tient le catalogue KEV |
| **CVE** | Common Vulnerabilities and Exposures | Identifiant public d'une vulnérabilité connue dans un logiciel (ex. CVE-2021-44228) |
| **CVSS** | Common Vulnerability Scoring System | Score de gravité technique d'une vulnérabilité, de 0 à 10 (version 4.0), calculé à partir d'un vecteur de critères |
| **DREAD** | Damage, Reproducibility, Exploitability, Affected users, Discoverability | Ancienne méthode Microsoft de notation des menaces, abandonnée car trop subjective ; citée seulement dans les notes orateur |
| **EPSS** | Exploit Prediction Scoring System | Probabilité qu'une CVE soit exploitée dans les 30 prochains jours, estimée à partir de données observées |
| **FIRST** | Forum of Incident Response and Security Teams | Association internationale des équipes de réponse aux incidents ; publie CVSS et EPSS |
| **HTTP** | Hypertext Transfer Protocol | Protocole du web |
| **HTTPS** | HTTP Secure | HTTP chiffré par TLS |
| **IAM** | Identity and Access Management | Gestion des identités et des droits d'accès |
| **IP** | Internet Protocol | Protocole de base d'Internet ; « une IP » = une adresse IP |
| **IT** | Information Technology | Informatique ; *l'équipe IT* = l'équipe d'exploitation |
| **JDBC** | Java Database Connectivity | Interface par laquelle une application Java se connecte à une base de données |
| **KEV** | Known Exploited Vulnerabilities | Catalogue de la CISA des vulnérabilités dont l'exploitation réelle est avérée |
| **LINDDUN** | Linking, Identifying, Non-repudiation, Detecting, Data disclosure, Unawareness, Non-compliance | Méthode de threat modeling dédiée à la vie privée, équivalent de STRIDE pour les données personnelles |
| **MFA** | Multi-Factor Authentication | Authentification multifacteur : mot de passe + un second facteur (application, clé physique…) |
| **MR** | Merge Request | Demande de fusion d'une branche dans GitLab, relue avant d'être acceptée |
| **OIDC** | OpenID Connect | Protocole d'authentification fédérée : une application délègue la connexion à l'IAM |
| **PASTA** | Process for Attack Simulation and Threat Analysis | Méthode de threat modeling en sept étapes, des objectifs métier à la simulation d'attaques |
| **SAML** | Security Assertion Markup Language | Autre protocole d'authentification fédérée, plus ancien, répandu en entreprise |
| **SAST** | Static Application Security Testing | Analyse statique de sécurité : recherche de failles dans le code source, sans l'exécuter |
| **SIEM** | Security Information and Event Management | Gestion des informations et des événements de sécurité : collecte, corrélation et analyse des logs orientées sécurité |
| **SPOF** | Single Point Of Failure | Point unique de défaillance : un composant dont la panne arrête tout le système |
| **SQL** | Structured Query Language | Langage de requête des bases de données ; *cluster SQL* = serveurs de base de données |
| **SSO** | Single Sign-On | Authentification unique : une seule connexion donne accès à plusieurs applications |
| **STRIDE** | Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege | Méthode de threat modeling (Microsoft) : six catégories de menaces à passer en revue pour chaque composant et flux |
| **TCP** | Transmission Control Protocol | Protocole de transport fiable sur lequel reposent HTTP, JDBC, etc. |
| **TLS** | Transport Layer Security | Protocole de chiffrement des communications (le « S » de HTTPS) |
| **VM** | Virtual Machine | Machine virtuelle |
| **WAF** | Web Application Firewall | Pare-feu applicatif web : filtre les requêtes HTTP selon des règles d'attaques connues |

## Critères CVSS 4.0

| Code | Critère | Valeurs |
|---|---|---|
| **AV** | Attack Vector : vecteur d'attaque | réseau `N`, adjacent `A`, local `L`, physique `P` |
| **AC** | Attack Complexity : complexité de l'attaque | faible `L`, élevée `H` (une protection à contourner) |
| **AT** | Attack Requirements : prérequis | aucun `N`, présent `P` (une condition à réunir, hors du contrôle de l'attaquant) |
| **PR** | Privileges Required : privilèges requis | aucun `N`, faibles `L`, élevés `H` |
| **UI** | User Interaction : interaction utilisateur | aucune `N`, passive `P`, active `A` |
| **VC, VI, VA** | Vulnerable system Confidentiality, Integrity, Availability : impact CIA sur le système vulnérable | aucun `N`, faible `L`, élevé `H` |
| **SC, SI, SA** | Subsequent system Confidentiality, Integrity, Availability : impact CIA sur les systèmes en aval | aucun `N`, faible `L`, élevé `H` |

## Composants du schéma

| Terme | Définition |
|---|---|
| **Agent DevOps Deploy** | Programme installé sur la VM, piloté par IBM DevOps Deploy, qui exécute les déploiements (`docker compose up`) |
| **blackbox_exporter** | Sonde qui teste de l'extérieur la disponibilité des endpoints (HTTP, TCP) pour prometheus |
| **cadvisor** | Collecte les métriques des conteneurs (CPU, mémoire, réseau) ; a besoin d'un accès étendu à l'hôte |
| **Docker Compose** | Outil qui décrit et lance un ensemble de conteneurs à partir d'un seul fichier |
| **Docker Engine** | Moteur qui exécute les conteneurs sur la VM ; son *socket* permet de le piloter |
| **Docker Hub** | Registre public d'images de conteneurs |
| **GitLab** | Plateforme de gestion du code source et des pipelines CI/CD |
| **grafana** | Interface de visualisation (dashboards) des métriques et des logs |
| **IBM DevOps Deploy** | Outil d'orchestration des déploiements (anciennement UrbanCode Deploy) |
| **Load balancer** | Répartiteur de charge : distribue le trafic entre plusieurs serveurs… s'il y en a plusieurs |
| **loki** | Base de données de logs (agrégation des logs) |
| **Nexus** | Registre d'images (et d'autres artefacts) ; ici avec scan des images |
| **nginx** | Serveur web utilisé ici comme proxy interne : routage, TLS, liste blanche IP |
| **node_exporter** | Expose les métriques de la machine (CPU, disque, mémoire de la VM) |
| **Nœud primaire / secondaire** | Serveurs du cluster SQL : le primaire reçoit lectures et écritures, le secondaire en reçoit une copie (réplication) |
| **prometheus** | Base de données de métriques, qui les collecte (*scrape*) à intervalle régulier |
| **Repository hosted** | Dépôt Nexus des images construites en interne |
| **Repository proxy** | Dépôt Nexus qui relaie et met en cache des images externes (Docker Hub) |
| **Reverse proxy / IAM** | Point d'entrée qui impose l'authentification auprès de l'IAM avant de laisser passer le trafic |

## Notions

| Terme | Définition |
|---|---|
| **Arbre d'attaque** | Décomposition d'un objectif de l'attaquant (racine) en chemins possibles pour l'atteindre (branches) |
| **Backdoor (porte dérobée)** | Accès caché introduit volontairement dans un logiciel |
| **Constat (A1 … D16)** | Référence d'un risque dans le corrigé : A = exposition et authentification, B = chaîne CI/CD et secrets, C = VM et conteneurs, D = données et flux. *B4* = la chaîne CI/CD comme chemin vers la production |
| **Credential stuffing** | Essayer en masse, sur un service, des identifiants volés ailleurs (fuites publiques) : marche dès qu'un mot de passe est réutilisé |
| **Cycle de vie des comptes** | Création, modification et surtout suppression des comptes à l'arrivée et au départ des personnes |
| **Datasource** | Source de données branchée à grafana (prometheus, loki) |
| **Défense en profondeur** | Superposer plusieurs contrôles indépendants, pour qu'une seule défaillance ne suffise pas à un attaquant |
| **Durcissement** | Réduire la surface d'attaque d'un système : privilèges minimaux, système de fichiers en lecture seule, services inutiles retirés |
| **En-tête d'identité** | En-tête HTTP ajouté par le proxy pour indiquer à l'application qui est connecté ; falsifiable si on atteint l'application sans passer par le proxy |
| **Épingler une image** | Référencer une image par son empreinte (digest) plutôt que par un tag, qui peut changer |
| **Exfiltration** | Sortie de données de l'organisation par un attaquant |
| **Frontière de confiance** | Endroit du schéma où le niveau de confiance change (Internet → WAF, VM → Cluster SQL) ; les menaces s'y concentrent |
| **Liste blanche** | Liste de ce qui est autorisé (ici : plage d'adresses IP de l'équipe IT) ; tout le reste est refusé |
| **Mapping des rôles** | Correspondance entre les groupes de l'IAM et les rôles dans une application (lecteur, éditeur, administrateur) |
| **Matrice probabilité × impact** | Grille qui classe les risques selon leur vraisemblance et leur gravité, pour les prioriser |
| **Merge / self-merge** | Fusionner une modification dans la branche principale ; *self-merge* = l'auteur fusionne son propre code sans relecture |
| **Non-répudiation** | Impossibilité pour quelqu'un de nier une action qu'il a faite, grâce à des traces fiables (logs, signatures) |
| **Phishing (hameçonnage)** | Tromper une personne pour obtenir ses identifiants ou lui faire exécuter une action |
| **Pipeline** | Suite automatisée d'étapes (construire, tester, publier) déclenchée par une modification du code |
| **Plugin d'autorisation (Docker)** | Extension du Docker Engine qui accepte ou refuse chaque appel à son API (création d'un conteneur, montage de l'hôte) selon des règles |
| **Protection de branche** | Réglage GitLab qui interdit de modifier une branche sans relecture et approbation |
| **Purple team** | Collaboration entre l'équipe qui attaque (*red team*) et celle qui défend (*blue team*) |
| **Rapport d'audit** | Document remis au client après un audit ou un test d'intrusion : synthèse pour la direction, périmètre et méthode, tableau des constats, une fiche par constat (risque, scénario, gravité, recommandation), annexes |
| **Reconstruction périodique** | Reconstruire régulièrement les images pour intégrer les correctifs de leurs composants |
| **Remédiation vérifiable** | Mesure corrective qu'un tiers peut contrôler en quelques minutes |
| **Réplication** | Copie continue des données d'un nœud de base de données vers un autre |
| **Rétention** | Durée de conservation des logs et des données |
| **Risque implicite** | Risque lié à ce que le schéma ne dit pas ; se formule comme une question à poser au client |
| **Risque résiduel** | Ce qui reste du risque après la mesure corrective |
| **Scénario** | Comment un risque se réalise concrètement, avec les composants du schéma : le chemin d'un attaquant, ou une panne, une erreur, une non-conformité et ses conséquences |
| **Scrape** | Lecture périodique des métriques d'une cible par prometheus |
| **Signature d'image** | Preuve cryptographique qu'une image a bien été produite par la chaîne officielle, vérifiable avant exécution |
| **Sigstore** | Projet open source de signature et de vérification des artefacts logiciels, dont les images de conteneurs (outil `cosign`) |
| **Socket Docker** | Point d'accès au moteur de conteneurs ; y accéder équivaut à être administrateur (root) de l'hôte |
| **SwissTransfer** | Service suisse gratuit d'envoi de fichiers volumineux par lien, sans compte ; sert à rendre le devoir et le cahier |
| **Threat modeling** | Modélisation des menaces : identifier ce qu'on protège, qui peut l'attaquer, par où, et quoi faire en priorité |
| **Vault** | Service qui stocke les secrets (mots de passe, clés, jetons), les remet aux applications au démarrage et les fait tourner (HashiCorp Vault, par exemple) |
| **Vecteur CVSS** | Chaîne qui résume les critères d'un score CVSS (ex. `CVSS:4.0/AV:N/AC:L/…`) et permet de le recalculer |
| **X-Forwarded-For** | En-tête HTTP qui transmet l'adresse du client à travers les proxys ; seule la valeur ajoutée par un proxy de confiance est fiable |
