-- Створення та вибір бази даних
DROP DATABASE IF EXISTS spotify_db;
CREATE DATABASE spotify_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE spotify_db;

-- 1. Музичні лейбли
CREATE TABLE record_labels (
    label_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    country VARCHAR(100),
    established_year INT,
    CONSTRAINT uq_record_label_name UNIQUE (name)
) ENGINE=InnoDB;

-- 2. Жанри
CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    description TEXT,
    CONSTRAINT uq_genre_name UNIQUE (name)
) ENGINE=InnoDB;

-- 3. Виконавці
CREATE TABLE artists (
    artist_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    country VARCHAR(100),
    bio TEXT,
    monthly_listeners BIGINT DEFAULT 0
) ENGINE=InnoDB;

-- 4. Альбоми
CREATE TABLE albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_date DATE NOT NULL,
    album_type ENUM('Album', 'Single', 'EP') NOT NULL DEFAULT 'Album',
    label_id INT,
    CONSTRAINT fk_albums_label FOREIGN KEY (label_id) 
        REFERENCES record_labels(label_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. Пісні (Треки)
CREATE TABLE tracks (
    track_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(250) NOT NULL,
    duration_seconds INT NOT NULL,
    isrc_code VARCHAR(15) NOT NULL,
    album_id INT NOT NULL,
    genre_id INT,
    play_count BIGINT DEFAULT 0,
    CONSTRAINT uq_track_isrc UNIQUE (isrc_code),
    CONSTRAINT fk_tracks_album FOREIGN KEY (album_id) 
        REFERENCES albums(album_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_tracks_genre FOREIGN KEY (genre_id) 
        REFERENCES genres(genre_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6. Зв'язок Треки-Виконавці (M:N)
CREATE TABLE track_artists (
    track_id INT NOT NULL,
    artist_id INT NOT NULL,
    role ENUM('Primary', 'Featured', 'Producer') DEFAULT 'Primary',
    PRIMARY KEY (track_id, artist_id),
    CONSTRAINT fk_ta_track FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ta_artist FOREIGN KEY (artist_id) 
        REFERENCES artists(artist_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 7. Користувачі
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(80) NOT NULL,
    email VARCHAR(150) NOT NULL,
    subscription_plan ENUM('Free', 'Premium', 'Family', 'Student') DEFAULT 'Free',
    country VARCHAR(100) DEFAULT 'Ukraine',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_user_username UNIQUE (username),
    CONSTRAINT uq_user_email UNIQUE (email)
) ENGINE=InnoDB;

-- 8. Плейлисти
CREATE TABLE playlists (
    playlist_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description VARCHAR(255),
    is_public BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_id INT NOT NULL,
    CONSTRAINT fk_playlists_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 9. Треки в плейлистах (M:N)
CREATE TABLE playlist_tracks (
    playlist_id INT NOT NULL,
    track_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    position INT NOT NULL,
    PRIMARY KEY (playlist_id, track_id),
    CONSTRAINT fk_pt_playlist FOREIGN KEY (playlist_id) 
        REFERENCES playlists(playlist_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pt_track FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 10. Пристрої користувачів
CREATE TABLE devices (
    device_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    device_name VARCHAR(100) NOT NULL,
    device_type ENUM('Smartphone', 'Desktop', 'Tablet', 'SmartSpeaker', 'TV') NOT NULL,
    is_active BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_devices_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 11. Поточне відтворення (What the user is listening to right now)
CREATE TABLE current_playback (
    playback_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    track_id INT NOT NULL,
    device_id INT,
    progress_seconds INT DEFAULT 0,
    is_playing BOOLEAN DEFAULT TRUE,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_playback_user UNIQUE (user_id),
    CONSTRAINT fk_playback_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_playback_track FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_playback_device FOREIGN KEY (device_id) 
        REFERENCES devices(device_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Додаткові індекси (як мінімум 3 згідно з вимогами)
CREATE INDEX idx_tracks_title ON tracks(title);
CREATE INDEX idx_artists_name ON artists(name);
CREATE INDEX idx_albums_release_date ON albums(release_date);
CREATE INDEX idx_playlists_title ON playlists(title);


-- ========================================================
-- НАПОВНЕННЯ ТЕСТОВИМИ ДАНИМИ (по 5-10 записів на таблицю)
-- ========================================================

-- 1. record_labels (5 записів)
INSERT INTO record_labels (name, country, established_year) VALUES
('Universal Music Group', 'USA', 1934),
('Sony Music Entertainment', 'USA', 1929),
('Warner Music Group', 'USA', 1958),
('Enko', 'Ukraine', 2020),
('Moon Records', 'Ukraine', 1997);

-- 2. genres (6 записів)
INSERT INTO genres (name, description) VALUES
('Hip-Hop', 'Urban music focusing on rhythmic beats and rhyming'),
('Rock', 'Classic and contemporary rock rhythms and electric guitars'),
('Pop', 'Mainstream popular music with catchy melodies'),
('Electronic', 'Synthesizer and digital production driven tracks'),
('Indie', 'Independent and alternative music'),
('Folk', 'Traditional ethnic musical motifs combined with modern sounds');

-- 3. artists (6 записів)
INSERT INTO artists (name, country, bio, monthly_listeners) VALUES
('The Weeknd', 'Canada', 'Canadian singer, songwriter, and record producer', 105000000),
('Daft Punk', 'France', 'Legendary French electronic music duo', 25000000),
('Kalush Orchestra', 'Ukraine', 'Ukrainian folk-hip-hop band, Eurovision 2022 winners', 3200000),
('Linkin Park', 'USA', 'Iconic alternative rock and nu-metal band', 42000000),
('Dua Lipa', 'UK', 'English and Albanian pop superstar', 78000000),
('Okean Elzy', 'Ukraine', 'Famous Ukrainian rock band led by Svyatoslav Vakarchuk', 1900000);

-- 4. albums (6 записів)
INSERT INTO albums (title, release_date, album_type, label_id) VALUES
('After Hours', '2020-03-20', 'Album', 1),
('Random Access Memories', '2013-05-17', 'Album', 2),
('Stefania', '2022-02-07', 'Single', 4),
('Meteora', '2003-03-25', 'Album', 3),
('Future Nostalgia', '2020-03-27', 'Album', 3),
('Zemlya', '2013-05-15', 'Album', 5);

-- 5. tracks (8 записів)
INSERT INTO tracks (title, duration_seconds, isrc_code, album_id, genre_id, play_count) VALUES
('Blinding Lights', 200, 'USUG12000412', 1, 3, 4200000000),
('Save Your Tears', 215, 'USUG12000415', 1, 3, 1900000000),
('Get Lucky', 369, 'FRZ031300001', 2, 4, 1100000000),
('Instant Crush', 337, 'FRZ031300005', 2, 4, 650000000),
('Stefania', 179, 'UAEN12200001', 3, 6, 95000000),
('Numb', 187, 'USWB10300045', 4, 2, 1750000000),
('Levitating', 203, 'GBAHT2000123', 5, 3, 2100000000),
('Obimy', 224, 'UAMO11300021', 6, 2, 120000000);

-- 6. track_artists (8 записів)
INSERT INTO track_artists (track_id, artist_id, role) VALUES
(1, 1, 'Primary'),
(2, 1, 'Primary'),
(3, 2, 'Primary'),
(4, 2, 'Primary'),
(5, 3, 'Primary'),
(6, 4, 'Primary'),
(7, 5, 'Primary'),
(8, 6, 'Primary');

-- 7. users (5 записів)
INSERT INTO users (username, email, subscription_plan, country) VALUES
('taras_fok', 'taras.f@gmail.com', 'Premium', 'Ukraine'),
('alex_dev', 'alex.developer@tech.io', 'Free', 'Poland'),
('olena_m', 'olena.music@ukr.net', 'Student', 'Ukraine'),
('john_doe', 'john.doe@example.com', 'Family', 'USA'),
('marta_k', 'marta.koval@gmail.com', 'Premium', 'Ukraine');

-- 8. playlists (5 записів)
INSERT INTO playlists (title, description, is_public, user_id) VALUES
('Coding Focus Beats', 'Instrumental and synthwave tracks for programming', TRUE, 1),
('Workout Energy', 'Heavy rock and upbeat tracks for gym', TRUE, 1),
('Chill Ukrainian Vibes', 'Modern and folk Ukrainian music', TRUE, 3),
('Road Trip 2026', 'Best songs for long driving trips', FALSE, 4),
('Top Global Hits', 'Radio favorites from Dua Lipa and The Weeknd', TRUE, 5);

-- 9. playlist_tracks (8 записів)
INSERT INTO playlist_tracks (playlist_id, track_id, position) VALUES
(1, 3, 1),
(1, 4, 2),
(2, 6, 1),
(2, 1, 2),
(3, 5, 1),
(3, 8, 2),
(4, 1, 1),
(5, 7, 1);

-- 10. devices (5 записів)
INSERT INTO devices (user_id, device_name, device_type, is_active) VALUES
(1, 'Ubuntu Workstation', 'Desktop', TRUE),
(1, 'Samsung Galaxy S24', 'Smartphone', FALSE),
(2, 'MacBook Air M2', 'Desktop', TRUE),
(3, 'iPhone 15 Pro', 'Smartphone', TRUE),
(4, 'Living Room Echo', 'SmartSpeaker', TRUE);

-- 11. current_playback (5 записів)
INSERT INTO current_playback (user_id, track_id, device_id, progress_seconds, is_playing) VALUES
(1, 3, 1, 120, TRUE),   -- Taras слухає 'Get Lucky' на Ubuntu
(2, 1, 3, 45, TRUE),    -- Alex слухає 'Blinding Lights'
(3, 5, 4, 110, TRUE),   -- Olena слухає 'Stefania'
(4, 7, 5, 30, FALSE),   -- John поставив на паузу 'Levitating'
(5, 8, NULL, 0, FALSE); -- Marta зараз не має активного пристрою