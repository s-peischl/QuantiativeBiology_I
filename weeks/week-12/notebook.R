# Woche 12 - Notebook (nur R)
# Zahl und Bild: Rottensand 2024, eine lange Tabelle und ggplot2 Schicht fuer Schicht
# In RStudio: Working Directory = weeks/week-12, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Im Feldpraktikum Naturschutzbiologie haben Studierende der Universitaet Bern im Juli 2024 in Rottensand (Pfynwald, Wallis) Heuschrecken gezaehlt. Jede Flaeche (5 x 5 m) wurde an vier Tagen je einmal besucht. Notiert wurden die Heuschrecken und die Flaeche: Bodenbedeckung, Wetter, Lebensraum.
#
# Abbildung (data/stichprobenplan.png): So wurde gezaehlt: Raster ueber dem Gebiet, jede Flaeche mit vier Quadranten A bis D, eine Vegetationsaufnahme und vier Besuche pro Flaeche. Grafik: Emma Ochsner; Luftbild swisstopo.
#
# Worum es im Praktikum geht. Das Praktikum beobachtet die Heuschrecken im Rottensand ueber die Jahre: Welche Arten kommen vor? Nehmen sie zu oder ab? Wovon haengt das ab, zum Beispiel von Lebensraum, Vegetation, Raeubern oder Wetter? Mit diesem Datensatz kann man also viele Fragen stellen.
#
# Die Frage fuer heute: Welche Heuschreckenart lebt wo? Naechste Woche kommt 2019 dazu, und wir fragen, ob sich etwas veraendert hat.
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
# Die Abbildungen. In Teil 4 eine kleine Uebungstabelle: x-Achse Lebensraum oder Grasbedeckung, y-Achse Anzahl Heuschrecken. In Teil 5 die echten Daten: x-Achse Lebensraum, y-Achse Anzahl Heuschrecken pro Flaeche und Besuch, Farbe die Art. Ab Schritt 5.4 bekommt jede Art ein eigenes Bild.
#
# Auftrag
#
# 1. Die Rohdaten einlesen und anschauen: Was ist eine Zeile?
# 2. Die Tabelle lang machen: eine Zeile pro Flaeche, Besuch und Art.
# 3. Die Grundidee einer Abbildung an einer kleinen Tabelle ausprobieren.
# 4. Eine Abbildung der echten Daten Schicht fuer Schicht bauen.
# 5. Ihre eigene Abbildung machen.
#
# ===========================================================================
# 0 - Vorbereitung
# ===========================================================================
#
# --- Wo sucht R nach Dateien? ---
#
# R sucht Dateien immer in einem Ordner: dem Arbeitsverzeichnis (working directory). Welcher das ist, sagt getwd(). Die Daten liegen im Ordner data, neben diesem Notebook:
#
# week-12/
# |-- notebook.qmd   (oder notebook.Rmd / notebook.R)
# `-- data/
#     `-- rottensand_2024.csv
#
getwd()              # das Arbeitsverzeichnis
list.files("data")   # welche Dateien liegen im Ordner data?

#
# Steht bei list.files nur character(0), sucht R am falschen Ort. Dann in RStudio im Menue: Session -> Set Working Directory -> To Source File Location. Danach den Block noch einmal ausfuehren. Jetzt sollte rottensand_2024.csv erscheinen.
#
# --- Die Pakete ---
#
# Ein Paket bringt neue Funktionen mit. Heute brauchen wir zwei:
#
# - ggplot2 fuer Abbildungen,
# - tidyr zum Umformen von Tabellen.
#
# Installieren muss man ein Paket nur einmal pro Computer: entweder mit install.packages("ggplot2") und install.packages("tidyr") in der Konsole, oder in RStudio unter Tools -> Install Packages.... Laden muss man es in jeder Sitzung mit library:
#
library(ggplot2)
library(tidyr)

#
# Gibt es hier den Fehler there is no package called 'ggplot2', ist das Paket noch nicht installiert.
#
# ===========================================================================
# 1 - Die Rohdaten einlesen
# ===========================================================================
#
# Es gibt zwei Wege, eine CSV-Datei einzulesen. Beide ergeben dieselbe Tabelle.
#
# Weg A: mit Code. read.csv liest die Datei und speichert sie unter einem Namen, hier roh24. Der Pfeil <- heisst "speichere unter".
#
roh24 <- read.csv("data/rottensand_2024.csv")

#
# Weg B: mit dem Menue von RStudio. Im Fenster Environment (oben rechts) auf Import Dataset -> From Text (base)... klicken und die Datei data/rottensand_2024.csv waehlen. Im Fenster, das aufgeht:
#
# - Name: roh24,
# - Heading: Yes (die erste Zeile enthaelt die Spaltennamen),
# - Separator: Comma,
# - dann Import.
#
# RStudio schreibt dabei eine Zeile Code in die Konsole, etwa roh24 <- read.csv(".../data/rottensand_2024.csv"). Kopieren Sie diese Zeile ins Notebook. Nur was im Code steht, kann man spaeter wiederholen.
#
# --- Die Tabelle anschauen ---
#
# Wichtig: Die Rohdaten werden nie von Hand geaendert. Jede Aenderung steht im Code.
#
dim(roh24)    # Anzahl Zeilen und Spalten

