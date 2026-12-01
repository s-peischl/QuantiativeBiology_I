# Woche 13 - Notebook (nur R)
# Farbe und Form: 2019 dazu, untereinander und nebeneinander kombinieren, Werkstatt mit ggplot2
# In RStudio: Working Directory = weeks/week-13, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Letzte Woche haben Sie die Heuschrecken von 2024 in eine lange Tabelle gebracht und mit ggplot Schicht fuer Schicht eine Abbildung gebaut. Heute kommt 2019 dazu. Dafuer lernen Sie die zwei Arten, Tabellen zu kombinieren: untereinander und nebeneinander. Dann ist Werkstatt: viele Fragen, viele Abbildungen, und am Schluss Ihre eigene.
#
# Die Frage fuer heute: Leben die Arten 2024 noch dort, wo sie 2019 lebten? Und wie zeigt man das so, dass man es auf einen Blick sieht?
#
# Die Abbildungen. Die Art ist entweder eine Facette (ein Bild pro Art) oder eine Zeile. Lebensraeume: Aue, Steppe, Wald. Jahre: 2019 (grau) und 2024 (orange).
#
# Auftrag
#
# 1. Kombinieren an einer kleinen Tabelle (ca. 10 min): untereinander (rbind) und nebeneinander (merge).
# 2. Zwei Jahre, eine Tabelle (ca. 20 min): pruefen, eine Funktion fuer beide Jahre, dann stapeln und nebeneinanderlegen.
# 3. Werkstatt (ca. 30 min): sieben Abbildungen. Machen Sie mindestens vier. Bei jeder aendern Sie eine Schicht.
# 4. Ihre Abbildung (Rest der Zeit): eine Frage, eine Abbildung, ein Titel, der die Aussage sagt.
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
# 1 - Kombinieren an einer kleinen Tabelle
# ===========================================================================
#
# Zwei winzige Tabellen (Kursdaten, erfunden): dieselbe Art auf ein paar Flaechen, 2019 und 2024.
#
mini19 <- data.frame(plot = c(3, 5, 7),  Jahr = 2019, CalIta = c(8, 0, 2))
mini24 <- data.frame(plot = c(3, 7, 60), Jahr = 2024, CalIta = c(11, 1, 3))
mini19
mini24

#
# Flaeche 5 gibt es nur 2019, Flaeche 60 nur 2024. Die Flaechen 3 und 7 gibt es in beiden Jahren.
#
# --- Untereinander: rbind ---
#
# rbind (row bind) stapelt die Zeilen der zweiten Tabelle unter die erste. Die Spalte Jahr sagt, woher jede Zeile kommt.
#
rbind(mini19, mini24)

#
# Aus 3 und 3 Zeilen werden 6. Das geht nur, wenn beide Tabellen dieselben Spaltennamen haben. Sonst gibt es einen Fehler:
#
mini24_falsch <- data.frame(plot = c(3, 7, 60), Jahr = 2024, Calliptamus = c(11, 1, 3))
try(rbind(mini19, mini24_falsch))

#
# try faengt den Fehler ab, damit der Rest weiterlaeuft. Die Meldung names do not match heisst: Die Spalten heissen nicht gleich.
#
# --- Nebeneinander: merge ---
#
# merge legt Zeilen nebeneinander, die denselben Schluessel haben. Unser Schluessel ist die Flaechennummer plot.
#
merge(mini19, mini24, by = "plot", suffixes = c("_2019", "_2024"))

#
# - Nur Flaechen, die es in beiden Tabellen gibt, bleiben: 3 und 7.
# - Spalten, die in beiden Tabellen gleich heissen (Jahr, CalIta), bekommen eine Endung: _2019 und _2024.
#
# Will man alle Flaechen behalten, schreibt man all = TRUE. Wo eine Flaeche in einem Jahr fehlt, steht dann NA:
#
merge(mini19, mini24, by = "plot", suffixes = c("_2019", "_2024"), all = TRUE)

#
# Wann was?
#
# | Frage | Kombination |
# |---|---|
# | Ist Calliptamus in der Steppe haeufiger als im Wald, in beiden Jahren? | untereinander (rbind): eine lange Tabelle mit Spalte Jahr |
# | Hat eine Flaeche, die 2019 viele Tiere hatte, auch 2024 viele? | nebeneinander (merge): pro Flaeche eine Zeile mit 2019 und 2024 |
#
# F1
# 1. Wie viele Zeilen hat rbind(mini19, mini24), wie viele merge(mini19, mini24, by = "plot")? Warum?
# 2. Aendern Sie in mini24 die Flaeche 60 zu 5. Was aendert sich beim merge?
#
# ===========================================================================
# 2 - Zwei Jahre, eine Tabelle
# ===========================================================================
#
# --- Heissen die Dinge gleich? ---
#
# Bevor man zwei echte Tabellen zusammenlegt, prueft man, ob sie gleich aufgebaut sind. setdiff(a, b) zeigt, was in a steht, aber nicht in b.
#
setdiff(names(roh24), names(roh19))              # nur 2024
head(setdiff(names(roh19), names(roh24)), 12)    # nur 2019 (die ersten 12)

