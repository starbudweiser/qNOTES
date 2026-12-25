"""qNOTES, document « Guide » (FR | EN)."""
from socle_pdf import *

d = Doc("guide", ("Guide de l'utilisateur", "User guide"), "cover-guide.jpg")
d.cover(("Écrire, ranger, retrouver et protéger vos notes avec qNOTES.", "Write, sort, find and protect your notes with qNOTES."))
d.toc()

# 1
S = ("Démarrer", "Start")
d.opener("1", ("Prise en main", "Getting started"), ("Installer qNOTES et reconnaître sa fenêtre.", "Install qNOTES and find your way around."), "prise-en-main.jpg", S)

d.add(title(("Installation", "Install"), ("Premier lancement", "First launch")) +
      steps([("Téléchargez <code>qNOTES.zip</code> sur la page Releases de <b>github.com/starbudweiser/qNOTES</b>.", "Download <code>qNOTES.zip</code> from the Releases page at <b>github.com/starbudweiser/qNOTES</b>."),
             ("Décompressez-le et placez <code>qNOTES.app</code> dans le dossier Applications.", "Unzip it and move <code>qNOTES.app</code> to your Applications folder."),
             ("Ouvrez qNOTES. Elle apparaît dans le Dock et dans la barre de menu.", "Open qNOTES. It shows up in the Dock and in the menu bar."),
             ("Cliquez sur <b>+</b> ou tapez <kbd>⌘N</kbd>, puis écrivez. Tout est enregistré au fil de la frappe.", "Click <b>+</b> or press <kbd>⌘N</kbd>, then write. Everything is saved as you type.")]) +
      note(("Il faut macOS 14 ou plus récent sur un Mac Apple Silicon. La langue suit celle du système : français, anglais, espagnol ou italien.",
            "You need macOS 14 or later on an Apple Silicon Mac. The language follows your system: English, French, Spanish or Italian.")), S)

d.add(title(("Fenêtre", "Window"), ("La fenêtre principale", "The main window")) +
      shot_marked("fenetre", [(18, 3), (27.5, 16), (66, 7), (82, 27), (20, 97)],
                  [("Recherche et nouvelle note.", "Search and new note."), ("Liste des notes, épinglées en tête.", "Note list, pinned notes first."),
                   ("Barre de mise en forme.", "Formatting bar."), ("Texte de la note. Sa première ligne sert de titre.", "Note text. Its first line is the title."),
                   ("Nombre de notes. À droite, mots, caractères et date de modification.", "Note count. To the right, words, characters and modification date.")]), S)

d.add(title(("Ranger", "Sorting"), ("Vos notes", "Your notes")) +
      table((["Action", "Comment"], ["Action", "How"]),
            [(["Nouvelle note", "<kbd>⌘N</kbd>"], ["New note", "<kbd>⌘N</kbd>"]),
             (["Chercher une note", "champ Rechercher, <kbd>⌥⌘F</kbd>"], ["Find a note", "Search field, <kbd>⌥⌘F</kbd>"]),
             (["Chercher dans la note", "<kbd>⌘F</kbd>"], ["Find in the note", "<kbd>⌘F</kbd>"]),
             (["Épingler", "<kbd>⇧⌘P</kbd> ou clic droit"], ["Pin", "<kbd>⇧⌘P</kbd> or right-click"]),
             (["Changer l'ordre", "glisser la note dans la liste"], ["Reorder", "drag the note in the list"]),
             (["Dupliquer, copier le texte", "clic droit sur la note"], ["Duplicate, copy text", "right-click the note"]),
             (["Supprimer", "<kbd>⌘⌫</kbd> ou clic droit"], ["Delete", "<kbd>⌘⌫</kbd> or right-click"])]) +
      text("Les nouvelles notes arrivent en haut. Modifier une note ne la déplace pas. Déposer une note sur une note épinglée l'épingle. Avant de supprimer une note qui contient du texte, qNOTES demande confirmation.",
           "New notes arrive at the top. Editing a note does not move it. Dropping a note onto a pinned one pins it. qNOTES asks before deleting a note that has text in it."), S)

