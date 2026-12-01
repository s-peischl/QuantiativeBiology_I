# Woche 13 - Notebook (nur R)
# Farbe und Form: 2019 dazu, eine Funktion fuer beide Jahre, Werkstatt mit ggplot2
# In RStudio: Working Directory = weeks/week-13, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Letzte Woche haben Sie die Heuschrecken von 2024 in eine lange Tabelle gebracht und mit ggplot Schicht fuer Schicht eine Abbildung gebaut. Heute kommt 2019 dazu. Dann ist Werkstatt: vier Fragen, vier Abbildungen, und am Schluss Ihre eigene.
#
# Die Frage fuer heute: Leben die Arten 2024 noch dort, wo sie 2019 lebten? Und wie zeigt man das so, dass man es auf einen Blick sieht?
#
# Die Abbildungen. In jedem Bild ist die Art entweder eine Facette (ein Bild pro Art) oder eine Zeile. Lebensraeume: Aue, Steppe, Wald. Jahre: 2019 und 2024.
#
# Auftrag
#
# 1. Zwei Jahre, eine Tabelle (ca. 20 min): pruefen, ob beide Dateien gleich aufgebaut sind, dann eine Funktion fuer beide Jahre, dann untereinander stapeln.
# 2. Werkstatt (ca. 25 min): vier Fragen, vier Abbildungen. Bei jeder aendern Sie eine Schicht.
# 3. Ihre Abbildung (ca. 15 min): eine Frage, eine Abbildung, ein Titel, der die Aussage sagt.
#
# ===========================================================================
# 0 - Vorbereitung
# ===========================================================================
#
library(ggplot2)
library(tidyr)
list.files("data")

#
# Steht hier character(0): Session -> Set Working Directory -> To Source File Location (wie letzte Woche).
#
roh19 <- read.csv("data/rottensand_2019.csv")
roh24 <- read.csv("data/rottensand_2024.csv")
dim(roh19)
dim(roh24)

#
# ===========================================================================
# 1 - Zwei Jahre, eine Tabelle
# ===========================================================================
#
# --- Heissen die Dinge gleich? ---
#
# Bevor man zwei Tabellen zusammenlegt, prueft man, ob sie gleich aufgebaut sind. setdiff(a, b) zeigt, was in a steht, aber nicht in b.
#
setdiff(names(roh24), names(roh19))   # nur 2024
head(setdiff(names(roh19), names(roh24)), 12)   # nur 2019 (die ersten 12)

#
table(roh19$habitat.type[roh19$quarter == "tot"])
table(roh24$habitat.type[roh24$quarter == "tot"])

#
# F1
# 1. Welche Tiere wurden 2024 gezaehlt, aber 2019 nicht? (Tipp: Liz, ArgBru.)
# 2. Welche Lebensraeume gibt es nur 2024?
# 3. Letzte Woche stand cols = temp1:ArgBru4, also "alle Spalten von temp1 bis ArgBru4". Warum geht das fuer 2019 nicht?
#
# --- Eine Funktion fuer beide Jahre ---
#
# Letzte Woche haben wir die Schritte fuer 2024 gemacht. Fuer 2019 braeuchten wir dieselben Schritte noch einmal. Statt den Code zu kopieren, packen wir ihn in eine Funktion (wie next_N in Woche 2). Ein Fehler wird dann einmal korrigiert, und beide Jahre sind korrigiert.
#
# Neu ist nur eine Sache: Wir waehlen die Spalten mit Namen aus, statt "von ... bis". So passt die Funktion zu beiden Dateien.
#
arten <- c("OedGer", "CalIta", "OedCae", "SphCae", "PlaAlb")
artnamen <- c("Oedipoda germanica", "Calliptamus italicus", "Oedipoda caerulescens",
              "Sphingonotus caerulans", "Platycleis albopunctata")

lang_machen <- function(roh, jahr) {
  # 1. nur ganze, besuchte Flaechen (wie Woche 12)
  tot <- roh[roh$quarter == "tot" & !is.na(roh$observ1), ]
  # 2. die Spalten pro Besuch, mit Namen: temp1 ... temp4, observ1 ... PlaAlb4
  pro_besuch <- c("temp", "observ", arten)
  spalten <- paste0(rep(pro_besuch, each = 4), 1:4)
  tot <- tot[, c("plot", "Xcoo", "Ycoo", "habitat.type", "grass", "soil", spalten)]
  # 3. eine Zeile pro Besuch, dann eine Zeile pro Art (wie Woche 12)
  lang <- pivot_longer(tot, cols = all_of(spalten),
                       names_to = c(".value", "Zeitpunkt"), names_pattern = "(.*?)(\\d+)$")
  lang <- lang[!is.na(lang$observ), ]
  lang <- pivot_longer(lang, cols = all_of(arten),
                       names_to = "Art", values_to = "Anzahl")
  # 4. schoene Namen und das Jahr
  lang$Art <- factor(lang$Art, levels = arten, labels = artnamen)
  lang$habitat.type <- factor(lang$habitat.type,
                              levels = c("alluvial", "steppe", "forest", "rhone", "riverbed"),
                              labels = c("Aue", "Steppe", "Wald", "Rhone", "Flussbett"))
  lang$Jahr <- jahr
  lang
}

