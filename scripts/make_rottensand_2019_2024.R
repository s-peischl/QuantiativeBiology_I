# Fertige lange Tabelle 2019 + 2024 fuer Woche 13.
# Aufruf aus dem Projektordner: Rscript scripts/make_rottensand_2019_2024.R
# Liest:    weeks/week-12/data/rottensand_2019.csv, rottensand_2024.csv
# Schreibt: weeks/week-13/data/rottensand_2019_2024.csv
# Dieselben Schritte wie im Notebook von Woche 12, fuer beide Jahre, dann rbind.
library(tidyr)

arten <- c("OedGer", "CalIta", "OedCae", "SphCae", "PlaAlb")
artnamen <- c("Oedipoda germanica", "Calliptamus italicus", "Oedipoda caerulescens",
              "Sphingonotus caerulans", "Platycleis albopunctata")

lang_machen <- function(roh, jahr) {
  # 1. nur ganze, besuchte Flaechen (wie Woche 12)
  tot <- roh[roh$quarter == "tot" & !is.na(roh$observ1), ]
  # 2. Spalten pro Besuch mit Namen waehlen: 2019 stehen sie in anderer Reihenfolge
  spalten <- paste0(rep(c("temp", "time", arten), each = 4), 1:4)
  tot <- tot[, c("plot", "Xcoo", "Ycoo", "habitat.type", "grass", "soil", spalten)]
  # 3. eine Zeile pro Besuch, dann eine Zeile pro Art (wie Woche 12)
  lang <- pivot_longer(tot, cols = all_of(spalten),
                       names_to = c(".value", "Zeitpunkt"), names_pattern = "(.*?)(\\d+)$")
  lang <- lang[!is.na(lang$time), ]
  lang <- pivot_longer(lang, cols = all_of(arten),
                       names_to = "Heuschrecken_Art", values_to = "Anz_Beobachtungen")
  # 4. Tageszeit aus der Uhrzeit ("09h25", einmal "10H25"): 2019 war Besuch 1
  #    am Nachmittag, 2024 am Morgen. Morgenrunde bis ca. 12:30, Nachmittag ab 12:55.
  stunde <- as.numeric(sub("[hH].*", "", lang$time))
  minute <- as.numeric(sub(".*[hH]", "", lang$time))
  lang$Tageszeit <- ifelse(stunde + minute / 60 < 12.75, "Morgen", "Nachmittag")
  # 5. Namen wie in Woche 12, und das Jahr
  lang$Heuschrecken_Art <- artnamen[match(lang$Heuschrecken_Art, arten)]
  lang$habitat.type <- c(alluvial = "Aue", steppe = "Steppe", forest = "Wald",
                         rhone = "Rhone", riverbed = "Flussbett")[lang$habitat.type]
  lang$Jahr <- jahr
  as.data.frame(lang)
}

roh19 <- read.csv("weeks/week-12/data/rottensand_2019.csv")
roh24 <- read.csv("weeks/week-12/data/rottensand_2024.csv")
beide <- rbind(lang_machen(roh19, 2019), lang_machen(roh24, 2024))
# nur Lebensraeume, die es in beiden Jahren gibt
beide <- beide[beide$habitat.type %in% c("Aue", "Steppe", "Wald"), ]
beide <- beide[, c("Jahr", "plot", "Xcoo", "Ycoo", "habitat.type", "grass", "soil",
                   "Zeitpunkt", "time", "Tageszeit", "temp",
                   "Heuschrecken_Art", "Anz_Beobachtungen")]
write.csv(beide, "weeks/week-13/data/rottensand_2019_2024.csv", row.names = FALSE)
print(dim(beide))
print(table(beide$Jahr, beide$habitat.type) / 5)
print(table(beide$Jahr, beide$Tageszeit) / 5)
