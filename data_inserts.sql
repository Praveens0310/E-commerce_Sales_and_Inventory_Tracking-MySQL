-- DATA INSERTS

-- Artists
INSERT INTO Artists (name, country, genre_primary) VALUES
('The Funk Apostles', 'USA', 'Funk'),          -- 1
('Symphony Nova', 'Canada', 'Classical'),       -- 2
('Rhythm Rebels', 'UK', 'Rock'),               -- 3
('Electro Dream', 'Germany', 'Electronic'),    -- 4
('Jazz Fusion Collective', 'USA', 'Jazz');     -- 5

-- Users
INSERT INTO Users (username, registration_date, subscription_type) VALUES
('alice_listener', '2024-01-01', 'Premium'),   -- 1
('bob_free', '2024-02-15', 'Free'),            -- 2
('charlie_pro', '2024-03-05', 'Premium'),      -- 3
('david_user', '2024-03-20', 'Free'),          -- 4
('emily_vibes', '2024-04-10', 'Premium');      -- 5

-- Albums
INSERT INTO Albums (title, artist_id, release_year) VALUES
('Groove Theory', 1, 2022),                    -- 1
('Celestial Harmonies', 2, 2023),              -- 2
('Midnight Riot', 3, 2021),                     -- 3
('Synthetic Dawn', 4, 2024),                   -- 4
('Cool Breeze', 5, 2022);                      -- 5

-- Tracks
INSERT INTO Tracks (title, album_id, duration_seconds) VALUES
('Track A: Funk Intro', 1, 240),               -- 1
('Track B: Echoes', 2, 300),                   -- 2
('Track C: Power Chord', 3, 210),              -- 3
('Track D: Binary Beat', 4, 180),              -- 4
('Track E: Smooth Sax', 5, 270),               -- 5
('Track F: Electric Pulse', 4, 200),           -- 6
('Track G: Ballad of Fury', 3, 280),           -- 7
('Track H: Orchestral Peak', 2, 350);          -- 8

-- Playlists (User 1 creates a "Favorites" list, User 3 creates a "Workout" list)
INSERT INTO Playlists (user_id, name, creation_date) VALUES
(1, 'Alice Favorites', '2024-01-10'),          -- 1
(3, 'Charlie Workout Mix', '2024-03-15');      -- 2

-- PlaylistTracks
INSERT INTO PlaylistTracks (playlist_id, track_id, added_date) VALUES
(1, 1, '2024-01-11'), (1, 3, '2024-01-11'), (1, 5, '2024-01-12'), (1, 6, '2024-01-12'), -- Playlist 1 Tracks
(2, 3, '2024-03-16'), (2, 4, '2024-03-16'), (2, 6, '2024-03-17'), (2, 7, '2024-03-17'); -- Playlist 2 Tracks

-- Streams (Fact Table - User activity)
INSERT INTO Streams (user_id, track_id, stream_date, stream_duration_seconds) VALUES
(1, 1, '2024-04-01 08:00:00', 240),
(1, 3, '2024-04-01 08:05:00', 210),
(2, 4, '2024-04-01 12:30:00', 180),
(3, 3, '2024-04-02 07:00:00', 210),
(3, 4, '2024-04-02 07:05:00', 180),
(1, 5, '2024-04-02 18:00:00', 270),
(4, 8, '2024-04-03 20:00:00', 350),
(5, 7, '2024-04-04 15:00:00', 280),
(1, 1, '2024-04-05 09:00:00', 240), -- Repeated Stream for Track 1
(3, 4, '2024-04-05 17:00:00', 180), -- Repeated Stream for Track 4
(3, 6, '2024-04-06 06:30:00', 200),
(5, 7, '2024-04-06 14:00:00', 280),
(5, 7, '2024-04-07 14:00:00', 280); -- Track 7 is highly streamed by User 5
