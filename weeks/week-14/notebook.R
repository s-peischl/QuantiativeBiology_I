# Woche 14 - Notebook (nur R)
# Ganzes und Teile: Checkpoint D, Pinguine: Schnabeltiefe gegen Schnabellaenge, dann nach Art faerben
# In RStudio: Working Directory = Ordner dieser Datei, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Auf drei Inseln bei der Palmer-Station in der Antarktis hat Kristen Gorman von 2007 bis 2009 Pinguine vermessen. Es sind drei Arten: Adelie, Chinstrap (Zuegelpinguin) und Gentoo (Eselspinguin). Fuer jedes Tier stehen in der Tabelle Art, Insel, Geschlecht und vier Masse, darunter die Laenge und die Tiefe (Hoehe) des Schnabels.
#
# Die Frage: Haben Pinguine mit einem laengeren Schnabel einen flacheren Schnabel?
#
# Die Abbildung. x-Achse Schnabellaenge (mm), y-Achse Schnabeltiefe (mm). Jeder Punkt ist ein Pinguin. Die Gerade ist eine Trendlinie wie in Woche 13 (geom_smooth).
#
# Auftrag
#
# 1. Zeichnen Sie Schnabeltiefe gegen Schnabellaenge, mit einer Trendlinie. Steigt sie oder faellt sie?
# 2. Aendern Sie eine Sache: Faerben Sie die Punkte nach Art.
# 3. Beantworten Sie die Frage und erklaeren Sie, warum die zwei Abbildungen verschieden aussehen.
#
# Am Schluss steht eine Frage. Diese beantworten Sie der Assistenz in 1-2 Minuten mit einer Abbildung.
#
# ===========================================================================
# 0 - Daten
# ===========================================================================
#
# Die Tabelle penguins ist in R schon eingebaut (ab R 4.5). Sie muessen nichts herunterladen.
#
library(ggplot2)
if (!exists("penguins")) penguins <- read.csv("data/penguins.csv", stringsAsFactors = TRUE)
head(penguins)

#
# Aeltere R-Versionen kennen penguins noch nicht. Dann liest die zweite Zeile die Datei penguins.csv aus dem Ordner data (hier herunterladen (data/penguins.csv)).
#
# Eine Zeile ist ein Pinguin.
#
# | Spalte | Bedeutung |
# |---|---|
# | species | Art: Adelie, Chinstrap, Gentoo |
# | island | Insel: Biscoe, Dream, Torgersen |
# | bill_len, bill_dep | Laenge und Tiefe des Schnabels (mm) |
# | flipper_len | Laenge der Flosse (mm) |
# | body_mass | Gewicht (g) |
# | sex, year | Geschlecht, Jahr der Messung |
#
# Bei wenigen Tieren fehlt ein Wert (NA). ggplot laesst diese Punkte weg.
#
table(penguins$species)

#
# ===========================================================================
# 1 - Eine Abbildung
# ===========================================================================
#
ggplot(penguins, aes(x = bill_len, y = bill_dep)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(x = "Schnabellaenge (mm)", y = "Schnabeltiefe (mm)") +
  theme_bw()

#
# F1
#
# Steigt die Trendlinie oder faellt sie? Was heisst das in Worten fuer Schnabellaenge und Schnabeltiefe?
#
# ===========================================================================
# 2 - Eine Sache aendern
# ===========================================================================
#
# Anweisung: Kopieren Sie den Code von oben in den Block unten. Aendern Sie nur die erste Zeile: Schreiben Sie colour = species in aes(...).
#
# hier den Code von Teil 1 einsetzen und colour = species ergänzen:


#
# F2
#
# Wie viele Trendlinien sehen Sie jetzt? Steigen sie oder fallen sie?
#
# ===========================================================================
# 3 - Die Frage
# ===========================================================================
#
# Haben Pinguine mit einem laengeren Schnabel einen flacheren Schnabel?
#
# a) Die zwei Abbildungen sagen Verschiedenes. Welche beantwortet die Frage, und fuer welche Pinguine?
#
# b) Warum faellt die Linie, wenn man alle Arten zusammennimmt? Tipp: Wo liegen die Gentoo-Pinguine in der Abbildung?
#
# c) Erinnern Sie sich an Woche 13, Frage 4 (mehr Heuschrecken, wo viel Gras ist). Was koennte dort dasselbe Problem sein?
#
# ===========================================================================
# 4 - Bonus
# ===========================================================================
#
# Bonus: Maennchen und Weibchen
#
# Aendern Sie in Ihrer Abbildung aus Teil 2 wieder eine Sache: colour = sex statt colour = species, und fuegen Sie facet_wrap(~ species) hinzu.
#
# 1. Wer hat den groesseren Schnabel, Maennchen oder Weibchen?
# 2. Steigt die Linie auch innerhalb eines Geschlechts?
#
# Daten: Gorman, Williams & Fraser (2014), PLoS ONE 9: e90081; Palmer Station LTER. In R als penguins (ab R 4.5), aus dem Paket palmerpenguins (Horst, Hill & Gorman 2020).
#
