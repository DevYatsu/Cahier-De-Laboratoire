// Intervention spéciale - Fabienne Roth 2, responsable SOC.
#import "/template.typ": *

== Intervention spéciale : Fabienne Roth 2

Fabienne Roth, Head of Monitoring & Incident Response chez Roche, présente la
deuxième partie de « l'anatomie d'un SOC », commencée en séance 07. Après ce
qu'est un SOC et les menaces qu'il affronte, elle passe à l'action : réponse
aux incidents, défis du SOC, gouvernance, sécurité proactive et compétences
humaines.

=== Éléments essentiels

==== Le cycle du NIST

Le cycle de réponse aux incidents du NIST SP 800-61 rév. 3 (2025) s'aligne sur
les fonctions du NIST CSF 2.0 : Govern, Identify et Protect préparent, Detect,
Respond et Recover répondent, et les leçons apprises améliorent l'ensemble.

#table(
  columns: (1fr, 2fr, 3fr),
  [*Étape*], [*Objectif*], [*Exemples*],
  [Détecter],
  [Repérer et analyser les signes d'un incident.],
  [Analyser une alerte, corréler les événements, qualifier l'incident.],
  [Répondre],
  [Maîtriser l'incident et limiter ses conséquences.],
  [Investiguer, isoler un poste, bloquer un compte, éliminer la persistance,
    coordonner la communication.],
  [Rétablir],
  [Restaurer les systèmes et les activités en sécurité.],
  [Restaurer des sauvegardes saines, vérifier les services, confirmer le retour
    à la normale.],
)

Beaucoup d'entreprises ont un problème sans le savoir : sans alerte de détection
d'intrusion, la première étape n'a jamais lieu.

==== Les outils du SOC

- *Collecter et rendre visible :* collecter les événements des postes,
  serveurs, identités, applications, réseau et cloud ; les centraliser dans un
  SIEM ou un data lake ; exploiter la télémétrie des EDR et NDR.
- *Détecter et analyser :* repérer les comportements suspects et les
  indicateurs connus, corréler les événements pour reconstituer le scénario,
  avec des détections SIEM, EDR, NDR et XDR reliées à MITRE ATT&CK.
- *Répondre et remédier :* isoler une machine, bloquer une communication,
  désactiver un compte ; révoquer les sessions et jetons compromis, renouveler
  les secrets ; orchestrer par des playbooks SOAR, automatiquement ou avec
  validation humaine. Les analystes apportent le contexte et pilotent les
  décisions.

==== Exercice : trois alertes

#table(
  columns: (1.2fr, 2.2fr, 2.6fr),
  [*Alerte*], [*Observé*], [*Qualification et réponse*],
  [Word lance PowerShell],
  [`Facture_rectificative.docm` reçue par e-mail ; `WINWORD.EXE` lance
    `powershell.exe` avec une commande encodée qui tente de télécharger un
    exécutable ; l'EDR bloque. L'utilisateur a fermé la facture « illisible ».],
  [*Vrai positif*, même si une étape a été bloquée. Isoler le poste et
    préserver les traces, chercher le même e-mail chez d'autres destinataires,
    déterminer le périmètre de compromission.],
  [Téléchargement massif avant un départ],
  [4 200 fichiers (6,8 Go) en 35 minutes contre moins de 100 par jour, depuis
    le poste habituel, avant un départ la semaine suivante.],
  [*Investigation nécessaire.* Vérifier le besoin métier, la sensibilité et la
    destination des données. Un départ et un gros volume ne prouvent pas une
    intention malveillante.],
  [Les fichiers changent en masse],
  [En deux minutes, avec un compte de service administrateur : suppression des
    copies de récupération Windows, 1 800 fichiers renommés,
    `RECOVER_YOUR_FILES.txt` dans les dossiers.],
  [*Vrai positif critique* (rançongiciel). Déclencher le playbook et contenir
    immédiatement, préserver les preuves, protéger les sauvegardes, décider avec
    la direction et le juridique.],
)

==== Alert fatigue

Le SOC reçoit un flux continu d'alertes. Les analystes saturent et une vraie
menace peut passer inaperçue. Causes : faux positifs, alertes multiples pour un
même incident, règles trop générales sans contexte, multiplication des outils.
Réponse : améliorer les règles, regrouper les alertes liées, enrichir le
contexte et prioriser selon le risque pour l'entreprise.

==== IA offensive

L'IA rend les attaques plus rapides et plus personnalisées :
- *Reconnaissance :* synthétiser l'information publique sur une organisation.
- *Phishing ciblé :* messages crédibles, personnalisés et multilingues.
- *Développement malveillant :* écrire, corriger et modifier du code.
- *Passage à l'échelle :* accélérer les tâches répétitives, multiplier les
  tentatives.
- *Adaptation :* modifier du code pendant l'exécution, à titre expérimental.

Pour le SOC : croiser les sources, chercher les comportements et vérifier les
demandes sensibles par un canal indépendant. L'IA accélère surtout des méthodes
existantes.

==== Gouvernance et métriques

La gouvernance fixe les *priorités* (quoi protéger d'abord), les
*responsabilités* (qui analyse, décide, intervient), l'*autorité* (ce que le SOC
déclenche seul) et les *objectifs* (délais selon la gravité). Exemple : le SOC
peut-il isoler un serveur de production attaqué si cela arrête une activité
clé ?

#table(
  columns: (1fr, 3fr, 2fr),
  [*Indicateur*], [*Définition*], [*Pour le réduire*],
  [MTTD],
  [Mean Time To Detect : délai moyen entre le début de l'activité malveillante
    et sa détection.],
  [Visibilité et règles de détection.],
  [MTTR],
  [Mean Time To Respond : délai moyen entre la détection et la première action
    de réponse effective.],
  [Décisions facilitées, réponses préparées.],
)