#
# View(roh24) (oder ein Klick auf roh24 im Fenster Environment) oeffnet die Tabelle wie in Excel. Anschauen ja, aendern nein.
#
# 540 Zeilen und 136 Spalten. Jede Flaeche (plot) kommt fuenfmal vor: in vier Quadranten (A, B, C, D) und einmal als Ganzes (quarter == "tot"). Alles, was bei jedem Besuch gemessen wurde, steht in vier Spalten: OedGer1, OedGer2, OedGer3, OedGer4 fuer die vier Besuche. Falls Ihr output nicht so aussieht, versuchen Sie die Daten mit read.csv("data/rottensand_2024.csv", sep = ";") einzulesen.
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
# 2 - Eine Zeile pro Flaeche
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
# 3 - Von breit zu lang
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
# 4 - Plotten: die Grundidee
# ===========================================================================
#
# Bevor wir die grosse Tabelle plotten, probieren wir die Idee an einer kleinen Tabelle aus: sechs Flaechen (Kursdaten, erfunden).
#
mini <- data.frame(
  Flaeche    = 1:6,
  Lebensraum = c("Aue", "Aue", "Steppe", "Steppe", "Wald", "Wald"),
  Gras       = c(10, 20, 60, 50, 30, 20),   # Grasbedeckung in %
  Anzahl     = c(2, 4, 9, 7, 1, 0))         # gezaehlte Heuschrecken
mini

#
# Drei Ideen, die fuer jede Abbildung gelten:
#
# 1. Ein Punkt ist eine Zeile. Jede Flaeche wird ein Punkt.
# 2. Eine Achse ist eine Spalte. Wir sagen, welche Spalte auf die x-Achse und welche auf die y-Achse kommt.
# 3. Die Art der Spalte entscheidet ueber die Abbildung.
#
# | x-Achse | y-Achse | passende Abbildung |
# |---|---|---|
# | Zahl (z. B. Gras) | Zahl (Anzahl) | Punkte: Streudiagramm |
# | Gruppe (z. B. Lebensraum) | Zahl (Anzahl) | Punkte pro Gruppe, Boxplot, Balken |
#
# Zahl gegen Zahl:
#
ggplot(mini, aes(x = Gras, y = Anzahl)) +
  geom_point()

#
# Lesen Sie den Code von links nach rechts: Nimm die Tabelle mini, lege Gras auf die x-Achse und Anzahl auf die y-Achse, und zeichne Punkte.
#
# Gruppe gegen Zahl: Nur die x-Achse aendert sich.
#
ggplot(mini, aes(x = Lebensraum, y = Anzahl)) +
  geom_point()

#
# Farbe ist auch eine Zuordnung: Sie steht deshalb in aes, wie die Achsen.
#
ggplot(mini, aes(x = Gras, y = Anzahl, colour = Lebensraum)) +
  geom_point(size = 3)

#
# size = 3 steht nicht in aes: Alle Punkte sind gleich gross, die Groesse haengt von keiner Spalte ab.
#
# F4 - Ueben an der kleinen Tabelle
# Aendern Sie im letzten Block eine Sache und fuehren Sie ihn aus:
#
# 1. geom_point(size = 3) durch geom_col() ersetzen und x = Lebensraum setzen. Was zeigen die Balken?
# 2. size = 3 in size = 6 aendern.
#
# Haeufige Fehler:
#
# - Das + gehoert ans Ende der Zeile, nicht an den Anfang der naechsten.
# - Spaltennamen ohne Anfuehrungszeichen: x = Gras, nicht x = "Gras".
# - Gross- und Kleinschreibung zaehlt: gras gibt es nicht, nur Gras.
# - Steht could not find function "ggplot": library(ggplot2) ausfuehren.
#
# ===========================================================================
# 5 - Die echten Daten, Schicht fuer Schicht
# ===========================================================================
#
# Dieselbe Idee, jetzt mit der grossen Tabelle extralong24. Eine ggplot-Abbildung besteht aus Schichten. Jede Schicht beantwortet eine Frage, und mit + kommt die naechste dazu. Jeder Block unten fuegt eine Zeile hinzu. Das Bild zu den Schichten steht in den Folien.
#
# --- 5.1 - Daten: Was habe ich? ---
#
ggplot(extralong24)

#
# Ein leeres Bild: ggplot kennt die Tabelle, weiss aber noch nicht, was wohin gehoert.
#
# --- 5.2 - Zuordnung: Was kommt wohin? ---
#
# aes (aesthetics) sagt, welche Spalte auf welche Achse kommt.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen))

