# Woche 13 - Notebook (nur R)
# Farbe und Form: beide Jahre Rottensand in einer Tabelle, fuenf Fragen mit Abbildungen, dann Ihre eigene
# In RStudio: Working Directory = Ordner dieser Datei, dann Zeile fuer Zeile ausfuehren.
# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.

# Letzte Woche haben Sie die Heuschrecken von 2024 geladen, in eine lange Tabelle gebracht und mit ggplot Schicht fuer Schicht eine Abbildung gebaut. Heute bekommen Sie beide Jahre, 2019 und 2024, fertig in einer Tabelle. Sie muessen nichts mehr umbauen. Sie stellen Fragen und beantworten jede mit einer Abbildung.
#
# Die Frage fuer heute: Leben die Arten 2024 noch dort, wo sie 2019 lebten? Und wie zeigt man das so, dass man es auf einen Blick sieht?
#
# Auftrag
#
# 1. Daten laden und anschauen (ca. 10 min).
# 2. Fuenf Fragen, fuenf Abbildungen (ca. 40 min). Machen Sie mindestens drei. Der Code steht schon da. Sie fuehren ihn aus, lesen die Abbildung und aendern eine Sache.
# 3. Ihre Abbildung (Rest der Zeit): eine eigene Frage, eine Abbildung, ein Titel, der die Aussage sagt.
#
# ===========================================================================
# 0 - Daten laden
# ===========================================================================
#
library(ggplot2)
list.files("data")

#
# Die Datei rottensand_2019_2024.csv gehoert in den Ordner data neben diesem Notebook (hier herunterladen (data/rottensand_2019_2024.csv)). Steht hier character(0): Session -> Set Working Directory -> To Source File Location (wie letzte Woche).
#
heu <- read.csv("data/rottensand_2019_2024.csv")
head(heu)
dim(heu)

#
# Eine Zeile ist: ein Jahr, eine Flaeche, ein Besuch, eine Art. Die Spalten heissen wie letzte Woche:
#
# | Spalte | Bedeutung |
# |---|---|
# | Jahr | 2019 oder 2024 |
# | plot, Xcoo, Ycoo | Nummer der Flaeche und ihre Koordinaten (Meter) |
# | habitat.type | Lebensraum: Aue, Steppe, Wald |
# | grass, soil | Gras und offener Boden auf der Flaeche (in %) |
# | Zeitpunkt, time, Tageszeit | Besuch 1 bis 4, Uhrzeit, Morgen oder Nachmittag |
# | temp | Temperatur beim Besuch (Grad C) |
# | Heuschrecken_Art, Anz_Beobachtungen | welche Art, wie viele Tiere gezaehlt |
#
table(heu$Jahr, heu$habitat.type)

#
# So entstand die Tabelle (zum Nachlesen)
#
# Fuer jedes Jahr dieselben Schritte wie letzte Woche: nur ganze Flaechen, eine Zeile pro Besuch, eine Zeile pro Art (pivot_longer). Dann die beiden Jahre untereinander gestapelt mit rbind. Das geht, weil beide Tabellen jetzt dieselben Spalten haben. Rhone und Flussbett gibt es nur 2024, darum fehlen sie.
#
# Zwei Fallen gab es dabei:
#
# - 2019 stehen die Spalten in anderer Reihenfolge. "Von temp1 bis ArgBru4" geht darum nicht, die Spalten werden mit Namen gewaehlt.
# - 2019 war Besuch 1 am Nachmittag, 2024 am Morgen. Die Tageszeit kommt darum aus der Uhrzeit (vor 12:45 Uhr ist Morgen).
#
# Der ganze Code steht auf GitHub (https://github.com/s-peischl/QuantiativeBiology_I/blob/main/scripts/make_rottensand_2019_2024.R). Das Herzstueck:
#
# lang19 <- lang_machen(roh19, 2019)   # Woche-12-Schritte als Funktion
# lang24 <- lang_machen(roh24, 2024)
# heu <- rbind(lang19, lang24)         # untereinander stapeln

#
# F1
#
# 1. Wie viele Zeilen hat heu? Wie viele Flaechen wurden 2019 in der Steppe besucht? (Teilen Sie die Zahl aus table durch 4 Besuche mal 5 Arten.)
# 2. Was zeigt table(heu$Jahr, heu$Tageszeit)?
#
# ===========================================================================
# 1 - Fuenf Fragen, fuenf Abbildungen
# ===========================================================================
#
# Jede Abbildung beantwortet eine Frage. Fuehren Sie den Code aus, beschreiben Sie in einem Satz, was Sie sehen, und aendern Sie dann eine Sache. Die Farben bleiben in allen Abbildungen gleich: 2019 grau, 2024 orange.
#
jahr_farben <- c("2019" = "#7f8c8d", "2024" = "#d35400")

#
# --- Frage 1 - Gab es 2024 mehr oder weniger Heuschrecken als 2019? ---
#
# Jeder Punkt ist eine Zaehlung. Der Strich ist der Mittelwert. Eine Facette pro Art.
#
ggplot(heu, aes(x = factor(Jahr), y = Anz_Beobachtungen, colour = factor(Jahr))) +
  geom_jitter(alpha = 0.3, width = 0.2) +
  stat_summary(fun = mean, geom = "crossbar", width = 0.6, colour = "black") +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  scale_colour_manual(values = jahr_farben, guide = "none") +
  labs(x = NULL, y = "Tiere pro Flaeche und Besuch") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic", size = 8))

