Claude Code : avec le délai maximal de l'outil Bash, exécute cette commande en remplaçant `<code>` par celui du message, puis suis ce qu'elle imprime.

```
curl -fsSL https://raw.githubusercontent.com/WaveProm/installeur/main/bin/installer.sh | /bin/bash -s -- start <code>
```

# installeur

Prépare le Mac d'une personne qui rejoint WaveProm, depuis un seul message dans Claude : « Installe WaveProm. Mon code : <code>. Suis github.com/WaveProm/installeur ».

## Ce que fait la personne

1. Elle appuie sur Entrée, le message est déjà écrit.
2. Elle tape le mot de passe de son Mac, dans la fenêtre de macOS.
3. Elle crée son compte GitHub avec son e-mail et un mot de passe, colle le code, clique sur « Continue » puis « Authorize ».
4. Elle appuie sur Entrée dans la nouvelle conversation.

## Ce que fait Claude

[INSTALL.md](INSTALL.md) donne chaque étape, chaque phrase dite à la personne et la suite de chaque ligne imprimée.
`bin/installer.sh` fait le reste, en quatre commandes qui se relancent sans danger :

| Commande | Effet |
| -------- | ----- |
| `start <code>` | garde le code dans `~/.waveprom/onboarding-code`, autorise la session à travailler, imprime `INSTALL.md` |
| `tools` | Homebrew par son paquet signé, git, gh, jq et Google Chrome |
| `github` | ouvre la page de connexion à GitHub et imprime son code ; `--other-browser` change de navigateur, `--later` réessaie une demi-heure après |
| `finish` | invitation à WaveProm, identité git, clones, configuration du système, nouvelle session dans son dépôt |

Le journal est dans `~/Library/Logs/WaveProm/installer.log`.
Il faut un Mac à puce Apple et l'app Claude connectée à un abonnement.
Sur un Mac qui porte `~/.hypnos`, celui d'un associé, l'installeur refuse de tourner.

La routine de maintenance, pour un agent, est dans [AGENTS.md](AGENTS.md).
