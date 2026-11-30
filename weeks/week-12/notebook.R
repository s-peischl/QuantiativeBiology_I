# Woche 12 - Notebook (nur R)
# Zahl und Bild: Rottensand 2024, eine lange Tabelle und ggplot2 Schicht fuer Schicht
# In RStudio: Working Directory = weeks/week-12, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Im Feldpraktikum Naturschutzbiologie haben Studierende der Universitaet Bern im Juli 2024 in Rottensand (Pfynwald, Wallis) Heuschrecken gezaehlt. Jede Flaeche (10 x 10 m) wurde an einem Tag viermal besucht. Notiert wurden die Heuschrecken und die Flaeche: Bodenbedeckung, Wetter, Lebensraum.
#
# Die Frage: Welche Heuschreckenart lebt wo?
#
# Dafuer bringen wir die Tabelle in eine Form, mit der ggplot2 in wenigen Zeilen eine Abbildung macht.
#
# Die fuenf Arten (Kuerzel in den Daten):
#
# | Kuerzel | Art | |
# |---|---|---|
# | OedGer | Oedipoda germanica | Rotfluegelige Oedlandschrecke |
# | CalIta | Calliptamus italicus | Italienische Schoenschrecke |
# | OedCae | Oedipoda caerulescens | Blaufluegelige Oedlandschrecke |
# | SphCae | Sphingonotus caerulans | Blaufluegelige Sandschrecke |
# | PlaAlb | Platycleis albopunctata | Westliche Beissschrecke |
#
# Die Abbildungen in Teil 4: x-Achse Lebensraum, y-Achse Anzahl Heuschrecken pro Flaeche und Besuch, Farbe die Art. Ab Schritt 4.4 bekommt jede Art ein eigenes Bild.
#
# Auftrag
#
# 1. Die Rohdaten einlesen und anschauen: Was ist eine Zeile?
# 2. Die Tabelle lang machen: eine Zeile pro Flaeche, Besuch und Art.
# 3. Eine Abbildung Schicht fuer Schicht bauen.
# 4. Ihre eigene Abbildung machen.
#
# ===========================================================================
# 0 · Vorbereitung
# ===========================================================================
#
# Sind die Daten am richtigen Ort?
#
list.files("data")

#
# Falls hier character(0) steht: In RStudio Session -> Set Working Directory -> To Source File Location.
#
# Heute brauchen wir die Pakete ggplot2 (Abbildungen) und tidyr (Tabellen umformen). Falls der naechste Block einen Fehler gibt, einmal install.packages("ggplot2") und install.packages("tidyr") ausfuehren.
#
library(ggplot2)
library(tidyr)

#
# ===========================================================================
# 1 · Die Rohdaten
# ===========================================================================
#
# Wichtig: Die Rohdaten werden nie von Hand geaendert. Jede Aenderung steht im Code.
#
roh24 <- read.csv("data/rottensand_2024.csv")
dim(roh24)   # Zeilen, Spalten

#
# 540 Zeilen und 136 Spalten. Jede Flaeche (plot) kommt fuenfmal vor: in vier Quadranten (A, B, C, D) und einmal als Ganzes (quarter == "tot"). Alles, was bei jedem Besuch gemessen wurde, steht in vier Spalten: OedGer1, OedGer2, OedGer3, OedGer4 fuer die vier Besuche.
#
# Die Spalten, die wir heute brauchen:
#
# | Spalte | Bedeutung |
# |---|---|
# | plot | Nummer der Flaeche |
# | quarter | Quadrant (SW, NW, NE, SE) oder die ganze Flaeche (tot) |
# | habitat.type | Lebensraum: alluvial (Aue), steppe, forest (Wald), rhone, riverbed (Flussbett) |
# | observ1 bis observ4 | wer beim Besuch 1 bis 4 gezaehlt hat (leer: nicht besucht) |
# | OedGer1 ... PlaAlb4 | Anzahl Heuschrecken pro Art und Besuch |
# | grass, forb, soil, ... | Bodenbedeckung in % |
#
head(roh24[, c("plot", "quarter", "habitat.type", "OedGer1", "OedGer2", "OedGer3", "OedGer4")])

#
# F1
# Schauen Sie sich die Rohdaten an, zum Beispiel mit View(roh24). Was ist eine Zeile? Was bedeuten die NA?
#
# ===========================================================================
# 2 · Eine Zeile pro Flaeche
# ===========================================================================
#
# Wir behalten nur die ganzen Flaechen (tot), die auch besucht wurden.
#
tot24 <- roh24[roh24$quarter == "tot" & !is.na(roh24$observ1), ]
nrow(tot24)   # Anzahl besuchte Flaechen

# Lebensraeume mit deutschen Namen
tot24$habitat.type <- factor(tot24$habitat.type,
                             levels = c("alluvial", "steppe", "forest", "rhone", "riverbed"),
                             labels = c("Aue", "Steppe", "Wald", "Rhone", "Flussbett"))
table(tot24$habitat.type)

#
# Beim Erfassen schleichen sich Fehler ein. Darum pruefen wir, bevor wir plotten. Die Summe der Bodenbedeckung (cover.sum) sollte 100 % sein, die Summe des Strauchbestands (bush.cover.sum) 0 oder 100 %.
#
table(tot24$cover.sum)
table(tot24$bush.cover.sum)