#
table(roh19$habitat.type[roh19$quarter == "tot"])
table(roh24$habitat.type[roh24$quarter == "tot"])

#
# Und eine Falle: Die Besuche wurden 2019 in anderer Reihenfolge gemacht. Schauen Sie die Uhrzeit (time1 bis time4) der ersten paar Flaechen an:
#
roh19[roh19$quarter == "tot", c("plot", "time1", "time2", "time3", "time4")][1:4, ]
roh24[roh24$quarter == "tot", c("plot", "time1", "time2", "time3", "time4")][1:4, ]

#
# 2024 waren die Besuche 1 und 3 am Morgen, 2019 am Nachmittag. Darum bestimmen wir die Tageszeit heute aus der Uhrzeit und nicht aus der Nummer des Besuchs.
#
# F2
# 1. Welche Tiere wurden 2024 gezaehlt, aber 2019 nicht? (Tipp: Liz, ArgBru.)
# 2. Welche Lebensraeume gibt es nur 2024?
# 3. Letzte Woche stand cols = temp1:ArgBru4, also "alle Spalten von temp1 bis ArgBru4". Warum geht das fuer 2019 nicht?
#
# --- Eine Funktion fuer beide Jahre ---
#
# Fuer 2019 braeuchten wir dieselben Schritte wie letzte Woche noch einmal. Statt den Code zu kopieren, packen wir ihn in eine Funktion (wie next_N in Woche 2). Ein Fehler wird dann einmal korrigiert, und beide Jahre sind korrigiert.
#
# Neu sind zwei Dinge:
#
# 1. Wir waehlen die Spalten mit Namen aus, statt "von ... bis". So passt die Funktion zu beiden Dateien.
# 2. Die Tageszeit kommt aus der Uhrzeit: "09h25" wird zu 9 Uhr 25. Die Morgenrunde dauerte bis etwa 12:30, die Nachmittagsrunde begann fruehestens um 12:55. Wir trennen darum bei 12:45. Einmal steht uebrigens "10H25" mit grossem H: Auch das faengt der Code ab ([hH] heisst "h oder H").
#
arten <- c("OedGer", "CalIta", "OedCae", "SphCae", "PlaAlb")
artnamen <- c("Oedipoda germanica", "Calliptamus italicus", "Oedipoda caerulescens",
              "Sphingonotus caerulans", "Platycleis albopunctata")