# 2
S = ("Écrire", "Writing")
d.opener("2", ("Écrire et mettre en forme", "Writing and formatting"), ("Barre d'outils, menu Format, raccourcis et listes.", "Toolbar, Format menu, shortcuts and lists."), "ecrire.jpg", S, right=True)

d.add(title(("Raccourcis", "Shortcuts"), ("Mise en forme", "Formatting")) +
      table((["Style", "Touches"], ["Style", "Keys"]),
            [(["Titre, sous-titre, texte", "<kbd>⌘1</kbd> <kbd>⌘2</kbd> <kbd>⌘0</kbd>"], ["Title, subtitle, body", "<kbd>⌘1</kbd> <kbd>⌘2</kbd> <kbd>⌘0</kbd>"]),
             (["Gras, italique, souligné", "<kbd>⌘B</kbd> <kbd>⌘I</kbd> <kbd>⌘U</kbd>"], ["Bold, italic, underline", "<kbd>⌘B</kbd> <kbd>⌘I</kbd> <kbd>⌘U</kbd>"]),
             (["Barré", "<kbd>⇧⌘X</kbd>"], ["Strikethrough", "<kbd>⇧⌘X</kbd>"]),
             (["Gauche, centre, droite", "<kbd>⌘{</kbd> <kbd>⌘|</kbd> <kbd>⌘}</kbd>"], ["Left, center, right", "<kbd>⌘{</kbd> <kbd>⌘|</kbd> <kbd>⌘}</kbd>"]),
             (["Puces, numéros, tâches", "<kbd>⇧⌘8</kbd> <kbd>⇧⌘7</kbd> <kbd>⇧⌘T</kbd>"], ["Bullets, numbers, tasks", "<kbd>⇧⌘8</kbd> <kbd>⇧⌘7</kbd> <kbd>⇧⌘T</kbd>"]),
             (["Lien", "<kbd>⌘K</kbd>"], ["Link", "<kbd>⌘K</kbd>"])]) +
      text("Les boutons de la barre s'allument selon le style sous le curseur. La palette propose sept couleurs et « Sans couleur ». Un texte collé prend votre police et votre taille.",
           "Toolbar buttons light up to match the style under the cursor. The palette has seven colors and “No color”. Pasted text takes your font and size."), S)

d.add(title(("Mini-barre", "Mini toolbar"), ("Sur la sélection", "On the selection")) +
      shot("mini", ("La mini-barre apparaît au-dessus du texte sélectionné : styles, lien, sous-titre, liste et couleurs. Les compteurs portent alors sur la sélection.",
                    "The mini toolbar appears above the selected text: styles, link, subtitle, list and colors. The counters then apply to the selection.")), S)

d.add(title(("Listes", "Lists"), ("Puces, tâches, séparateurs", "Bullets, tasks, separators")) +
      table((["Vous tapez", "Résultat"], ["You type", "Result"]),
            [(["<code>-</code> puis espace", "la puce choisie dans les réglages"], ["<code>-</code> then space", "the bullet picked in Settings"]),
             (["<code>[]</code> puis espace", "une tâche à cocher"], ["<code>[]</code> then space", "a task with a box"]),
             (["Retour", "la liste continue"], ["Return", "the list continues"]),
             (["Retour sur une puce vide", "la liste se termine"], ["Return on an empty bullet", "the list ends"]),
             (["Tab, Maj-Tab", "décaler, revenir"], ["Tab, Shift-Tab", "indent, outdent"]),
             (["<code>---</code> puis Retour", "votre séparateur"], ["<code>---</code> then Return", "your separator"])]) +
      text("Un clic sur la case d'une tâche la coche et barre son texte. Les puces intelligentes se désactivent dans les réglages.",
           "Clicking a task's box checks it and strikes its text. Smart bullets can be turned off in Settings."), S)