lang19 <- lang_machen(roh19, 2019)
lang24 <- lang_machen(roh24, 2024)
dim(lang19)
dim(lang24)

#
# --- Untereinander stapeln ---
#
# Beide Tabellen haben jetzt dieselben Spalten. rbind stapelt sie untereinander. Die Spalte Jahr sagt, welche Zeile aus welchem Jahr kommt.
#
beide <- rbind(lang19, lang24)
beide <- beide[beide$habitat.type %in% c("Aue", "Steppe", "Wald"), ]   # nur Lebensraeume, die es in beiden Jahren gibt
dim(beide)
table(beide$Jahr)
head(beide)

#
# F2
# Was ist in beide eine Zeile? Warum lassen wir Rhone und Flussbett weg?
#
# ===========================================================================
# 2 - Werkstatt: vier Fragen, vier Abbildungen
# ===========================================================================
#
# Jede Abbildung beantwortet eine Frage. Bei jeder Aufgabe aendern Sie eine Schicht (Emmas Bild aus den Folien).
#
# --- 2.1 - Hat sich etwas veraendert? (Geometrie und Statistik) ---
#
# Pro Art und Lebensraum: die Zaehlungen als Punkte, der Mittelwert als Strich, 2019 und 2024 nebeneinander.
#
ggplot(beide, aes(x = habitat.type, y = Anzahl, colour = factor(Jahr))) +
  geom_point(position = position_jitterdodge(jitter.width = 0.2, dodge.width = 0.7),
             alpha = 0.3, size = 1) +
  stat_summary(fun = mean, geom = "crossbar", width = 0.6,
               position = position_dodge(width = 0.7)) +
  facet_wrap(~ Art, nrow = 1) +
  scale_colour_manual(values = c("2019" = "#7f8c8d", "2024" = "#d35400")) +
  labs(x = NULL, y = "Heuschrecken pro Flaeche und Besuch", colour = "Jahr",
       title = "2019 und 2024 im Vergleich") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

#
# F3
# 1. Welche Art hat in der Steppe zugelegt, welche abgenommen?
# 2. Ersetzen Sie fun = mean durch fun = median. Was aendert sich, und warum?
#
# --- 2.2 - Wo ist welche Art haeufig? (Farbe) ---
#
# Ein Farbfeld zeigt eine Tabelle von Mittelwerten auf einen Blick. Zuerst rechnet aggregate den Mittelwert pro Art, Lebensraum und Jahr: Aus ueber 3000 Zeilen werden 30.
#
mittel <- aggregate(Anzahl ~ Art + habitat.type + Jahr, data = beide, FUN = mean)
head(mittel)

#
ggplot(mittel, aes(x = habitat.type, y = Art, fill = Anzahl)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = round(Anzahl, 1))) +
  facet_wrap(~ Jahr) +
  scale_fill_gradient(low = "white", high = "#d35400") +
  labs(x = NULL, y = NULL, fill = "Mittel",
       title = "Calliptamus lebt vor allem in der Steppe") +
  theme_minimal() +
  theme(axis.text.y = element_text(face = "italic"), panel.grid = element_blank())

#
# F4
# Ersetzen Sie scale_fill_gradient(...) durch scale_fill_viridis_c(), dann durch scale_fill_viridis_c(option = "magma"). Welche Farbskala lesen Sie am leichtesten?
#
# --- 2.3 - Wo im Gebiet? (Koordinaten) ---
#
# Jede Flaeche hat Koordinaten (Xcoo, Ycoo). Damit wird aus der Tabelle eine Karte. Zuerst der Mittelwert pro Flaeche ueber die Besuche.
#
pro_flaeche <- aggregate(Anzahl ~ plot + Xcoo + Ycoo + habitat.type + Art + Jahr,
                         data = beide, FUN = mean)

welche <- "Calliptamus italicus"   # hier eine andere Art eintragen
karte <- pro_flaeche[pro_flaeche$Art == welche, ]

