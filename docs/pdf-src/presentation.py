"""qNOTES, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-presentation.jpg")
d.cover(("Des notes en texte enrichi sur le Mac, à portée d'un clic dans la barre de menu.",
         "Rich-text notes on your Mac, one click away in the menu bar."))
d.toc()

d.opener("1", ("Pourquoi qNOTES", "Why qNOTES"),
         ("qNOTES est un bloc-notes pour ce que vous voulez garder sous la main : une liste, une idée, le programme de la semaine. Il s'inspire de Tot (The Iconfactory), sans lien avec ses auteurs.",
          "qNOTES is a notes app for the things you want close by: a list, an idea, the plan for the week. It is inspired by Tot (The Iconfactory) and not affiliated with its authors."),
         "ecrire.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Ce que fait qNOTES", "What qNOTES does")) +
      cards([("Texte enrichi", "Titres, gras, italique, souligné, barré, sept couleurs, alignement et liens. Le nombre de notes n'est pas limité.",
              "Rich text", "Headings, bold, italic, underline, strikethrough, seven colors, alignment and links. There is no limit on the number of notes."),
             ("Listes et tâches", "Retour continue la liste, Tab décale la ligne, et un clic sur une case coche la tâche.",
              "Lists and tasks", "Return continues the list, Tab indents the line, and a click on a box checks the task."),
             ("Volet de la barre de menu", "Une icône ouvre un volet avec une pastille de couleur par note. Raccourci global ⌃⌥N.",
              "Menu bar panel", "An icon opens a panel with one colored dot per note. Global shortcut ⌃⌥N."),
             ("Synchro et sauvegardes", "Synchronisation par iCloud Drive si vous l'activez, et une sauvegarde par jour sur le Mac.",
              "Sync and backups", "iCloud Drive sync if you turn it on, and one backup per day on your Mac.")]),
      ("Présentation", "Overview"))

d.add(title(("La fenêtre", "The window"), ("La liste et l'éditeur", "List and editor")) +
      shot("fenetre", ("La liste des notes à gauche, la barre de mise en forme et le texte à droite, les compteurs en bas.",
                       "Note list on the left, formatting bar and text on the right, counters at the bottom.")),
      ("Présentation", "Overview"))

d.opener("2", ("Au quotidien", "Day to day"),
         ("La fenêtre pour ranger et écrire longuement, le volet pour noter sans quitter ce que vous faites.",
          "The window for sorting and longer writing, the panel for jotting something down without leaving what you are doing."),
         "volet.jpg", ("Usage", "Use"), right=True)

d.add(title(("Volet rapide", "Quick panel"), ("La barre de menu", "From the menu bar")) +
      shot_side("volet",
                "<p>Cliquez sur le point blanc dans la barre de menu. Le volet s'ouvre sur la note en cours.</p><p>Chaque pastille est une note, dans l'ordre de la liste.</p><p>Vous choisissez s'il se ferme seul, reste devant les autres fenêtres ou reste derrière.</p>",
                "<p>Click the white dot in the menu bar. The panel opens on the current note.</p><p>Each dot is a note, in the same order as the list.</p><p>You decide whether it closes by itself, stays in front of other windows or stays behind.</p>",
                width="66mm"),
      ("Usage", "Use"))

d.add(title(("Mise en forme", "Formatting"), ("Sur la sélection", "On the selection")) +
      shot("mini", ("Sélectionnez du texte : une mini-barre propose les styles et les couleurs.",
                    "Select some text and a mini toolbar offers styles and colors.")),
      ("Usage", "Use"))

d.opener("3", ("En bref", "At a glance"),
         ("La fiche technique et les limites.", "The facts and the limits."),
         "donnees.jpg", ("En bref", "At a glance"))

d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "1.0.7, licence MIT"], ["Version", "1.0.7, MIT license"]),
             (["Système", "macOS 14 ou plus, Apple Silicon"], ["System", "macOS 14 or later, Apple Silicon"]),
             (["Langues", "français, anglais, espagnol, italien"], ["Languages", "English, French, Spanish, Italian"]),
             (["Signature", "Developer ID, notarisée par Apple"], ["Signing", "Developer ID, notarized by Apple"]),
             (["Extras", "widget en trois tailles, actions Raccourcis"], ["Extras", "widget in three sizes, Shortcuts actions"])]) +
      h3(("À savoir", "Good to know")) +
      bullets([("Les notes ne contiennent pas d'images.", "Notes cannot hold images."),
               ("La synchro passe par iCloud Drive. Si une note change à deux endroits, la modification la plus récente gagne.",
                "Sync goes through iCloud Drive. If a note changes in two places, the newest edit wins."),
               ("L'interface est sombre.", "The interface is dark."),
               ("qNOTES est fournie en l'état, sans garantie.", "qNOTES is provided as is, without warranty.")]),
      ("En bref", "At a glance"))

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("qNOTES fait partie du DESKTOP MAC TOOLKIT.", "qNOTES is part of the DESKTOP MAC TOOLKIT.") +
      text(["qNOTES est publiée sous <b>licence MIT</b>. Le code source est sur <b>github.com/starbudweiser/qNOTES</b>."],
           ["qNOTES is released under the <b>MIT license</b>. The source code is at <b>github.com/starbudweiser/qNOTES</b>."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> : c'est facultatif et cela ne débloque rien. Lien dans la fenêtre « À propos » : github.com/sponsors/starbudweiser.",
            "<b>♥ Support the project</b>: optional, and it unlocks nothing. Link in the About window: github.com/sponsors/starbudweiser.")) +
      stats([("3", ("tailles de widget", "widget sizes")), ("3", ("actions Raccourcis", "Shortcuts actions")), ("4", ("langues", "languages")), ("10", ("sauvegardes gardées", "backups kept"))]),
      ("Licence", "License"))