# 3
S = ("Accès rapide", "Quick access")
d.opener("3", ("Volet, widget, Raccourcis", "Panel, widget, Shortcuts"), ("Vos notes sans ouvrir la fenêtre.", "Your notes without opening the window."), "volet.jpg", S)

d.add(title(("Barre de menu", "Menu bar"), ("Le volet rapide", "The quick panel")) +
      shot_side("volet",
                "<p>Un clic sur le point blanc ouvre le volet, ou <kbd>⌃⌥N</kbd>.</p><ul><li>une pastille par note ;</li><li><b>+</b> crée une note ;</li><li>l'icône liste affiche les titres ;</li><li>en bas, ouvrir la fenêtre ;</li><li>le coin change la taille.</li></ul><p>Échap ferme le volet. Un clic droit sur l'icône ouvre un menu.</p>",
                "<p>Click the white dot to open the panel, or press <kbd>⌃⌥N</kbd>.</p><ul><li>one dot per note;</li><li><b>+</b> creates a note;</li><li>the list icon shows titles;</li><li>bottom: open the window;</li><li>the corner resizes it.</li></ul><p>Esc closes the panel. Right-click the icon for a menu.</p>",
                width="66mm"), S)

d.add(title(("Bureau et automatisation", "Desktop and automation"), ("Widget et Raccourcis", "Widget and Shortcuts")) +
      h3(("Le widget", "The widget")) +
      text("Ajoutez le widget qNOTES depuis la galerie de widgets de macOS. Il montre les premières notes de la liste, les épinglées d'abord : une en petit format, deux en moyen, jusqu'à quatre en grand. Un clic ouvre la note.",
           "Add the qNOTES widget from the macOS widget gallery. It shows the first notes of your list, pinned ones first: one in the small size, two in medium, up to four in large. A click opens the note.") +
      h3(("L'app Raccourcis", "The Shortcuts app")) +
      table((["Action", "Effet"], ["Action", "Effect"]),
            [(["Créer une note", "crée une note avec le texte donné"], ["Create Note", "creates a note with the given text"]),
             (["Ajouter du texte à une note", "écrit à la fin de la note choisie"], ["Add Text to Note", "appends to the chosen note"]),
             (["Lire le texte d'une note", "renvoie son texte"], ["Get Note Text", "returns its text"])]), S)

# 4
S = ("Données", "Data")
d.opener("4", ("Vos données", "Your data"), ("Synchronisation, sauvegardes, import et export.", "Sync, backups, import and export."), "donnees.jpg", S, right=True)

d.add(title(("Protection", "Safety"), ("Synchro et sauvegardes", "Sync and backups")) +
      h3(("iCloud Drive", "iCloud Drive")) +
      text("Activez la synchronisation dans Réglages, onglet Données. Les notes vont dans le dossier <code>qNOTES</code> d'iCloud Drive, un fichier par note. Si une note change sur deux Mac, la modification la plus récente gagne. Sans synchro, elles restent dans <code>~/Library/Application Support/qNOTES</code>.",
           "Turn on sync in Settings, Data tab. Notes go to the <code>qNOTES</code> folder of iCloud Drive, one file per note. If a note changes on two Macs, the newest edit wins. Without sync they stay in <code>~/Library/Application Support/qNOTES</code>.") +
      h3(("Sauvegardes", "Backups")) +
      text("qNOTES fait une sauvegarde par jour quand elle tourne et garde les dix dernières, sur le Mac. Vous pouvez aussi en créer une à la demande. Restaurer remplace les notes actuelles, après les avoir sauvegardées.",
           "While it runs, qNOTES makes one backup a day and keeps the last ten, on your Mac. You can also make one whenever you like. Restoring replaces your current notes after backing them up."), S)

