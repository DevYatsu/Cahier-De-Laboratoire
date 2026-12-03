// Rapport d'audit - Purple team (4 pages). Compilation : ./build.sh "Yanis Amani"
#let auteur = sys.inputs.at("auteur", default: "Yanis Amani")
#let date-rendu = "3 décembre 2026"

#set document(title: "Rapport d'audit d'architecture - Purple team", author: auteur)
#set page(
  paper: "a4",
  margin: (x: 1.1cm, top: 1.1cm, bottom: 1.3cm),
  footer: context [
    #set text(size: 7.5pt, fill: luma(110))
    Rapport d'audit - Purple team - #auteur
    #h(1fr)
    #counter(page).display("1 / 1", both: true)
  ],
)
#set text(lang: "fr", font: ("Helvetica Neue", "Helvetica", "Arial"), size: 10pt)
#set par(justify: false, leading: 0.62em, spacing: 0.85em)
#show raw: set text(font: ("Menlo", "Courier New"), size: 8pt)
#show raw.where(block: false): it => box(fill: luma(240), inset: (x: 1.5pt), outset: (y: 1.5pt), radius: 2pt, it)

#let accent = rgb("#1f3a5f")
#show heading.where(level: 1): it => {
  v(0.8em)
  block(width: 100%, below: 0.7em, sticky: true)[
    #box(width: 3.5pt, height: 0.95em, fill: accent, baseline: 0.1em) #h(0.2em)
    #text(size: 13.5pt, weight: "bold", fill: accent, it.body)
    #v(-0.45em)
    #line(length: 100%, stroke: 0.6pt + rgb("#c9d1dc"))
  ]
}

// Pastille de gravité (lisible d'un coup d'oeil).
#let sev-fill(t) = if t == "critique" { rgb("#f8c9c4") } else if t == "élevée" { rgb("#fbd9b5") } else if t == "moyenne" { rgb("#fdf0b0") } else { rgb("#d3ecd2") }
#let g(t) = table.cell(fill: sev-fill(t), align: center + horizon)[#text(weight: "bold")[#t]]

#set table(
  stroke: 0.5pt + rgb("#c9d1dc"),
  inset: (x: 5pt, y: 4pt),
  fill: (_, y) => if y == 0 { rgb("#e6ecf3") } else if calc.odd(y) { none } else { luma(250) },
)
#show table: set text(size: 8.4pt)
#set table.cell(breakable: false)
#show table.cell.where(y: 0): set text(weight: "bold")
#set list(tight: false, spacing: 0.6em)

// Vecteur CVSS : coupure possible après chaque "/".
#let vec(s) = raw(s.replace("/", "/\u{200B}"))

// ---------------------------------------------------------------- Titre
#text(size: 20pt, weight: "bold", fill: accent)[Rapport d'audit d'architecture]
#v(-0.3em)
#text(size: 11.5pt, weight: "bold")[Application métier interne conteneurisée]

#text(fill: luma(90))[Auteur : #auteur #h(0.8em) | #h(0.8em) Date : #date-rendu #h(0.8em) | #h(0.8em) Confidentiel, destiné à l'équipe d'exploitation du client]

= 1. Synthèse

Une application interne regroupe des données personnelles derrière un seul point d'entrée, le Reverse proxy / IAM. Le risque principal : un seul compte ou un seul composant compromis suffit à tout perdre, sans que personne soit alerté.

Le client a mis en place plusieurs bonnes pratiques : WAF, scan Nexus, liste blanche IP, IAM. Elles ne couvrent pas trois scénarios réalistes.

- L'authentification se contourne. Le MFA n'est pas garanti (C1), et nginx est joignable sans passer par le Reverse proxy / IAM (C2).
- La chaîne CI/CD est la porte d'entrée vers la production. Rien n'impose de relecture, rien ne signe les images, rien ne contrôle le déploiement. Avec un compte développeur ou IT volé, du code s'exécute en production avec les droits root de la VM (C4 à C7).
- Rien n'est cloisonné. Un conteneur compromis atteint les secrets de tout le stack, et la supervision tombe avec la VM qu'elle surveille (C8, C9).

