# SSOP - le parcours d'installation, du message à la première session

## Formes

| Donnée | Origine | Destination | Frontière | Forme | État illégal interdit |
| ------ | ------- | ----------- | --------- | ----- | --------------------- |
| Code personnel | le message du bouton « Démarrer », signé par le serveur | le serveur, puis le système | `installer.sh start <code>`, par son jeu de caractères | une ligne dans `~/.waveprom/onboarding-code`, lisible par la personne seule | un code qui casse le JSON envoyé, ou perdu entre deux commandes |
| Parcours pour Claude | `INSTALL.md` de la même archive que le script | Claude | la sortie de `installer.sh start` | des étapes numérotées, chaque phrase entre « » | une phrase résumée par un outil de lecture web, un script et un parcours de deux versions |
| Autorisations de l'installation | `installer.sh start` | la session en cours de Claude Code | `permissions.allow` de `~/.claude/settings.json`, relu à chaud | des règles ajoutées aux siennes | un réglage de la personne effacé, un fichier illisible réécrit |
| Mot de passe du Mac | la personne | macOS | la fenêtre d'administration de macOS | une seule commande privilégiée | un mot de passe lu, gardé ou redemandé par le script |
| Paquet Homebrew | GitHub, dépôt Homebrew/brew | `/opt/homebrew` | la signature du développeur, lue par `pkgutil` | un paquet signé par l'équipe 927JGANW46 | un paquet non signé installé par root |
| Connexion à GitHub | la personne, dans son navigateur | gh | le code d'appareil, valable 15 minutes | connecté, en attente avec un code vivant, ou à recommencer | un compte créé par un agent, un code expiré donné à la personne |
| Réponse à l'invitation | `POST /api/github-invitation` | `installer.sh finish` | le statut HTTP | invité ou membre, code refusé, ou serveur injoignable | un refus pris pour une panne, une panne prise pour un refus |
| Suite de chaque commande | `installer.sh` | Claude | la ligne imprimée et le code de sortie | 0 fait, 1 à réparer, 2 usage, 3 Mac d'un associé, 4 la personne est attendue, 5 l'agence est attendue | une attente prise pour un échec |

## Vérifications

| Module | Changement qu'il confine | Ce qu'un appelant doit savoir |
| ------ | ------------------------ | ----------------------------- |
| `INSTALL.md` | ce que Claude dit et lance, et dans quel ordre | les étapes se suivent dans l'ordre, une ligne imprimée a une seule suite |
| `installer.sh start` | comment une session neuve obtient ses autorisations, le parcours et le code | il reçoit le code et se relance sans danger |
| `installer.sh tools` | quels outils précèdent GitHub, et d'où ils viennent | une fenêtre de mot de passe quand Homebrew manque |
| `bin/install-homebrew.sh` | ce qui exige les droits d'administrateur | il tourne en root, une fois, et laisse les outils d'Apple s'installer derrière lui |
| `installer.sh github` | le navigateur, le code d'appareil et la reprise après un refus | il ouvre une page et rend la main ; `--other-browser` change de navigateur, `--later` attend puis rouvre |
| `installer.sh finish` | ce qui suit la connexion : invitation, identité git, clones, configuration, nouvelle session | il attend la personne deux minutes au plus, puis sort en 4 et se relance |

## Propriété

| Fait | Propriétaire | Lecteurs | Écrivain |
| ---- | ------------ | -------- | -------- |
| Le code personnel | `~/.waveprom/onboarding-code` | `installer.sh finish`, le système | `installer.sh start` |
| Le compte GitHub | GitHub | gh | la personne, à la main |
| La connexion du Mac | gh | `github`, `finish`, git | gh, sur l'accord de la personne |
| Le code d'appareil vivant | le processus `gh auth login` et sa sortie | `installer.sh github` | gh |
| L'adhésion à WaveProm | GitHub | `installer.sh finish` | le serveur invite, le script accepte |
| Les phrases dites à la personne pendant l'installation | `INSTALL.md` | Claude | une pull request sur ce dépôt |

## Amendements
- Le suivi des étapes sort du parcours, sur décision de l'humain : le code personnel sert à l'invitation seule.