d.add(title(("Échanges", "Moving notes"), ("Importer, exporter", "Import and export")) +
      h3(("Importer", "Import")) +
      text("<b>Fichier &gt; Importer des notes…</b> (<kbd>⇧⌘I</kbd>) lit la dernière sauvegarde de Tot sans modifier Tot, ou des fichiers <code>.json</code> (sauvegarde Tot), <code>.md</code> et <code>.txt</code>. Les dates sont conservées et un texte déjà présent n'est pas ajouté deux fois.",
           "<b>File &gt; Import Notes…</b> (<kbd>⇧⌘I</kbd>) reads Tot's latest backup without changing Tot, or <code>.json</code> (Tot backup), <code>.md</code> and <code>.txt</code> files. Dates are kept and text you already have is not added twice.") +
      h3(("Exporter", "Export")) +
      text("<b>Fichier &gt; Exporter en RTF…</b> (<kbd>⇧⌘E</kbd>) enregistre la note ouverte avec sa mise en forme.",
           "<b>File &gt; Export as RTF…</b> (<kbd>⇧⌘E</kbd>) saves the open note with its formatting.") +
      h3(("Mises à jour", "Updates")) +
      text("qNOTES se met à jour depuis les releases GitHub, après vérification de la signature et de la notarisation. L'installation automatique se règle dans l'onglet Données.",
           "qNOTES updates itself from GitHub releases after checking the signature and notarization. Automatic installation is set in the Data tab."), S)

# 5
S = ("Réglages", "Settings")
d.chapter("5", S)
d.add(title(("Réglages", "Settings"), ("Onglet Général", "General tab")) +
      shot("reglages", ("Ouvrez les réglages avec ⌘, : affichage et volet de la barre de menu. Plus bas : fond translucide, toujours au premier plan, démarrage à l'ouverture de session.",
                        "Open Settings with ⌘, to set the display mode and the menu bar panel. Further down: translucent background, stay on top, open at login."), width="112mm"), S)

d.add(title(("Réglages", "Settings"), ("Écriture et Données", "Writing and Data")) +
      table((["Réglage", "Choix"], ["Setting", "Choices"]),
            [(["Police", "toute police installée, ou chasse fixe"], ["Font", "any installed font, or monospaced"]),
             (["Taille du texte", "14, 16, 18 ou 20"], ["Text size", "14, 16, 18 or 20"]),
             (["Puce des listes", "- • ▸ – → ◦"], ["List bullet", "- • ▸ – → ◦"]),
             (["Séparateur", "six modèles ou le vôtre"], ["Separator", "six presets or your own"]),
             (["Synchronisation", "iCloud Drive, activé ou non"], ["Sync", "iCloud Drive, on or off"]),
             (["Sauvegardes", "automatiques, immédiate, restauration"], ["Backups", "automatic, on demand, restore"]),
             (["Mises à jour", "installation automatique, vérification"], ["Updates", "automatic install, check now"])]), S)

d.chapter("6", ("Licence et soutien", "License and support"))
d.add(title(("Licence", "License"), ("Libre et gratuit", "Free and open source")) +
      identity("qNOTES fait partie du DESKTOP MAC TOOLKIT.", "qNOTES is part of the DESKTOP MAC TOOLKIT.") +
      text("Licence MIT, © 2026 Starbudweiser. qNOTES est fournie en l'état, sans garantie. Elle s'inspire de Tot (The Iconfactory), sans lien avec ses auteurs.",
           "MIT license, © 2026 Starbudweiser. qNOTES is provided as is, without warranty. It is inspired by Tot (The Iconfactory) and not affiliated with its authors.", tags=True) +
      note(("<b>♥ Soutenir le projet</b> : facultatif, dans la fenêtre « À propos » ou sur github.com/sponsors/starbudweiser.",
            "<b>♥ Support the project</b>: optional, from the About window or at github.com/sponsors/starbudweiser.")), ("Licence", "License"))
