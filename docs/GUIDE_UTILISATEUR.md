# qNOTES : guide utilisateur

Version 1.0.7, macOS 14 ou plus (Apple Silicon), DESKTOP MAC TOOLKIT.

qNOTES est un bloc-notes en texte enrichi. Il s'inspire de Tot (The Iconfactory), sans lien avec ses auteurs.

## Installation

1. Téléchargez `qNOTES.zip` sur la page [Releases](https://github.com/starbudweiser/qNOTES/releases).
2. Décompressez-le et placez `qNOTES.app` dans le dossier Applications.
3. Ouvrez qNOTES. Elle apparaît dans le Dock et dans la barre de menu.

La langue suit celle du système : français, anglais, espagnol ou italien.

## La fenêtre

![La fenêtre principale avec des notes d'exemple](img/fenetre-fr.png)

La liste des notes est à gauche, avec la recherche et le bouton **+**. La barre de mise en forme et le texte sont à droite. En bas : le nombre de notes, les mots, les caractères et la date de modification. La première ligne d'une note lui sert de titre.

## Ranger ses notes

| Action | Comment |
| --- | --- |
| Nouvelle note | ⌘N |
| Chercher une note | champ Rechercher, ⌥⌘F |
| Chercher dans la note | ⌘F |
| Épingler | ⇧⌘P ou clic droit |
| Changer l'ordre | glisser la note dans la liste |
| Dupliquer, copier le texte | clic droit sur la note |
| Supprimer | ⌘⌫ ou clic droit |

Les nouvelles notes arrivent en haut et une modification ne déplace pas une note. Déposer une note sur une note épinglée l'épingle. qNOTES demande confirmation avant de supprimer une note qui contient du texte.

## Mettre en forme

| Style | Touches |
| --- | --- |
| Titre, sous-titre, texte | ⌘1, ⌘2, ⌘0 |
| Gras, italique, souligné | ⌘B, ⌘I, ⌘U |
| Barré | ⇧⌘X |
| Gauche, centre, droite | ⌘{, ⌘\|, ⌘} |
| Puces, numéros, tâches | ⇧⌘8, ⇧⌘7, ⇧⌘T |
| Lien | ⌘K |

La barre d'outils et le menu Format donnent les mêmes styles, avec sept couleurs et « Sans couleur ». Un texte collé prend votre police et votre taille.

Quand vous sélectionnez du texte, une mini-barre apparaît juste au-dessus.

![La mini-barre au-dessus d'une sélection](img/mini-fr.png)

## Listes et séparateurs

- `-` puis espace donne la puce choisie dans les réglages.
- `[]` puis espace crée une tâche. Un clic sur sa case la coche et barre le texte.
- Retour continue la liste. Retour sur une puce vide la termine.
- Tab décale la ligne, Maj-Tab revient.
- `---` puis Retour insère votre séparateur.

## Le volet de la barre de menu

![Le volet rapide](img/volet-fr.png)

Cliquez sur le point blanc de la barre de menu, ou tapez ⌃⌥N. Chaque pastille de couleur est une note, dans l'ordre de la liste. Le volet permet aussi de créer une note, d'afficher les titres, d'ouvrir la fenêtre et de changer sa taille par le coin. Échap le ferme. Un clic droit sur l'icône ouvre un menu.

## Widget et Raccourcis

Le widget qNOTES existe en trois tailles. Il montre les premières notes de la liste, les épinglées d'abord : une, deux ou jusqu'à quatre. Un clic ouvre la note.

L'app Raccourcis propose trois actions : créer une note, ajouter du texte à une note, lire le texte d'une note.

## Synchronisation et sauvegardes

La synchronisation iCloud Drive s'active dans Réglages, onglet Données. Les notes vont dans le dossier `qNOTES` d'iCloud Drive, un fichier par note. Si une note change sur deux Mac, la modification la plus récente gagne. Sans synchro, elles restent dans `~/Library/Application Support/qNOTES`.

qNOTES fait une sauvegarde par jour quand elle tourne et garde les dix dernières, sur le Mac. Vous pouvez en créer une à la demande. Restaurer remplace les notes actuelles, après les avoir sauvegardées.

## Importer et exporter

**Fichier > Importer des notes…** (⇧⌘I) lit la dernière sauvegarde de Tot sans modifier Tot, ou des fichiers `.json` (sauvegarde Tot), `.md` et `.txt`. Les dates sont conservées et un texte déjà présent n'est pas ajouté deux fois.

**Fichier > Exporter en RTF…** (⇧⌘E) enregistre la note ouverte avec sa mise en forme.

## Réglages (⌘,)

![Les réglages, onglet Général](img/reglages-fr.png)

- Général : Dock, barre de menu ou les deux ; comportement du volet ; numéros dans les pastilles ; raccourci ⌃⌥N ; fond translucide ; toujours au premier plan ; démarrage à l'ouverture de session.
- Écriture : police ou chasse fixe, taille (14, 16, 18 ou 20), puces intelligentes, puce des listes, séparateur.
- Données : iCloud Drive, sauvegardes, mises à jour.

## Mises à jour, licence

qNOTES se met à jour depuis les releases GitHub, après vérification de la signature et de la notarisation.

Licence MIT, © 2026 Starbudweiser. Fournie en l'état, sans garantie. Soutien facultatif : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
