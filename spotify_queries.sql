-- =====================================================================
-- Варіант 87 – Spotify. Запити до БД spotify_db (схема та дані: taras.sql)
-- Спершу виконайте taras.sql, далі:
-- =====================================================================
USE spotify_db;


-- ---------------------------------------------------------------------
-- 1) Пісні довші за 5 хвилин (300 с), випущені після 2020 року.
--    Дата випуску – у таблиці albums.
-- ---------------------------------------------------------------------
SELECT t.track_id,
       t.title,
       t.duration_seconds,
       a.title        AS album,
       a.release_date
FROM tracks t
JOIN albums a ON a.album_id = t.album_id
WHERE t.duration_seconds > 5 * 60
  AND a.release_date >= '2021-01-01';   -- "після 2020 року" = з 2021-01-01


-- ---------------------------------------------------------------------
-- 2) Кількість пісень у кожного виконавця.
--    LEFT JOIN, щоб виконавці без пісень теж потрапили у вибірку (з 0).
-- ---------------------------------------------------------------------
SELECT ar.artist_id,
       ar.name,
       COUNT(ta.track_id) AS tracks_count
FROM artists ar
LEFT JOIN track_artists ta ON ta.artist_id = ar.artist_id
GROUP BY ar.artist_id, ar.name
ORDER BY tracks_count DESC, ar.name;


-- ---------------------------------------------------------------------
-- 3) Лейбли, у яких середня тривалість пісень > 4 хвилин (240 с).
-- ---------------------------------------------------------------------
SELECT rl.label_id,
       rl.name,
       ROUND(AVG(t.duration_seconds), 1)        AS avg_seconds,
       ROUND(AVG(t.duration_seconds) / 60, 2)   AS avg_minutes
FROM record_labels rl
JOIN albums a ON a.label_id = rl.label_id
JOIN tracks t ON t.album_id = a.album_id
GROUP BY rl.label_id, rl.name
HAVING AVG(t.duration_seconds) > 4 * 60;


-- ---------------------------------------------------------------------
-- 4) Усі пісні з плейлиста(ів) користувача разом з виконавцем та альбомом.
--    Користувач задається в WHERE (тут 'taras_fok'); прибрати умову –
--    отримаємо дані по всіх користувачах.
--    GROUP_CONCAT збирає всіх виконавців треку в один рядок.
-- ---------------------------------------------------------------------
SELECT u.username,
       p.title                                         AS playlist,
       pt.position,
       t.title                                         AS track,
       GROUP_CONCAT(ar.name ORDER BY ar.name SEPARATOR ', ') AS artists,
       al.title                                        AS album
FROM users u
JOIN playlists p          ON p.user_id     = u.user_id
JOIN playlist_tracks pt   ON pt.playlist_id = p.playlist_id
JOIN tracks t             ON t.track_id    = pt.track_id
JOIN albums al            ON al.album_id   = t.album_id
JOIN track_artists ta     ON ta.track_id   = t.track_id
JOIN artists ar           ON ar.artist_id  = ta.artist_id
WHERE u.username = 'taras_fok'
GROUP BY u.username, p.playlist_id, p.title, pt.position, t.track_id, t.title, al.title
ORDER BY p.title, pt.position;


-- ---------------------------------------------------------------------
-- 5) Користувачі, які зараз слухають пісні виконавців,
--    що мають понад 10 пісень у базі.
--    Підзапит знаходить таких виконавців, зовнішній – їхніх слухачів
--    (is_playing = TRUE – музика справді грає, а не стоїть на паузі).
-- ---------------------------------------------------------------------
SELECT DISTINCT u.user_id,
       u.username,
       t.title  AS now_playing,
       ar.name  AS artist
FROM current_playback cp
JOIN users u          ON u.user_id   = cp.user_id
JOIN tracks t         ON t.track_id  = cp.track_id
JOIN track_artists ta ON ta.track_id = t.track_id
JOIN artists ar       ON ar.artist_id = ta.artist_id
WHERE cp.is_playing = TRUE
  AND ta.artist_id IN (SELECT artist_id
                       FROM track_artists
                       GROUP BY artist_id
                       HAVING COUNT(*) > 10);