Cinq actions sont recommandées en priorité : C2, C4, C1, C8, C7. Les trois premières sont de simples réglages (nginx, GitLab, IAM). L'analyse porte sur le schéma, sans test technique : douze constats sur quatorze comportent une question à poser au client, et leur gravité suppose une mauvaise réponse.

#table(
  columns: (2cm, 5.5cm, 2cm, 2cm),
  align: left,
  table.header(table.cell(fill: sev-fill("critique"))[Critique], table.cell(fill: sev-fill("élevée"))[Élevée], table.cell(fill: sev-fill("moyenne"))[Moyenne], table.cell(fill: sev-fill("faible"))[Faible]),
  [0], [8 (C1, C2, C4, C5, C6, C7, C8, C10)], [6], [0],
)

= 2. Périmètre et méthode

- Périmètre. Le schéma transmis (chaîne CI/CD, environnement d'exécution, VM - Docker Engine, supervision, Cluster SQL, Utilisateur, Équipe IT). Hors périmètre : les postes de travail, le fonctionnement interne de l'IAM, le code de l'Application et l'administration du Cluster SQL.
- Méthode. Les quatre questions du Threat Modeling Manifesto, STRIDE sur chaque composant et chaque flux, LINDDUN pour les données personnelles (C12, C14). Les scénarios s'inspirent de MITRE ATT\&CK (T1110.004, T1195.002, T1611). Un risque implicite est une question au client. Les frontières de confiance examinées sont : Internet → WAF, Reverse proxy / IAM → Load balancer, WAF → nginx, chaîne CI/CD → VM, Application → WAF, VM → Cluster SQL.
- Hypothèse. Les mesures décrites par le client (WAF, scan Nexus, liste blanche, IAM) fonctionnent comme annoncé.
- Conventions. Composants désignés par leur libellé du schéma, impact selon la triade CIA, constats C1 à C14 (le rang de 1 à 5 est à part). Gravité : élevée × élevé = critique ; moyenne × élevé ou élevée × moyen = élevée ; faible × élevé, moyenne × moyen ou élevée × faible = moyenne ; le reste = faible.

= 3. Tableau des constats

#table(
  columns: (0.8cm, 2.55cm, 5.6cm, 4.8cm, 2.6cm, 1.5cm),
  table.header([N°], [Composant / flux], [Description du risque], [Scénario], [Impact (CIA)], [Gravité]),
  [C1], [Utilisateur → Reverse proxy / IAM (HTTPS - app.exemple.ch)],
  [*Implicite.* L'IAM impose-t-il un second facteur (MFA) ? \ Si non, un mot de passe volé ou réutilisé suffit, depuis tout Internet : aucune restriction d'adresse n'est dessinée pour les utilisateurs.],
  [Phishing ou credential stuffing → connexion à l'Application → lecture des données personnelles du compte.],
  [données personnelles lues (confidentialité)], g("élevée"),

  [C2], [Équipe IT → nginx (HTTPS - grafana.#sym.zws exemple.ch)],
  [*Visible.* Ce flux atteint nginx sans passer par le Reverse proxy / IAM, et ce nginx sert aussi l'Application. \ *Implicite.* nginx refuse-t-il toute requête vers l'Application qui ne vient pas du Load balancer ? L'Application vérifie-t-elle un jeton signé, ou croit-elle un simple en-tête ? \ Si non, l'IAM est contourné.],
  [SNI grafana.exemple.ch, `Host: app.exemple.ch`, en-tête d'identité forgé → nginx route vers l'Application → accès sans authentification.],
  [toutes les données lues et modifiées (confidentialité, intégrité)], g("élevée"),

  [C3], [Équipe IT → nginx → grafana],
  [*Visible.* grafana : mot de passe local seul, hors cycle de vie des comptes de l'IAM. La liste blanche IP tombe si nginx lit un `X-Forwarded-For` forgé (il ne voit que l'adresse du WAF).],
  [IP forgée + mot de passe réutilisé → lecture des logs de loki, modification des datasources.],
  [logs lus (confidentialité), datasources modifiées (intégrité)], g("moyenne"),

  [C4], [Développeur → GitLab (push / merge request)],
  [*Implicite.* La branche principale exige-t-elle l'approbation d'une autre personne que l'auteur, et GitLab impose-t-il le MFA ? \ Si non, un seul compte compromis envoie son propre code en production.],
  [Compte développeur volé → self-merge d'une porte dérobée → build, scan Nexus muet (aucune CVE connue) → déploiement de bonne foi par l'Équipe IT.],
  [confidentialité, intégrité, disponibilité], g("élevée"),

  [C5], [GitLab → Repository hosted ; Docker Hub → Repository proxy → Docker Compose (images)],
  [*Visible.* Images sans signature ni empreinte : un tag peut être remplacé avant `docker compose up`. Le scan Nexus ne voit que les CVE connues, à l'entrée : pas de porte dérobée, pas de CVE publiée après coup, aucun SAST visible.],
  [Jeton Nexus volé ou image amont compromise → image piégée sous le tag existant → tirée au prochain déploiement, jamais reconstruite.],
  [intégrité, confidentialité, disponibilité], g("élevée"),

  [C6], [IBM DevOps Deploy → Agent DevOps Deploy (pilote, docker compose up)],
  [*Implicite.* Qui peut déployer en production (comptes nominatifs, MFA, rôles) ? Le déploiement est-il limité aux images d'une merge request approuvée ? Le canal serveur-agent est-il authentifié ? \ Si non, un compte IT compromis = root sur la VM.],
  [Phishing d'un compte IT → déploiement d'un fichier compose modifié (conteneur privilégié) → l'Agent DevOps Deploy l'exécute.],
  [confidentialité, intégrité, disponibilité], g("élevée"),

  [C7], [Secrets (GitLab, Docker Compose, JDBC, grafana)],
  [*Implicite.* Où sont les secrets : Vault, ou dépôt, fichiers compose, variables CI/CD, `docker inspect` ? Si en clair, leur lecture ouvre le Cluster SQL sans passer par l'Application.],
  [Lecture du dépôt ou des variables CI/CD → mot de passe JDBC → connexion directe au Nœud primaire, sans trace applicative.],
  [données personnelles lues et modifiées (confidentialité, intégrité)], g("élevée"),

  [C8], [Agent DevOps Deploy, cadvisor, node\_exporter → VM - Docker Engine ; réseau Docker Compose],
  [*Visible.* Application et supervision tournent dans un même `docker compose`, sans cloisonnement dessiné. \ *Implicite.* Les conteneurs tournent-ils en root (aucun `USER` visible) ? L'Agent DevOps Deploy, cadvisor et node\_exporter accèdent-ils au socket Docker ou à des répertoires de l'hôte ? prometheus et loki exigent-ils une authentification ? \ Si oui à l'un des trois : un conteneur compromis atteint tout le stack et peut s'évader.],
  [Faille dans l'Application → shell root dans le conteneur → loki et prometheus lisibles, faille de cadvisor ou socket Docker monté → lecture de `/var/lib/docker` (secrets) → évasion vers la VM.],
  [confidentialité, intégrité, disponibilité], g("élevée"),

  [C9], [VM - Docker Engine, Load balancer],
  [*Visible.* Une VM, un `docker compose` : point unique de défaillance (SPOF). Le Load balancer n'a qu'un destinataire. prometheus et blackbox\_exporter tombent avec la VM qu'ils surveillent. \ *Implicite.* Limitation de débit et protection anti-DDoS ? Le WAF ne les fournit pas par défaut.],
  [Panne, déploiement raté ou saturation par un flot de requêtes → Application indisponible pour tous les collaborateurs → personne n'est alerté.],
  [disponibilité], g("moyenne"),

  [C10], [Application → Cluster SQL (JDBC / TCP → Nœud primaire) ; Reverse proxy / IAM → Load balancer → nginx],
  [*Implicite.* JDBC chiffré (TLS, certificat vérifié), compte à privilèges minimaux, accès limité à la VM ? Les flux Reverse proxy / IAM → nginx sont-ils chiffrés (le TLS n'est dessiné que sur nginx) ? \ Si non : écoute et connexion directe possibles.],
  [Poste interne compromis → écoute JDBC ou vol d'un cookie de session → connexion au Nœud primaire avec un compte trop puissant.],
  [données personnelles lues et modifiées (confidentialité, intégrité)], g("élevée"),

  [C11], [Nœud primaire → Nœud secondaire (réplication) ; Cluster SQL d'une autre équipe],
  [*Implicite.* Existe-t-il des sauvegardes indépendantes de la réplication, restaurées à titre de test, avec RPO et RTO écrits ? \ Si non, une suppression se réplique et rien ne la rattrape.],
  [Table supprimée ou chiffrée (erreur ou attaque) → recopiée sur le Nœud secondaire → aucune restauration possible.],
  [intégrité, disponibilité], g("moyenne"),

  [C12], [Application → loki (logs) → grafana],
  [*Implicite.* Les logs contiennent-ils des données personnelles ou des jetons, pour quelle durée, lisibles par qui ? Sont-ils copiés hors VM ? \ Si non : fuite, non-conformité, et un attaquant root efface ses traces.],
  [E-mail ou jeton journalisé en clair → lu via grafana (C3) → après prise de la VM, logs effacés : portée de l'incident inconnue.],
  [confidentialité, intégrité des preuves], g("moyenne"),

  [C13], [WAF (trafic entrant et sortant)],
  [*Implicite.* Le WAF bloque-t-il ou journalise-t-il seulement ? Voit-il le TLS (placé sur nginx) ? Couvre-t-il les flux CI/CD, absents du WAF sur le schéma ? Le trafic sortant a-t-il une liste de destinations ? \ Sinon, il ne protège pas.],
  [Injection chiffrée, non inspectée → Application compromise → exfiltration HTTPS vers l'attaquant.],
  [confidentialité, intégrité], g("moyenne"),

  [C14], [Application (rôles issus de l'IAM)],
  [*Implicite.* Comment les groupes de l'IAM sont-ils mappés aux rôles ? Un collaborateur voit-il plus de données personnelles que son métier l'exige ? Les comptes des partants sont-ils désactivés ? \ Si non, l'authentification ne limite rien.],
  [Rôle trop large ou identifiant modifié dans l'URL → données d'autres personnes → copie par un initié, sans alerte.],
  [données personnelles lues (confidentialité)], g("moyenne"),
)

= 4. Fiches des constats prioritaires

#let fiche(id, titre, flux, typ, question, risque, steps, impact, grav, classif, reco) = block(breakable: false, text(size: 8.4pt, table(
  columns: (3cm, 1fr),
  table.header(table.cell(colspan: 2)[#id - #titre]),
  [*Composant / flux*], flux,
  [*Type*], [#typ. #classif],
  ..if question != none { ([*Question au client*], question, [*Risque si la réponse est non*], risque) },
  [*Scénario*], steps.enumerate().map(((i, t)) => [#(i + 1). #t]).join(linebreak()),
  [*Impact, gravité*], [#impact. *#grav*],
  [*Recommandation*], reco,
)))
#set table.cell(breakable: false)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 0.4cm,
  row-gutter: 0.4cm,
  fiche("C2", "Contournement du Reverse proxy / IAM", [Équipe IT → nginx (HTTPS - grafana.#sym.zws exemple.ch)], [visible (le chemin), implicite (la configuration)],
    [nginx refuse-t-il toute requête vers l'Application qui ne vient pas du Load balancer ? L'Application vérifie-t-elle un jeton signé, ou croit-elle un simple en-tête ?], [L'IAM est contourné : accès à l'Application sans authentification.],
    ([L'attaquant voit que grafana.exemple.ch atteint nginx sans passer par l'IAM.], [Il envoie SNI grafana.exemple.ch, `Host: app.exemple.ch` et un en-tête d'identité forgé.], [nginx route vers l'Application, qui croit l'en-tête : accès sans authentification.]),
    [données personnelles lues et modifiées (confidentialité, intégrité)], [élevée (probabilité moyenne × impact élevé)], [STRIDE : S, E. ATT\&CK : T1190],
    [Refuser tout `Host` inconnu, 421 si SNI ≠ `Host`, jeton signé vérifié par l'Application.]),
  fiche("C4", "Self-merge vers la production", [Développeur → GitLab (push / merge request)], [implicite],
    [La branche principale exige-t-elle l'approbation d'une autre personne que l'auteur, et GitLab impose-t-il le MFA ?], [Un seul compte compromis envoie son propre code en production.],
    ([Compte développeur volé (phishing).], [Self-merge d'une porte dérobée dans le code ou le `Dockerfile`.], [Build, scan Nexus muet, déploiement de bonne foi par l'Équipe IT.], [Le code s'exécute sur la VM, avec accès au Cluster SQL.]),
    [confidentialité, intégrité, disponibilité], [élevée (probabilité moyenne × impact élevé)], [STRIDE : T, E. ATT\&CK : T1195.002, T1078],
    [`main` protégée, approbation par un autre utilisateur, `CODEOWNERS`, MFA.]),
  fiche("C1", "MFA absent de l'IAM", [Utilisateur → Reverse proxy / IAM (HTTPS - app.exemple.ch)], [implicite],
    [L'IAM impose-t-il un second facteur (MFA) ?], [Un mot de passe volé ou réutilisé suffit, depuis tout Internet.],
    ([Identifiants de collaborateurs volés ou testés en masse.], [Connexion à l'Application depuis Internet.], [Lecture des données personnelles accessibles au compte.]),
    [données personnelles lues (confidentialité)], [élevée (probabilité élevée × impact moyen)], [STRIDE : S. ATT\&CK : T1110.004, T1078],
    [MFA obligatoire, résistant au phishing (FIDO2), limitation de débit.]),
  fiche("C8", "Privilèges sur la VM et conteneurs en root", [Agent DevOps Deploy, cadvisor, node\_exporter → VM - Docker Engine], [visible (même `docker compose`), implicite (privilèges)],
    [Les conteneurs tournent-ils en root ? L'Agent DevOps Deploy, cadvisor et node\_exporter accèdent-ils au socket Docker ou à des répertoires de l'hôte ? prometheus et loki exigent-ils une authentification ?], [Un conteneur compromis atteint tout le stack et peut s'évader vers la VM.],
    ([Faille dans l'Application : shell root dans son conteneur.], [Accès à loki et prometheus (si non authentifiés), faille de cadvisor ou socket Docker monté (si c'est le cas).], [Lecture de `/var/lib/docker` (secrets) et évasion vers la VM.]),
    [confidentialité, intégrité, disponibilité], [élevée (probabilité moyenne × impact élevé)], [STRIDE : E. ATT\&CK : T1611],
    [`USER` non-root, `cap_drop: [ALL]`, aucun conteneur privilégié, plugin d'autorisation Docker, réseaux séparés.]),
  fiche("C7", "Secrets non protégés", [Secrets (GitLab, Docker Compose, JDBC, grafana)], [implicite],
    [Où sont les secrets : Vault, ou dépôt, fichiers compose, variables CI/CD, `docker inspect` ?], [Leur lecture ouvre le Cluster SQL sans passer par l'Application.],
    ([Lecture du dépôt, des variables CI/CD ou de `docker inspect`.], [Récupération du mot de passe JDBC.], [Connexion directe au Nœud primaire, sans trace applicative.]),
    [données personnelles lues et modifiées (confidentialité, intégrité)], [élevée (probabilité moyenne × impact élevé)], [STRIDE : I. ATT\&CK : T1552.001],
    [Vault, variables CI/CD masquées, détection de secrets, rotation immédiate.]),
)
#text(fill: luma(90), size: 8.5pt)[Les neuf autres constats sont détaillés dans le tableau de la section 3 : description, scénario, impact et gravité.]

= 5. Ce qui est bien fait

#table(
  columns: (3.6cm, 7.2cm, 7cm),
  table.header([Composant / flux], [Pourquoi c'est une bonne pratique], [Limite éventuelle]),
  [Utilisateur → Reverse proxy / IAM], [Authentification centralisée obligatoire : MFA et départs gérés au même endroit.], [L'Application doit refuser les requêtes hors proxy (C2) ; MFA à confirmer (C1).],
  [WAF], [Filtre tous les flux web, y compris le trafic sortant, ce qui freine l'exfiltration.], [Mode blocage, inspection TLS et flux CI/CD à confirmer (C13).],
  [Nexus (Repository proxy, hosted)], [La VM ne tire rien directement de Docker Hub : point de contrôle unique, cache, scan.], [CVE connues seulement ; aucune signature (C5).],
  [Développeur → GitLab ; Équipe IT → IBM DevOps Deploy], [Séparation des tâches : un merge ne déclenche pas la production.], [Aucun lien vérifiable entre la merge request approuvée et l'image déployée (C4, C6).],
  [Équipe IT → nginx (supervision)], [Domaine dédié et liste blanche IP : supervision non ouverte à tout Internet.], [`X-Forwarded-For` forgeable, mot de passe seul (C3).],
  [Cluster SQL (Nœud primaire, Nœud secondaire)], [Données hors de la VM applicative, répliquées, gérées par une équipe dédiée.], [Réplication n'est pas sauvegarde (C11).],
)

#pagebreak()
= 6. Priorisation

#grid(
  columns: (8.6cm, 1fr),
  column-gutter: 0.5cm,
  table(
    columns: (2.1cm, 1.7cm, 2.4cm, 2.4cm),
    table.header([], [Impact faible], [Impact moyen], [Impact élevé]),
    [*Probabilité élevée*], [], [C1], [],
    [*Probabilité moyenne*], [], [C3, C9, C12, C13, C14], [C2, C4, C5, C6, C7, C8, C10],
    [*Probabilité faible*], [], [], [C11],
  ),
  [Les cases contiennent l'identifiant du constat, pas son rang. Critère : *réduction de risque rapportée à l'effort*. Gains rapides hors top 5 : politique « Disable redeploy » de Nexus et images épinglées par empreinte (C5) ; `set_real_ip_from` dans nginx (C3) ; `limit_req` dans nginx et règles anti-DDoS du WAF (C9).],
)

#v(0.3em)
#table(
  columns: (1.2cm, 1.9cm, 1fr, 2.3cm),
  table.header([Rang], [N° du constat], [Justification du classement], [Effort de correction]),
  [1], [C2], [Contourne toute l'authentification. Se vérifie en dix minutes, se ferme par des règles nginx.], [faible],
  [2], [C4], [Entrée de la chaîne CI/CD vers la production ; C5 et C6 en dépendent. Un réglage GitLab supprime le self-merge.], [faible],
  [3], [C1], [Attaque la plus probable (Internet, phishing). Un réglage de l'IAM protège tous les comptes ; enrôlement à planifier.], [faible],
  [4], [C8], [Impact maximal : root sur la VM, accès à tous les volumes et secrets. Amplifie C4 et C6.], [moyen],
  [5], [C7], [Un secret volé ouvre le Cluster SQL sans passer par l'Application. Rotation et détection de secrets d'abord, Vault ensuite.], [moyen],
)

= 7. Remédiation

#table(
  columns: (1.2cm, 1.9cm, 5.4cm, 6.1cm, 3.2cm),
  table.header([Rang], [N° du constat], [Mesure corrective proposée], [Comment vérifier qu'elle est en place], [Risque résiduel]),
  [1], [C2],
  [nginx : serveur par défaut refusant tout `Host` inconnu, 421 si SNI ≠ `Host`. L'Application valide un jeton signé (OIDC), pas un simple en-tête.],
  [Depuis Internet, `curl --resolve grafana.exemple.ch:443:IP -H 'Host: app.exemple.ch'` renvoie 421 ou 403, pas 200.],
  [Compromission du Reverse proxy / IAM ; poste IT dans la plage],

  [2], [C4],
  [GitLab : `main` protégée, approbation par un utilisateur distinct de l'auteur, `CODEOWNERS` sur `.gitlab-ci.yml` et `Dockerfile`, MFA obligatoire.],
  [Réglage « Protected branches » de `main` : push interdit. Une merge request de test ne peut pas être fusionnée par son auteur.],
  [Collusion de deux développeurs ; relecture bâclée],

  [3], [C1],
  [MFA obligatoire dans l'IAM pour l'Application, de préférence FIDO2 / WebAuthn ; limitation de débit.],
  [Un compte de test sans second facteur est refusé. Rapport IAM : 100 % des comptes actifs enrôlés.],
  [Phishing en temps réel d'un code TOTP ; vol de session],

  [4], [C8],
  [Aucun conteneur privilégié ni montage de `docker.sock`. Montages `:ro` pour cadvisor et node\_exporter. `USER` non-root partout. Réseaux séparés, authentification sur prometheus et loki.],
  [`docker inspect` des conteneurs : aucun `Privileged: true`, aucun `docker.sock`. `docker exec <conteneur> id` renvoie un UID ≠ 0. L'Application est absente du réseau de supervision.],
  [cadvisor garde une lecture large de l'hôte ; faille du noyau ou de `runc`],

  [5], [C7],
  [Retirer les secrets du dépôt et des fichiers compose. Vault avec secrets à durée courte pour le compte JDBC. Rotation immédiate des secrets actuels.],
  [`gitleaks` ne trouve rien dans l'historique. `docker inspect` ne montre aucun mot de passe dans les variables d'environnement.],
  [Vault devient cible et SPOF],
)

#pagebreak()
= 8. CVSS en pratique

Trois constats, dont deux prioritaires (C2, C4). Scores calculés avec la bibliothèque Python `cvss` (CVSS 4.0), qui redonne 9.3 et 6.3 sur les vecteurs de l'exemple de rendu.

#table(
  columns: (1.9cm, 4.3cm, 1.3cm, 1.8cm, 1.9cm, 1fr),
  table.header([N° du constat], [Vecteur CVSS 4.0], [Score], [Gravité CVSS], [Ma gravité], [Commentaire (critères débattus)]),
  [C2], vec("CVSS:4.0/AV:N/AC:L/AT:P/PR:N/UI:N/VC:H/VI:H/VA:N/SC:N/SI:N/SA:N"), [9.1], [critique], [élevée],
  [AT:P : deux conditions hors du contrôle de l'attaquant (nginx et Application mal configurés). PR:N : aucun compte. SC:N : VM seule ; SC:H donnerait 9.4.],

  [C4], vec("CVSS:4.0/AV:N/AC:L/AT:N/PR:L/UI:N/VC:H/VI:H/VA:H/SC:H/SI:H/SA:H"), [9.4], [critique], [élevée],
  [PR:L : un compte développeur suffit. UI:N : personne d'autre n'intervient. SC, SI, SA:H : le code s'exécute en production. Le « système vulnérable » (GitLab ou production) est un choix arbitraire.],

  [C9], vec("CVSS:4.0/AV:N/AC:L/AT:N/PR:N/UI:N/VC:N/VI:N/VA:H/SC:N/SI:N/SA:N"), [8.7], [élevée], [moyenne],
  [Scoré comme un déni de service volontaire, faute de vecteur pour une panne sans attaquant.],
)

*Désaccord sur C2.* CVSS donne « critique » (9.1), la matrice « élevée ».
- CVSS a raison sur la gravité technique : contourner toute l'authentification est critique.
- Mais la faille n'existe que si nginx et l'Application sont tous deux mal configurés, et rien ne le confirme.
- Je garde « élevée » tant que la configuration n'est pas vérifiée. Si la faille est confirmée, C2 passe en critique.
- Son rang 1 vient de l'effort faible, pas de sa gravité seule.

*Limite de CVSS : C9.* Une panne de la VM unique n'a ni vecteur, ni privilèges requis, ni interaction.
- Le 8.7 ne dit rien de la probabilité d'une panne ni du temps de rétablissement acceptable.
- C8, C11 et C14 posent le même problème : ce sont des défauts d'architecture, pas des vulnérabilités. La matrice probabilité × impact leur convient mieux.
