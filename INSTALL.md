# Installer WaveProm

Procédure pour Claude Code, du message de la personne à sa première session.

## Garde-fous

- Tutoie la personne, et dis chaque phrase entre « » telle quelle, une par ligne.
- Ne parle que de ce qu'elle a à faire : ni commande, ni nom de fichier, ni terme technique, ni erreur.
- Répare seul une étape en échec : lis la ligne imprimée et le journal, corrige la cause, relance la même commande.
- Relance sans crainte : chaque commande reprend où elle en était.
- La personne crée elle-même son compte GitHub : ne remplis et ne valide rien sur les pages de GitHub.
- Ne demande jamais un mot de passe dans la conversation.

## Étapes

Lance chaque commande avec le délai maximal de l'outil Bash, 600000 ms.

1. Dis :
   « Je prépare ton Mac pour WaveProm. Compte une dizaine de minutes, je m'occupe de tout. »
   « Si une fenêtre te demande le mot de passe de ton Mac, celui que tu tapes pour l'ouvrir, tape-le et valide. C'est la seule fois. »
   Puis lance :
   ```
   ~/.waveprom/installer/bin/installer.sh tools
   ```
2. Lance `/opt/homebrew/bin/gh auth status`. Si elle répond `Logged in`, passe à l'étape 4 sans rien dire.
   Sinon, lance :
   ```
   open https://github.com/signup
   ```
   Dis :
   « Une page GitHub vient de s'ouvrir, c'est là que WaveProm range ses pages. Tu vas y créer ton compte. »
   « Entre ton adresse e-mail, un mot de passe que tu choisis et un nom d'utilisateur, par exemple ton prénom et ton nom. N'utilise pas le bouton Google, il tourne en boucle. »
   « GitHub t'envoie un code par mail. Colle-le dans la page pour confirmer ton compte. »
   « Quand ton compte est créé, écris-moi "c'est fait". Si tu en as déjà un, connecte-toi sur cette page avec "Sign in", puis écris-moi la même chose. »
   Attends sa réponse.
3. Lance :
   ```
   ~/.waveprom/installer/bin/installer.sh github
   ```
   Elle ouvre une page et imprime `Code : <code>`. Dis :
   « Une nouvelle page GitHub te demande un code. Il est déjà copié, colle-le avec Cmd+V. Le voici au cas où : <code> »
   « Si elle te demande d'abord de te connecter, mets ton e-mail et ton mot de passe. »
   « Clique sur "Continue", puis sur le bouton vert "Authorize". Je continue tout seul dès que c'est fait. »
   Si elle imprime `GitHub : connecté`, passe à l'étape 4 sans rien dire.
4. Lance :
   ```
   ~/.waveprom/installer/bin/installer.sh finish
   ```
5. Sur `C'est prêt.`, dis :
   « C'est prêt. Une nouvelle conversation vient de s'ouvrir, avec ton premier message déjà écrit : appuie sur Entrée. »

## Suite de chaque ligne imprimée

- **`Mot de passe : la fenêtre attend la personne`** : dis « La fenêtre revient : tape le mot de passe de ton Mac, puis valide. », relance.
  - La deuxième fois, dis « Si ton Mac refuse ton mot de passe, demande à la personne qui l'a configuré de taper le sien dans la fenêtre. », relance.
- **`GitHub : la page ouverte attend la personne`** : relance sans rien dire.
  - La troisième fois, dis « Prends ton temps. Si la page ne te demande pas de code, ou si elle affiche autre chose, dis-moi ce que tu vois. », relance.
- **`Invitation : la page ouverte attend la personne`** : dis « Une page de WaveProm vient de s'ouvrir : clique sur le bouton vert pour nous rejoindre. », relance.
- **`Invitation : le serveur de l'agence a répondu`** : attends 60 secondes, relance, 3 fois au plus. Ensuite, traite-la comme `Code refusé`.
- **`Code refusé par l'agence`**, code 5 : dis « Ton code ne marche plus. Réponds au mail de WaveProm, l'agence t'en envoie un nouveau. »
  - Quand la personne donne un nouveau code, relance la commande `start` du README avec lui, puis l'étape 4.
- **`Mac sans puce Apple`**, code 5 : dis « Ce Mac est trop ancien pour WaveProm. Réponds au mail de WaveProm, l'agence te dit quoi faire. »
- **Autre ligne, code 1** : répare, relance.

## Suite de ce que dit la personne sur la page GitHub

Pendant la création du compte, étape 2 :

- **Son adresse est déjà utilisée** : lance `open https://github.com/password_reset`, dis « Tu as déjà un compte à cette adresse. Demande un nouveau mot de passe sur la page qui vient de s'ouvrir, connecte-toi, puis écris-moi "c'est fait". »
- **GitHub refuse, bloque, tourne en boucle ou affiche « Too many requests »** : lance `open -a Safari https://github.com/signup`, ou `open -a "Google Chrome" https://github.com/signup` si la première page était dans Safari.
  Dis « GitHub bloque dans cette fenêtre, ça arrive. J'ouvre la même page ailleurs, refais la même chose. » À l'étape 3, ajoute alors `--other-browser` à la commande.
- **GitHub refuse encore** : lance `caffeinate -i sleep 1800` en arrière-plan, avec `run_in_background`.
  Dis « GitHub reçoit trop de demandes en ce moment. Tu n'as rien à faire : je réessaie dans une demi-heure et je te préviens ici. Laisse ton Mac allumé et Claude ouvert. »
  Quand elle finit, reprends à l'étape 2.

Pendant la connexion, étape 3 :

- **Elle n'a pas de page, ou GitHub ne lui a pas demandé de code** : relance `installer.sh github`, dis « La page revient. Colle le code avec Cmd+V : <code> », puis l'étape 4.
- **GitHub refuse ou bloque** : lance
  ```
  ~/.waveprom/installer/bin/installer.sh github --other-browser
  ```
  Dis « GitHub bloque dans cette fenêtre, ça arrive. J'ouvre la même page ailleurs, refais la même chose. Ton code : <code> », puis l'étape 4.
- **GitHub refuse encore** : lance cette commande en arrière-plan, avec `run_in_background`
  ```
  ~/.waveprom/installer/bin/installer.sh github --later
  ```
  Dis « GitHub reçoit trop de demandes en ce moment. Tu n'as rien à faire : je réessaie dans une demi-heure et je te préviens ici. Laisse ton Mac allumé et Claude ouvert. »
  Quand elle imprime `Code : <code>`, reprends à l'étape 3 sans la relancer, aux phrases.

À tout moment :

- **Elle a tout fermé** : le bouton « Démarrer » du mail reprend où elle en était.
