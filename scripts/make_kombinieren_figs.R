# Diagramme zu rbind und merge fuer Woche 13 (Folien und Notebook).
# Aufruf aus dem Projektordner: Rscript scripts/make_kombinieren_figs.R
# Ergebnis: pics/kombinieren/*.png
library(ggplot2)

blau   <- "#aed6f1"   # Tabelle A / Tag 1
orange <- "#f5cba7"   # Tabelle B / Tag 2
grau   <- "#e5e7e9"   # Kopfzeile
gruen  <- "#a9dfbf"   # passender Schluessel
rot    <- "#f1948a"   # Problem
dunkel <- "#2c3e50"
B <- 1.9              # Breite einer Spalte

# Eine Tabelle als Kacheln: werte = Matrix (Zeilen x Spalten), kopf = Spaltennamen
tabelle <- function(kopf, werte, x0, y0, fills) {
  nz <- nrow(werte); ns <- ncol(werte)
  kz <- data.frame(x = x0 + (seq_len(ns) - 1) * B, y = y0, label = kopf, fill = grau,
                   bold = TRUE, alpha = 1)
  z <- expand.grid(i = seq_len(nz), j = seq_len(ns))
  zz <- data.frame(x = x0 + (z$j - 1) * B, y = y0 - z$i,
                   label = werte[cbind(z$i, z$j)], fill = fills[cbind(z$i, z$j)],
                   bold = FALSE, alpha = 1)
  rbind(kz, zz)
}
farben <- function(nz, spalten) matrix(rep(spalten, each = nz), nrow = nz)

zeichne <- function(d, titel, pfeil, notiz = NULL, xlim, ylim) {
  p <- ggplot(d, aes(x, y)) +
    geom_tile(aes(fill = fill, alpha = alpha), colour = "white", linewidth = 1.2,
              width = B * 0.96, height = 0.9) +
    geom_text(aes(label = label, fontface = ifelse(bold, "bold", "plain"), alpha = alpha),
              size = 5.4, colour = dunkel) +
    geom_text(data = titel, aes(x, y, label = label), size = 5.6, fontface = "bold",
              colour = dunkel, hjust = 0) +
    geom_segment(data = pfeil, aes(x = x, y = y, xend = xend, yend = yend),
                 arrow = arrow(length = unit(0.3, "cm"), type = "closed"),
                 linewidth = 1.1, colour = dunkel) +
    scale_fill_identity() + scale_alpha_identity() +
    coord_equal(xlim = xlim, ylim = ylim, clip = "off") +
    theme_void() + theme(plot.margin = margin(8, 8, 8, 8))
  if (!is.null(notiz)) p <- p + geom_text(data = notiz, aes(x, y, label = label),
                                          size = 4.5, colour = "#c0392b", lineheight = 0.9)
  p
}

dir.create("pics/kombinieren", showWarnings = FALSE, recursive = TRUE)
speichern <- function(p, name, w, h) ggsave(file.path("pics/kombinieren", name), p,
                                            width = w, height = h, dpi = 150, bg = "white")

# ---- 1 rbind: zwei Tage untereinander -----------------------------------------
kopf <- c("Flaeche", "Tag", "Anzahl")
t1 <- matrix(c("A", "1", "4",  "B", "1", "0",  "C", "1", "2"), ncol = 3, byrow = TRUE)
t2 <- matrix(c("A", "2", "6",  "B", "2", "1",  "C", "2", "3"), ncol = 3, byrow = TRUE)
d <- rbind(tabelle(kopf, t1, 0, 8, farben(3, rep(blau, 3))),
           tabelle(kopf, t2, 0, 2.5, farben(3, rep(orange, 3))),
           tabelle(kopf, rbind(t1, t2), 9, 7.25,
                   rbind(farben(3, rep(blau, 3)), farben(3, rep(orange, 3)))))
titel <- data.frame(x = c(-0.9, -0.9, 8.1), y = c(9, 3.5, 8.25),
                    label = c("Tag 1", "Tag 2", "rbind(tag1, tag2)"))
pfeil <- data.frame(x = 5, y = 4.75, xend = 7.8, yend = 4.75)
speichern(zeichne(d, titel, pfeil, xlim = c(-1, 13.5), ylim = c(-1, 9.4)), "rbind.png", 8.5, 6.5)