#
# F2
# Was zeigt table? Sind alle Eintraege sinnvoll? Was wuerden Sie mit den Flaechen machen, bei denen etwas nicht stimmt?
#
# ===========================================================================
# 3 · Von breit zu lang
# ===========================================================================
#
# Jetzt hat jeder Besuch seine eigene Spalte, und jede Art auch. Fuer ggplot ist es einfacher, wenn jede Beobachtung eine eigene Zeile hat. Das heisst lange Tabelle. pivot_longer aus tidyr macht aus Spalten Zeilen.
#
# Schritt a: eine Zeile pro Besuch. Aus OedGer1 ... OedGer4 wird eine Spalte OedGer und eine neue Spalte Zeitpunkt (1 bis 4).
#
long24 <- pivot_longer(tot24,
  cols = temp1:ArgBru4,                  # alle Spalten, die es pro Besuch gibt
  names_to = c(".value", "Zeitpunkt"),   # Name ohne Zahl, und die Zahl als "Zeitpunkt"
  names_pattern = "(.*?)(\\d+)$")        # trennt z. B. "OedGer3" in "OedGer" und "3"

long24 <- long24[!is.na(long24$observ), ]   # nicht besuchte Zeitpunkte weglassen
long24$Tageszeit <- ifelse(long24$Zeitpunkt %in% c("1", "3"), "Morgen", "Nachmittag")
dim(long24)

#
# Schritt b: eine Zeile pro Art. Aus den fuenf Spalten OedGer ... PlaAlb wird eine Spalte Heuschrecken_Art und eine Spalte Anz_Beobachtungen.
#
extralong24 <- pivot_longer(long24,
  cols = OedGer:PlaAlb,                  # die fuenf Arten
  names_to = "Heuschrecken_Art",         # neue Spalte: welche Art
  values_to = "Anz_Beobachtungen")       # neue Spalte: wie viele

# ausgeschriebene Artnamen
extralong24$Heuschrecken_Art <- factor(extralong24$Heuschrecken_Art,
  levels = c("OedGer", "CalIta", "OedCae", "SphCae", "PlaAlb"),
  labels = c("Oedipoda germanica", "Calliptamus italicus", "Oedipoda caerulescens",
             "Sphingonotus caerulans", "Platycleis albopunctata"))

head(extralong24[, c("plot", "habitat.type", "Zeitpunkt", "Tageszeit",
                     "Heuschrecken_Art", "Anz_Beobachtungen")])
dim(extralong24)

#
# F3
# Vergleichen Sie extralong24 mit roh24: Wie viele Zeilen und Spalten? Was ist jetzt eine Zeile?
#
# Die fertige Tabelle speichern wir fuer naechste Woche. Die Rohdaten bleiben unveraendert.
#
write.csv(extralong24, "data/rottensand_clean_long_2024.csv", row.names = FALSE)

#
# ===========================================================================
# 4 · Eine Abbildung, Schicht fuer Schicht
# ===========================================================================
#
# Eine ggplot-Abbildung besteht aus Schichten. Jede Schicht beantwortet eine Frage, und mit + kommt die naechste dazu. Jeder Block unten fuegt eine Zeile hinzu.
#
# --- 4.1 · Daten: Was habe ich? ---
#
ggplot(extralong24)

#
# Ein leeres Bild: ggplot kennt die Tabelle, weiss aber noch nicht, was wohin gehoert.
#
# --- 4.2 · Zuordnung: Was kommt wohin? ---
#
# aes (aesthetics) sagt, welche Spalte auf welche Achse kommt.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen))

#
# --- 4.3 · Geometrie: Wie will ich die Daten darstellen? ---
#
# Jetzt kommen die Punkte. geom_jitter schiebt sie ein wenig auseinander, damit sie sich nicht verdecken. Die Farbe ist wieder eine Zuordnung, also in aes.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5)

#
# --- 4.4 · Facetten: Soll ich aufteilen? ---
#
# Jede Art bekommt ihr eigenes Bild.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1)

#
# --- 4.5 · Statistik: Soll etwas berechnet werden? ---
#
# ggplot kann selbst rechnen: hier den Mittelwert pro Lebensraum, als schwarzen Strich.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  stat_summary(fun = mean, geom = "crossbar", linewidth = 0.4)

#
# --- 4.6 · Thema: Wie sieht der Rest aus? ---
#
# Titel, Achsen, Hintergrund. Die Legende brauchen wir nicht mehr, die Namen stehen ueber den Bildern.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  stat_summary(fun = mean, geom = "crossbar", linewidth = 0.4) +
  labs(title = "Welche Art lebt wo?", x = "Lebensraum",
       y = "Heuschrecken pro Flaeche und Besuch") +
  theme_bw() +
  theme(legend.position = "none",
        axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

#
# F4
# Welche Art lebt wo? Beschreiben Sie fuer zwei Arten, in welchem Lebensraum sie am haeufigsten sind. Was zeigt die Abbildung nicht?
#
# ===========================================================================
# 5 · Ihre Abbildung
# ===========================================================================
#
# F5 · Ihre eigene Abbildung
#
# Kopieren Sie den letzten Block aus Teil 4 und aendern Sie eine Schicht nach der anderen:
#
# 1. Eine andere x-Achse, z. B. Tageszeit, grass (Grasbedeckung in %) oder forb.height (Hoehe der Kraeuter).
# 2. Eine andere Geometrie, z. B. geom_boxplot() oder geom_violin() statt geom_jitter().
# 3. Einen Titel, der sagt, was man sieht.
# 4. Ein anderes Thema, z. B. theme_minimal() oder theme_classic().
#


#
# Warum nicht Excel?
# - Jeder Schritt steht im Code: Wer Ihr Notebook laufen laesst, bekommt dieselbe Abbildung. Das macht Ihre Arbeit reproduzierbar.
# - Ein Wort aendern (facet_wrap, colour, geom_violin) statt jedes Diagramm neu zu klicken.
#
# Daten: Feldpraktikum Conservation Biology, Universitaet Bern (Rottensand 2024), mit freundlicher Genehmigung. Die Kuerzel der Beobachterinnen und Beobachter sind durch Teamcodes ersetzt.
#
