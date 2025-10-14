-- SCHEMA: Music Streaming Platform Analytics (PostgreSQL/Standard SQL)

-- 1. Artists Table (Dimension)
CREATE TABLE Artists (
    artist_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    country VARCHAR(100),
    genre_primary VARCHAR(50)
);

-- 2. Users Table (Dimension)
CREATE TABLE Users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    registration_date DATE NOT NULL,
    subscription_type VARCHAR(20) NOT NULL -- 'Free', 'Premium', 'Family'
);

-- 3. Albums Table (Dimension)
CREATE TABLE Albums (
    album_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    artist_id INT REFERENCES Artists(artist_id) ON DELETE CASCADE,
    release_year INT
);

-- 4. Tracks Table (Dimension)
CREATE TABLE Tracks (
    track_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    album_id INT REFERENCES Albums(album_id) ON DELETE CASCADE,
    duration_seconds INT NOT NULL
);

-- 5. Playlists Table (Dimension)
CREATE TABLE Playlists (
    playlist_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES Users(user_id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    creation_date DATE NOT NULL
);

-- 6. PlaylistTracks Table (Junction)
-- Tracks the specific tracks included in a playlist
CREATE TABLE PlaylistTracks (
    playlist_track_id SERIAL PRIMARY KEY,
    playlist_id INT REFERENCES Playlists(playlist_id) ON DELETE CASCADE,
    track_id INT REFERENCES Tracks(track_id) ON DELETE CASCADE,
    added_date DATE NOT NULL
);

-- 7. Streams Table (Fact Table)
-- Records every time a user streams a track for analytical purposes
CREATE TABLE Streams (
    stream_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES Users(user_id) ON DELETE CASCADE,
    track_id INT REFERENCES Tracks(track_id) ON DELETE CASCADE,
    stream_date TIMESTAMP NOT NULL,
    stream_duration_seconds INT -- Actual time the user listened
);

-- Add unique constraint to junction table for integrity
ALTER TABLE PlaylistTracks ADD CONSTRAINT unique_playlist_track UNIQUE (playlist_id, track_id);