Calcul : somme des délais observés divisée par le nombre d'incidents mesurés.

==== Surface d'attaque

Ce que l'on expose : *actifs* (postes, serveurs, applications, cloud,
équipements), *points d'entrée* (services Internet, comptes, API, accès des
prestataires) et *sources d'exposition* (vulnérabilités, configurations
faibles, droits excessifs, secrets exposés). La réduire : supprimer les
services inutiles, renforcer les configurations, limiter les accès.

==== Gestion des vulnérabilités

#align(center)[
  #diagram(
    spacing: (12mm, 10mm),
    node-inset: 7pt,
    node-corner-radius: 4pt,
    node-stroke: 0.8pt + encre,
    edge-stroke: 0.8pt + rouge,
    node((0, 0), [*Inventorier*], fill: fond-rouge),
    node((1, 0), [*Détecter*], fill: white),
    node((2, 0), [*Prioriser*], fill: white),
    node((3, 0), [*Traiter*], fill: white),
    node((4, 0), [*Vérifier*], fill: white),
    edge((0, 0), (1, 0), "->"),
    edge((1, 0), (2, 0), "->"),
    edge((2, 0), (3, 0), "->"),
    edge((3, 0), (4, 0), "->"),
    edge((4, 0), (0, 0), "->", bend: 25deg),
  )
]

Le *CVSS* donne un score de 0 à 10 à partir des conditions d'exploitation (à
distance ou locale, complexité, privilèges, intervention d'un utilisateur) et
des impacts sur la confidentialité, l'intégrité et la disponibilité : faible
jusqu'à 3,9, moyenne jusqu'à 6,9, élevée jusqu'à 8,9, critique au-delà. C'est
une sévérité technique, pas un risque métier : la priorité dépend aussi de
l'exposition, de l'exploitation réelle et des conséquences pour l'entreprise.

==== Pentest et bug bounty

- *Pentest :* test autorisé sur un périmètre et une période définis, qui
  exploite des faiblesses de façon contrôlée, livre un rapport (preuves,
  conséquences, recommandations, priorités) puis re-teste les corrections.
  Black box, grey box ou white box selon l'information fournie au testeur.
- *Bug bounty :* une communauté mondiale de chercheurs cherche ce qui échappe
  aux scans et aux tests classiques, dans un périmètre et des règles
  d'engagement définis, avec divulgation coordonnée, via HackerOne, YesWeHack
  ou Bugcrowd. Paiement au résultat, selon la validité, l'impact et la
  criticité.

==== Au-delà de la technique

- *Convaincre :* adapter son discours (ingénieur, CISO, direction, métier),
  traduire la technique en risque business, argumenter avec des faits et des
  métriques, présenter coûts, bénéfices et limites.
- *Collaborer :* construire la confiance, comprendre les contraintes des autres
  équipes, être un partenaire du business et non un obstacle, reconnaître ses
  erreurs.
- *Éthique :* avoir la capacité technique ne donne pas le droit. Séparer
  surveillance de sécurité et surveillance des employés, respecter
  proportionnalité, finalité et transparence, ne pas abuser de ses accès,
  distinguer faits et suspicions, impliquer Legal, Privacy et RH.

=== Qu'impliquent les nouvelles menaces dans la gestion de la cybersécurité ?

Les nouvelles menaces vues dans les deux interventions, IA offensive,
Ransomware-as-a-Service et vol d'identifiants, inventent peu de méthodes. Elles
changent la vitesse, l'échelle et la crédibilité des attaques. J'en tire cinq
implications.

+ *Décider avant l'incident.* Si l'attaque va plus vite, le MTTR ne peut pas
  attendre une réunion. La gouvernance doit dire à l'avance ce que le SOAR
  exécute seul : les actions réversibles comme isoler un poste ou retirer un
  e-mail des boîtes. Ce qui touche une personne ou l'activité, comme suspendre
  le compte d'une employée sur le départ ou isoler un serveur, garde une
  validation humaine prévue dans le playbook.
+ *Vérifier par un autre canal.* Un phishing écrit par une IA n'a plus de
  fautes. Repérer un « mauvais » e-mail ne suffit plus : toute demande sensible
  (virement, coordonnées bancaires, accès) se confirme par un canal
  indépendant. C'est une règle de processus, pas un outil.
+ *Détecter les comportements.* Si l'IA rend bon marché les variantes de code
  et de domaines, hash et adresses IP changent à chaque campagne. Seule la
  détection des TTP coûte à l'attaquant, c'est la Pyramid of Pain. « Word lance
  PowerShell » reste valable quel que soit le contenu de la pièce jointe.
+ *Traiter l'identité comme le périmètre.* Un attaquant avec un compte volé
  ressemble à un employé. La réponse ne s'arrête pas à la machine : révoquer
  les sessions et jetons, renouveler les secrets, et connaître l'usage normal
  de chaque compte pour voir un écart.
+ *Prioriser par le risque métier.* Plus de tentatives, c'est plus d'alertes et
  plus de failles exploitées. Sans corrélation ni contexte, l'alert fatigue
  cache la vraie attaque, et le CVSS seul trompe : une faille à 8,1 exploitée
  sur un service Internet critique passe avant une faille à 9,8 sur une machine
  de laboratoire isolée.

*En résumé :* les nouvelles menaces déplacent la gestion de la cybersécurité de
la prévention vers la préparation : supposer l'intrusion (Assume Breach),
décider à l'avance qui fait quoi, mesurer MTTD et MTTR, et réinjecter chaque
incident dans l'amélioration continue. La technique ne suffit pas : il faut
convaincre la direction de financer cette préparation, et garder une
surveillance proportionnée.