#
# --- 5.3 - Geometrie: Wie will ich die Daten darstellen? ---
#
# Jetzt kommen die Punkte. geom_jitter schiebt sie ein wenig auseinander, damit sie sich nicht verdecken. Die Farbe ist wieder eine Zuordnung, also in aes.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) # alpha beschreibt die Deckkraft der Punkte (0 = transparent, 1 = deckend)

#
# --- 5.4 - Facetten: Soll ich aufteilen? ---
#
# Jede Art bekommt ihr eigenes Bild.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1)

#
# --- 5.5 - Statistik: Soll etwas berechnet werden? ---
#
# ggplot kann selbst rechnen: hier den Mittelwert pro Lebensraum, als schwarzen Strich.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.5) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  stat_summary(fun = mean, geom = "crossbar", linewidth = 0.4)

#
# --- 5.6 - Thema: Wie sieht der Rest aus? ---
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
# F5
# Welche Art lebt wo? Beschreiben Sie fuer zwei Arten, in welchem Lebensraum sie am haeufigsten sind. Was zeigt die Abbildung nicht?
#
# --- 5.7 - Dieselben Daten, drei Darstellungen ---
#
# Dieselbe Tabelle kann man auf verschiedene Arten zeigen. Nur die Geometrie aendert sich. Hier dreimal dieselben Daten, ohne Facetten.
#
# Punkte: jede Zaehlung ein Punkt.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.4) +
  labs(x = "Lebensraum", y = "Anzahl", colour = "Art")

#
# Boxen: pro Art und Lebensraum eine Box. Der Strich in der Box ist der Median, die Box enthaelt die mittlere Haelfte der Werte.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_boxplot(aes(fill = Heuschrecken_Art)) +
  labs(x = "Lebensraum", y = "Anzahl", fill = "Art") +
  theme_classic()

#
# Violine und Punkte: Die Violine zeigt die Form der Verteilung, die Punkte jede Zaehlung.
#
ggplot(extralong24, aes(x = habitat.type, y = Anz_Beobachtungen)) +
  geom_jitter(aes(colour = Heuschrecken_Art), alpha = 0.3, width = 0.2) +
  geom_violin(fill = "transparent") +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  labs(x = "Lebensraum", y = "Anzahl") +
  theme_bw() +
  theme(legend.position = "none", axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

#
# F6
# 1. Wie unterscheiden sich die drei Darstellungen inhaltlich?
# 2. Welche Vor- und Nachteile haben sie? Wo sieht man die einzelnen Zaehlungen, wo die Zusammenfassung?
# 3. In welcher Darstellung erkennt man am besten, wie die Zaehlungen verteilt sind?
#
# ===========================================================================
# 6 - Ihre Abbildung
# ===========================================================================
#
# Inspiration
# Bevor Sie loslegen: schauen Sie, was andere gemacht haben. Den Code dort koennen Sie kopieren und auf unsere Tabelle anpassen.
#
# - R Graph Gallery (https://r-graph-gallery.com/): Hunderte Abbildungen, jede mit Code. Zum Start: ggplot2-Seite (https://r-graph-gallery.com/ggplot2-package.html).
# - R Charts (https://r-charts.com/): nach Art der Abbildung sortiert, mit Code.
# - ggplot2 Cheatsheet (https://rstudio.github.io/cheatsheets/html/data-visualization.html): alle Geometrien auf einer Seite.
# - R for Data Science, Kapitel Visualisierung (https://r4ds.hadley.nz/data-visualize.html): die Grundidee ausfuehrlich erklaert (englisch).
# - ggplot2 Referenz (https://ggplot2.tidyverse.org/reference/): jede Funktion mit Beispielen.
#
# F7 - Ihre eigene Abbildung
#
# Kopieren Sie einen Block aus Teil 5 und aendern Sie eine Schicht nach der anderen:
#
# 1. Eine andere x-Achse, z. B. Tageszeit, grass (Grasbedeckung in %) oder forb.height (Hoehe der Kraeuter).
# 2. Eine andere Geometrie, z. B. geom_boxplot() oder geom_violin() statt geom_jitter().
# 3. Einen Titel, der sagt, was man sieht.
# 4. Ein anderes Thema, z. B. theme_minimal() oder theme_classic().
#
# Hier Code einsetzen:

#
# Warum nicht Excel?
# - Jeder Schritt steht im Code: Wer Ihr Notebook laufen laesst, bekommt dieselbe Abbildung. Das macht Ihre Arbeit reproduzierbar.
# - Ein Wort aendern (facet_wrap, colour, geom_violin) statt jedes Diagramm neu zu klicken.
# - Daten einfach und mit wenig Aufwand transformieren. 
#
# Daten: Feldpraktikum Conservation Biology, Universitaet Bern (Rottensand 2024), mit freundlicher Genehmigung. Die Kuerzel der Beobachterinnen und Beobachter sind durch Teamcodes ersetzt.
#