# ---- gemeinsame Hefte fuer merge ------------------------------------------------
kA <- c("ID", "Art"); kB <- c("ID", "Gewicht"); kE <- c("ID", "Art", "Gewicht")
hA <- matrix(c("1", "Maus", "2", "Maus", "3", "Igel"), ncol = 2, byrow = TRUE)
hB <- matrix(c("2", "21 g", "3", "750 g", "4", "18 g"), ncol = 2, byrow = TRUE)
xB <- 4.8; xE <- 12.5
pfeil <- data.frame(x = 8.4, y = 4, xend = 11.2, yend = 4)
titel_ab <- function(rechts) data.frame(x = c(-0.9, xB - 0.9, xE - 0.9), y = c(7, 7, 7),
                                        label = c("Heft A", "Heft B", rechts))
lim_x <- c(-1, xE + 2 * B + 1.2); lim_y <- c(1.2, 7.4)

# ---- 2 merge: nur passende Schluessel -------------------------------------------
fA <- farben(3, c(grau, blau)); fA[2:3, 1] <- gruen
fB <- farben(3, c(grau, orange)); fB[1:2, 1] <- gruen
res <- matrix(c("2", "Maus", "21 g", "3", "Igel", "750 g"), ncol = 3, byrow = TRUE)
d <- rbind(tabelle(kA, hA, 0, 6, fA), tabelle(kB, hB, xB, 6, fB),
           tabelle(kE, res, xE, 6, farben(2, c(gruen, blau, orange))))
d$alpha[d$x %in% c(0, B) & d$y == 5] <- 0.3
d$alpha[d$x %in% c(xB, xB + B) & d$y == 3] <- 0.3
notiz <- data.frame(x = c(B / 2, xB + B / 2), y = c(1.8, 1.8),
                    label = c("ID 1 nur in A:\nfaellt weg", "ID 4 nur in B:\nfaellt weg"))
speichern(zeichne(d, titel_ab('merge(A, B, by = "ID")'), pfeil, notiz, lim_x, lim_y),
          "merge.png", 10, 4.6)

# ---- 3 merge mit all = TRUE ------------------------------------------------------
res_all <- matrix(c("1", "Maus", "NA", "2", "Maus", "21 g", "3", "Igel", "750 g", "4", "NA", "18 g"),
                  ncol = 3, byrow = TRUE)
f_all <- farben(4, c(grau, blau, orange)); f_all[res_all == "NA"] <- "white"
d <- rbind(tabelle(kA, hA, 0, 6, farben(3, c(grau, blau))), tabelle(kB, hB, xB, 6, farben(3, c(grau, orange))),
           tabelle(kE, res_all, xE, 6, f_all))
speichern(zeichne(d, titel_ab('merge(..., all = TRUE)'), pfeil, xlim = lim_x, ylim = lim_y),
          "merge_all.png", 10, 4.6)

# ---- 4 Falle: Schluessel doppelt -----------------------------------------------
hA2 <- matrix(c("2", "Maus", "2", "Igel", "3", "Igel"), ncol = 2, byrow = TRUE)
fA2 <- farben(3, c(grau, blau)); fA2[1:2, 1] <- rot
res2 <- matrix(c("2", "Maus", "21 g", "2", "Igel", "21 g", "3", "Igel", "750 g"), ncol = 3, byrow = TRUE)
f2 <- farben(3, c(grau, blau, orange)); f2[1:2, 1] <- rot
d <- rbind(tabelle(kA, hA2, 0, 6, fA2), tabelle(kB, hB, xB, 6, farben(3, c(grau, orange))),
           tabelle(kE, res2, xE, 6, f2))
d$alpha[d$x %in% c(xB, xB + B) & d$y == 3] <- 0.3
titel <- data.frame(x = c(-0.9, xB - 0.9, xE - 0.9), y = c(7, 7, 7),
                    label = c("Heft A: ID 2 doppelt", "Heft B", "Ergebnis"))
notiz <- data.frame(x = xE + B, y = 1.8, label = "21 g steht jetzt zweimal")
speichern(zeichne(d, titel, pfeil, notiz, lim_x, lim_y), "merge_doppelt.png", 10, 4.6)
cat("ok\n")

# Weissen Rand abschneiden (Python, PIL):
# python3 -c "from PIL import Image, ImageOps; import glob; [Image.open(f).convert('RGB').crop(ImageOps.invert(Image.open(f).convert('RGB')).getbbox()).save(f) for f in glob.glob('pics/kombinieren/*.png')]"