lang_machen <- function(roh, jahr) {
  # 1. nur ganze, besuchte Flaechen (wie Woche 12)
  tot <- roh[roh$quarter == "tot" & !is.na(roh$observ1), ]
  # 2. die Spalten pro Besuch, mit Namen: temp1 ... temp4, time1 ... PlaAlb4
  pro_besuch <- c("temp", "time", "observ", arten)
  spalten <- paste0(rep(pro_besuch, each = 4), 1:4)
  tot <- tot[, c("plot", "Xcoo", "Ycoo", "habitat.type", "grass", "soil", spalten)]
  # 3. eine Zeile pro Besuch, dann eine Zeile pro Art (wie Woche 12)
  lang <- pivot_longer(tot, cols = all_of(spalten),
                       names_to = c(".value", "Zeitpunkt"), names_pattern = "(.*?)(\\d+)$")
  lang <- lang[!is.na(lang$observ), ]
  lang <- pivot_longer(lang, cols = all_of(arten),
                       names_to = "Art", values_to = "Anzahl")
  # 4. Tageszeit aus der Uhrzeit: vor dem "h" die Stunde, danach die Minuten
  stunde <- as.numeric(sub("[hH].*", "", lang$time))
  minute <- as.numeric(sub(".*[hH]", "", lang$time))
  lang$Tageszeit <- ifelse(stunde + minute / 60 < 12.75, "Morgen", "Nachmittag")
  # 5. schoene Namen und das Jahr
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
table(lang19$Zeitpunkt, lang19$Tageszeit)   # 2019: Besuch 1 und 3 am Nachmittag

#
# --- Untereinander: beide Jahre in einer Tabelle ---
#
# Beide Tabellen haben jetzt dieselben Spalten, also geht rbind.
#
beide <- rbind(lang19, lang24)
beide <- beide[beide$habitat.type %in% c("Aue", "Steppe", "Wald"), ]   # Lebensraeume, die es in beiden Jahren gibt
dim(beide)
table(beide$Jahr, beide$habitat.type)

#
# F3
# Was ist in beide eine Zeile? Warum lassen wir Rhone und Flussbett weg?
#
# --- Nebeneinander: dieselbe Flaeche, zwei Jahre ---
#
# Fuer die Frage "Hat eine Flaeche 2024 so viele Tiere wie 2019?" brauchen wir pro Flaeche eine Zeile mit beiden Jahren. Zuerst der Mittelwert ueber die vier Besuche, pro Flaeche, Art und Jahr. aggregate rechnet das:
#
pro_flaeche <- aggregate(Anzahl ~ plot + Xcoo + Ycoo + Art + Jahr, data = beide, FUN = mean)
head(pro_flaeche)

#
# Dann die zwei Jahre nebeneinander. Der Schluessel ist jetzt Flaeche und Art zusammen:
#
v19 <- pro_flaeche[pro_flaeche$Jahr == 2019, c("plot", "Art", "Anzahl")]
v24 <- pro_flaeche[pro_flaeche$Jahr == 2024, c("plot", "Xcoo", "Ycoo", "Art", "Anzahl")]
nebeneinander <- merge(v19, v24, by = c("plot", "Art"), suffixes = c("_2019", "_2024"))
head(nebeneinander)
length(unique(nebeneinander$plot))   # Flaechen in beiden Jahren

#
ggplot(nebeneinander, aes(x = Anzahl_2019, y = Anzahl_2024)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
  geom_point(alpha = 0.6, colour = "#d35400") +
  facet_wrap(~ Art, nrow = 1, scales = "free") +
  labs(x = "2019 (Mittel pro Besuch)", y = "2024 (Mittel pro Besuch)",
       title = "Gleiche Flaeche, zwei Jahre") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic"))

#
# Auf der gestrichelten Linie waere 2024 genau gleich wie 2019. Punkte darueber: 2024 mehr.
#
# F4
# 1. Wie viele Flaechen gibt es in beiden Jahren? Wie viele fehlen in einem der Jahre?
# 2. Liegen die Punkte nahe an der Linie? Was heisst das fuer eine Art, die in einem Jahr viel und im anderen wenig gezaehlt wurde?
#
# ===========================================================================
# 3 - Werkstatt: sieben Fragen, sieben Abbildungen
# ===========================================================================
#
# Jede Abbildung beantwortet eine Frage. Bei jeder Aufgabe aendern Sie eine Schicht (Emmas Bild aus den Folien). Machen Sie mindestens vier.
#
# --- 3.1 - Hat sich etwas veraendert? (Geometrie und Statistik) ---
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
# F5
# Ersetzen Sie fun = mean durch fun = median. Was aendert sich, und warum?
#
# --- 3.2 - Wo ist welche Art haeufig? (Farbe) ---
#
# Ein Farbfeld zeigt eine Tabelle von Mittelwerten auf einen Blick.
#
mittel <- aggregate(Anzahl ~ Art + habitat.type + Jahr, data = beide, FUN = mean)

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
# F6
# Ersetzen Sie scale_fill_gradient(...) durch scale_fill_viridis_c(), dann durch scale_fill_viridis_c(option = "magma"). Welche Farbskala lesen Sie am leichtesten?
#
# --- 3.3 - Wo im Gebiet? (Koordinaten) ---
#
# Jede Flaeche hat Koordinaten (Xcoo, Ycoo). Damit wird aus der Tabelle eine Karte.
#
welche <- "Calliptamus italicus"   # hier eine andere Art eintragen
karte <- pro_flaeche[pro_flaeche$Art == welche, ]

ggplot(karte, aes(x = Xcoo, y = Ycoo, size = Anzahl)) +
  geom_point(alpha = 0.6, colour = "#d35400") +
  facet_wrap(~ Jahr, ncol = 1) +
  scale_size_area(max_size = 8) +
  coord_equal() +
  labs(title = welche, size = "Mittel") +
  theme_void() +
  theme(plot.title = element_text(face = "italic"))

#
# coord_equal() sorgt dafuer, dass 100 m nach Osten gleich lang sind wie 100 m nach Norden, wie auf einer Karte.
#
# F7
# Tragen Sie bei welche eine andere Art ein, z. B. "Sphingonotus caerulans". Wo lebt sie?
#
# --- 3.4 - Gekommen, geblieben, verschwunden? (Daten nebeneinander) ---
#
# Mit der Tabelle nebeneinander sieht man fuer jede Flaeche, ob eine Art 2019 und 2024 da war.
#
welche <- "Sphingonotus caerulans"   # hier eine andere Art eintragen
d <- nebeneinander[nebeneinander$Art == welche, ]

vorher  <- d$Anzahl_2019 > 0
nachher <- d$Anzahl_2024 > 0
d$Status <- ifelse(vorher & nachher, "geblieben",
            ifelse(nachher, "neu",
            ifelse(vorher, "verschwunden", "nie gesehen")))
d$Status <- factor(d$Status, levels = c("neu", "geblieben", "verschwunden", "nie gesehen"))
table(d$Status)

ggplot(d, aes(x = Xcoo, y = Ycoo, fill = Status)) +
  geom_point(shape = 21, size = 3.5, colour = "grey40") +
  scale_fill_manual(values = c(neu = "#28b463", geblieben = "#2471a3",
                               verschwunden = "#cb4335", "nie gesehen" = "grey90")) +
  coord_equal() +
  labs(title = paste(welche, ": 2019 und 2024"), fill = NULL) +
  theme_void() +
  theme(plot.title = element_text(face = "italic"))

#
# F8
# Versuchen Sie eine andere Art. Ist eine Flaeche "neu", heisst das sicher, dass die Art 2019 dort nicht lebte? (Tipp: Woche 9, Zaehlen ist eine Stichprobe.)
#
# --- 3.5 - Mehr Tiere, wo viel Gras ist? (Statistik) ---
#
# Ein Streudiagramm mit einer Trendlinie: geom_smooth(method = "lm") legt eine Gerade durch die Punkte.
#
gras <- aggregate(Anzahl ~ plot + grass + Art + Jahr, data = beide, FUN = mean)

ggplot(gras, aes(x = grass, y = Anzahl, colour = factor(Jahr))) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ Art, nrow = 1, scales = "free_y") +
  scale_colour_manual(values = c("2019" = "#7f8c8d", "2024" = "#d35400")) +
  labs(x = "Grasbedeckung (%)", y = "Mittel pro Besuch", colour = "Jahr") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic"))

#
# F9
# Ersetzen Sie grass (zweimal!) durch soil (offener Boden in %). Welche Arten moegen offenen Boden?
#
# --- 3.6 - Morgen oder Nachmittag? (Geometrie) ---
#
ggplot(beide, aes(x = Tageszeit, y = Anzahl, fill = Tageszeit)) +
  geom_boxplot(outlier.alpha = 0.3) +
  facet_grid(Jahr ~ Art) +
  scale_fill_manual(values = c(Morgen = "#f7dc6f", Nachmittag = "#e67e22"), guide = "none") +
  labs(x = NULL, y = "Heuschrecken pro Flaeche und Besuch") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic", size = 8))

#
# F10
# Ersetzen Sie geom_boxplot(outlier.alpha = 0.3) durch geom_violin(). Was zeigt eine Violine, was eine Box?
#
# --- 3.7 - Von der Standard- zur guten Abbildung (Thema) ---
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
# F11
# Aendern Sie den Titel so, dass er Ihre Aussage sagt. Probieren Sie theme_classic() statt theme_minimal().
#
# ===========================================================================
# 4 - Ihre Abbildung
# ===========================================================================
#
# Waehlen Sie eine Frage, machen Sie eine Abbildung, und schreiben Sie:
#
# - einen Titel, der die Aussage sagt,
# - einen Satz, was die Abbildung nicht zeigt.
#
# Speichern Sie sie mit ggsave und zeigen Sie sie der Assistenz.
#
# | Frage | Tabelle | Start |
# |---|---|---|
# | Zaehlt man bei Hitze mehr? | beide | aes(x = temp, y = Anzahl) + geom_smooth() |
# | Welche Art hat am meisten zugelegt? | nebeneinander | aes(x = Art, y = Anzahl_2024 - Anzahl_2019) + geom_boxplot() |
# | Wo sind die Flaechen, die nur ein Jahr besucht wurden? | pro_flaeche | Karte wie 3.3, Farbe = factor(Jahr) |
# | Ihre eigene Frage | | |
#
# F12 - Ihre Abbildung
# "Die Abbildung zeigt ... . Sie zeigt nicht, ... ."
#
# Hier Code einsetzen:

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
