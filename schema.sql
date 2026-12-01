-- Energa Mój Licznik — godzinowe zuzycie energii.
-- Uzycie: mysql energa < schema.sql
-- Kazdy wiersz = jedna godzina; ts_* = POCZATEK godziny (np. 14:00 = zuzycie 14:00-15:00).
-- Kluczem jest czas UTC, bo przy zmianie czasu na zimowy godzina 02:00 czasu polskiego wystepuje dwa razy.

CREATE TABLE IF NOT EXISTS `energa_hourly` (
  `ts_utc`     datetime NOT NULL,
  `ts_local`   datetime NOT NULL,
  `kwh_import` decimal(10,5) DEFAULT NULL,  -- A+  pobor z sieci
  `kwh_export` decimal(10,5) DEFAULT NULL,  -- A-  oddanie do sieci (PV), gdy ENERGA_EXPORT = true
  `zone`       tinyint       DEFAULT NULL,  -- strefa taryfy tej godziny wg Energa: 1 = szczytowa/dzienna, 2 = pozaszczytowa/nocna (G11: zawsze 1)
  PRIMARY KEY (`ts_utc`),
  KEY `idx_local` (`ts_local`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Aktualizacja tabeli z wersji bez stref (raz, potem ./history.sh od poczatku, zeby uzupelnic strefy):
-- ALTER TABLE energa_hourly ADD COLUMN `zone` tinyint DEFAULT NULL AFTER kwh_export;

-- Przyklad: zuzycie dzienne
-- SELECT DATE(ts_local) dzien, SUM(kwh_import) kwh FROM energa_hourly GROUP BY dzien ORDER BY dzien DESC;

-- Przyklad: zuzycie miesieczne w strefach (G12 / G12R / G12W)
-- SELECT DATE_FORMAT(ts_local, '%Y-%m') mies, zone, ROUND(SUM(kwh_import), 2) kwh
-- FROM energa_hourly GROUP BY mies, zone ORDER BY mies DESC, zone;