ggplot(karte, aes(x = Xcoo, y = Ycoo, size = Anzahl, colour = habitat.type)) +
  geom_point(alpha = 0.7) +
  facet_wrap(~ Jahr, ncol = 1) +
  scale_colour_manual(values = c(Aue = "#5dade2", Steppe = "#e5a50a", Wald = "#1e8449")) +
  scale_size_area(max_size = 8) +
  coord_equal() +
  labs(title = welche, colour = "Lebensraum", size = "Mittel") +
  theme_void() +
  theme(plot.title = element_text(face = "italic"))

#
# coord_equal() sorgt dafuer, dass 100 m nach Osten gleich lang sind wie 100 m nach Norden, wie auf einer Karte.
#
# F5
# Tragen Sie bei welche eine andere Art ein, z. B. "Sphingonotus caerulans". Wo lebt sie, und hat sich das von 2019 bis 2024 veraendert?
#
# --- 2.4 - Von der Standard- zur guten Abbildung (Thema) ---
#
# Dieselbe Frage zweimal. Zuerst, was ggplot von selbst macht. Dann dieselben Daten mit Titel als Aussage, Achsen in Worten und ruhigem Hintergrund.
#
steppe <- beide[beide$habitat.type == "Steppe", ]

ggplot(steppe, aes(x = Art, y = Anzahl, fill = factor(Jahr))) +
  geom_boxplot()

#
gut <- ggplot(steppe, aes(x = Art, y = Anzahl, fill = factor(Jahr))) +
  geom_boxplot(outlier.alpha = 0.3) +
  scale_fill_manual(values = c("2019" = "#bdc3c7", "2024" = "#d35400")) +
  coord_flip() +
  labs(title = "In der Steppe dominiert Calliptamus, 2019 wie 2024",
       x = NULL, y = "Heuschrecken pro Flaeche und Besuch", fill = "Jahr") +
  theme_minimal(base_size = 12) +
  theme(axis.text.y = element_text(face = "italic"))
gut

#
# coord_flip() dreht die Abbildung: Lange Artnamen stehen jetzt lesbar links.
#
# Speichern mit ggsave:
#
# ggsave("steppe.png", gut, width = 8, height = 4)

#
# F6
# Aendern Sie den Titel so, dass er Ihre Aussage sagt. Probieren Sie theme_classic() statt theme_minimal().
#
# ===========================================================================
# 3 - Ihre Abbildung (ca. 15 min)
# ===========================================================================
#
# Waehlen Sie eine Frage, machen Sie eine Abbildung, und schreiben Sie:
#
# - einen Titel, der die Aussage sagt,
# - einen Satz, was die Abbildung nicht zeigt.
#
# Speichern Sie sie mit ggsave und zeigen Sie sie der Assistenz.
#
# | Frage | Start |
# |---|---|
# | Moegen die blaufluegeligen Arten offenen Boden? | aes(x = soil, y = Anzahl) + geom_point() + facet_wrap(~ Art) |
# | Zaehlt man bei Hitze mehr? | aes(x = temp, y = Anzahl) + geom_smooth() |
# | Gibt es mehr Tiere, wo viel Gras ist? | aes(x = grass, y = Anzahl, colour = factor(Jahr)) |
# | Morgen oder Nachmittag? | Zeitpunkt 1 und 3 sind morgens, 2 und 4 nachmittags |
# | Ihre eigene Frage | |
#
# F7 - Ihre Abbildung
# "Die Abbildung zeigt ... . Sie zeigt nicht, ... ."
#


#
# Inspiration
# - R Graph Gallery (https://r-graph-gallery.com/): Hunderte Abbildungen, jede mit Code.
# - R Charts (https://r-charts.com/): nach Art der Abbildung sortiert.
# - ggplot2 Cheatsheet (https://rstudio.github.io/cheatsheets/html/data-visualization.html): alle Geometrien auf einer Seite.
#
# --- Bonus - zwei Abbildungen in einer ---
#
# Das Paket patchwork setzt Abbildungen mit + nebeneinander und mit / untereinander. Einmal install.packages("patchwork").
#
library(patchwork)
links <- ggplot(mittel[mittel$Jahr == 2024, ], aes(habitat.type, Art, fill = Anzahl)) +
  geom_tile() + scale_fill_viridis_c() + labs(x = NULL, y = NULL, title = "2024") + theme_minimal()
links + gut

#
# ---
#
# Daten: Feldpraktikum Conservation Biology, Universitaet Bern (Rottensand 2019 und 2024), mit freundlicher Genehmigung. Die Kuerzel der Beobachterinnen und Beobachter sind durch Teamcodes ersetzt.
#