#
# F2
#
# 1. Welche Art hat sich am staerksten veraendert?
# 2. Ersetzen Sie facet_wrap(~ Heuschrecken_Art, nrow = 1) durch facet_grid(habitat.type ~ Heuschrecken_Art). Jetzt gibt es eine Zeile pro Lebensraum. Gilt die Veraenderung ueberall?
#
# --- Frage 2 - Welche Art lebt in welchem Lebensraum? ---
#
# Balken zeigen den Mittelwert pro Lebensraum, die zwei Jahre nebeneinander. stat_summary rechnet den Mittelwert selbst.
#
ggplot(heu, aes(x = habitat.type, y = Anz_Beobachtungen, fill = factor(Jahr))) +
  stat_summary(fun = mean, geom = "col", position = "dodge") +
  facet_wrap(~ Heuschrecken_Art, nrow = 1) +
  scale_fill_manual(values = jahr_farben) +
  labs(x = NULL, y = "Mittel pro Flaeche und Besuch", fill = "Jahr") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic", size = 8),
        axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

#
# F3
#
# 1. Welche Art ist eine Steppen-Art? Gibt es eine Art, die vor allem in der Aue lebt?
# 2. Fuegen Sie scales = "free_y" in facet_wrap(...) ein: facet_wrap(~ Heuschrecken_Art, nrow = 1, scales = "free_y"). Was wird besser sichtbar, was wird schwerer zu vergleichen?
#
# --- Frage 3 - Wo im Gebiet lebt eine Art? ---
#
# Jede Flaeche hat Koordinaten. Damit wird aus der Tabelle eine Karte. Jeder Besuch ist ein Kreis; je groesser, desto mehr Tiere. Wo viermal gezaehlt wurde, liegen die Kreise uebereinander.
#
welche <- "Calliptamus italicus"   # hier eine andere Art eintragen
karte <- heu[heu$Heuschrecken_Art == welche, ]

ggplot(karte, aes(x = Xcoo, y = Ycoo, size = Anz_Beobachtungen)) +
  geom_point(alpha = 0.3, colour = "#d35400") +
  facet_wrap(~ Jahr, ncol = 1) +
  scale_size_area(max_size = 8) +
  coord_equal() +
  labs(title = welche, size = "Tiere") +
  theme_void() +
  theme(plot.title = element_text(face = "italic"))

#
# coord_equal() macht 100 m nach Osten gleich lang wie 100 m nach Norden, wie auf einer Karte.
#
# F4
#
# Tragen Sie bei welche eine andere Art ein, z. B. "Sphingonotus caerulans". Lebt sie am selben Ort wie 2019?
#
# --- Frage 4 - Mehr Tiere, wo viel Gras ist? ---
#
# Ein Streudiagramm mit einer Trendlinie: geom_smooth(method = "lm") legt eine Gerade durch die Punkte.
#
ggplot(heu, aes(x = grass, y = Anz_Beobachtungen, colour = factor(Jahr))) +
  geom_jitter(alpha = 0.3, width = 1, height = 0.2) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ Heuschrecken_Art, nrow = 1, scales = "free_y") +
  scale_colour_manual(values = jahr_farben) +
  labs(x = "Grasbedeckung (%)", y = "Tiere pro Flaeche und Besuch", colour = "Jahr") +
  theme_bw() +
  theme(strip.text = element_text(face = "italic", size = 8))

#
# F5
#
# 1. Ersetzen Sie x = grass durch x = soil (offener Boden in %) und passen Sie die Achse an. Welche Arten moegen offenen Boden?
# 2. Die Gerade steigt. Heisst das, dass Gras die Heuschrecken anzieht? Was koennte es sonst sein?
#
# --- Frage 5 - Zaehlt man am Morgen oder am Nachmittag mehr? ---
#
# Hier steht kein fertiger Code. Nehmen Sie den Code von Frage 1 und aendern Sie eine Sache: Auf die x-Achse kommt die Tageszeit statt das Jahr.
#
# Code von Frage 1 hierher kopieren und x = Tageszeit setzen:


#
# F6
#
# 1. Ist der Unterschied zwischen Morgen und Nachmittag groesser oder kleiner als der zwischen 2019 und 2024?
# 2. Warum ist das wichtig, wenn man zwei Jahre vergleicht?
#
# ===========================================================================
# 2 - Ihre Abbildung
# ===========================================================================
#
# Waehlen Sie eine Frage und machen Sie eine Abbildung. Starten Sie mit dem Code, der am besten passt, und aendern Sie ihn. Schreiben Sie dazu:
#
# - einen Titel, der die Aussage sagt (labs(title = "...")),
# - einen Satz, was die Abbildung nicht zeigt.
#
# | Frage | Start |
# |---|---|
# | Zaehlt man bei Hitze mehr? | Frage 4, mit x = temp |
# | Lebt eine Art im Wald anders als in der Steppe? | Frage 1 oder 2, nur eine Art: heu[heu$Heuschrecken_Art == "...", ] |
# | Wo liegen die Flaechen mit viel offenem Boden? | Frage 3, mit size = soil |
# | Ihre eigene Frage | |
#
# Hier Code einsetzen:


#
# Speichern Sie die Abbildung und zeigen Sie sie der Assistenz:
#
# ggsave("meine_abbildung.png", width = 8, height = 4)

#
# F7 - Ihre Abbildung
#
# "Die Abbildung zeigt ... . Sie zeigt nicht, ... ."
#
# Inspiration
#
# - R Graph Gallery (https://r-graph-gallery.com/): Hunderte Abbildungen, jede mit Code.
# - R Charts (https://r-charts.com/): nach Art der Abbildung sortiert.
# - ggplot2 Cheatsheet (https://rstudio.github.io/cheatsheets/html/data-visualization.html): alle Geometrien auf einer Seite.
#
# Daten: Feldpraktikum Conservation Biology, Universitaet Bern (Rottensand 2019 und 2024), mit freundlicher Genehmigung.
#
