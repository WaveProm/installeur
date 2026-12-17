# AGENTS.md - installeur

La routine de maintenance de ce dépôt, pour un agent : elle se lit avant chaque changement.
`CLAUDE.md` est un lien symbolique vers ce fichier.

## Ce que ce dépôt possède

- Le chemin du message « Installe WaveProm. » jusqu'à la première session ouverte dans le dépôt du système.
- Ce que Claude dit à la personne pendant l'installation, dans `INSTALL.md`.

Tout ce qui suit les clones appartient au dépôt privé WaveProm/onboarding-integration-continue-waveprom.

## Les contrats

- Avec le système : il se clone dans `~/.waveprom/onboarding-integration-continue-waveprom` et y expose `bin/configurer.sh`, que lance `installer.sh finish`.
- Avec le serveur : `POST https://formulaire-consultant.vercel.app/api/github-invitation`, JSON `{"code","login"}`, répond 200 `{"status":"invited"|"member"}` ou 403 `{"error"}`.
- Avec le mail : le message « Installe WaveProm. Mon code : <code>. Suis github.com/WaveProm/installeur », ouvert par `claude://code/new`.

Changer un contrat exige la même modification de l'autre côté, le même jour.

## Avant chaque pull request

1. `shellcheck bin/*.sh` et `bash -n` sur chaque script ne signalent rien.
2. Le corps de la pull request dit en une ligne ce qui n'a pas été essayé.
3. Un humain essaie l'installation : aucun agent ne la teste.

## Les règles

- Chaque commande se relance sans danger et reprend où elle en était.
- Une ligne imprimée a une seule suite, écrite dans `INSTALL.md`.
- La personne n'entend que ce qu'elle a à faire, en français simple, au tutoiement.
- La personne crée elle-même son compte GitHub, comme l'exigent les conditions de GitHub.
- La page de GitHub s'ouvre dans le navigateur par défaut, où la personne est déjà connectée à Google.
- Une seule fenêtre demande le mot de passe du Mac, celle de macOS, et le script ne le lit jamais.
- Ce dépôt est public : il ne porte ni secret, ni donnée d'un client.
- Le code suit /code-methodologie, et un problème tranché devient une ligne de `project-level-past-decisions-log.md`.
