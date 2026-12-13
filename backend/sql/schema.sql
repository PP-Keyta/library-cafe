CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email TEXT  NOT NULL UNIQUE CHECK (email = lower(email)),
    password_hash TEXT NOT NULL,
    display_name TEXT NOT NULL CHECK (char_length(display_name) BETWEEN 1 AND 40),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );

CREATE TABLE tracks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL CHECK (char_length(title) BETWEEN 1 AND 100),
    artist TEXT NOT NULL CHECK (char_length(artist) BETWEEN 1 AND 100),
    file_url TEXT NOT NULL UNIQUE CHECK (file_url LIKE '/audio/%'),
    duration_sec INTEGER NOT NULL CHECK (duration_sec > 0),
    license TEXT NOT NULL,
    source_url TEXT NOT NULL CHECK (source_url LIKE 'https://%')
);

CREATE TABLE rooms (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id BIGINT NOT NULL REFERENCES users (id),
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 60),
    invite_code TEXT NOT NULL UNIQUE CHECK (invite_code ~ '^[A-Z0-9]{6}$'),
    is_public BOOLEAN NOT NULL DEFAULT true,
    max_members SMALLINT  NOT NULL DEFAULT 10 CHECK (max_members BETWEEN 2 AND 20),
    focus_min SMALLINT NOT NULL DEFAULT 25 CHECK (focus_min  BETWEEN 1 AND 120),
    break_min SMALLINT NOT NULL DEFAULT 5 CHECK (break_min BETWEEN 1 AND 60),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE room_members (
    room_id BIGINT NOT NULL REFERENCES rooms (id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (room_id, user_id)
);

CREATE TABLE room_state (
    room_id BIGINT PRIMARY KEY REFERENCES rooms (id) ON DELETE CASCADE,
    phase TEXT NOT NULL DEFAULT 'idle' CHECK (phase IN ('idle','focus', 'break')),
    phase_started_at TIMESTAMPTZ,
    phase_duration_sec INTEGER CHECK (phase_duration_sec > 0),
    paused_at TIMESTAMPTZ,
    current_track_id BIGINT REFERENCES tracks (id),
    track_started_at TIMESTAMPTZ,
    version INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT room_state_phase_times CHECK (
        (phase = 'focus' AND phase_duration_sec IS NOT NULL AND phase_started_at IS NOT NULL) OR
        (phase = 'break' AND phase_duration_sec IS NOT NULL AND phase_started_at IS NOT NULL) OR
        (phase = 'idle'  AND phase_duration_sec IS NULL     AND phase_started_at IS NULL AND paused_at IS NULL)
    ),
    CONSTRAINT room_state_track_times CHECK (
        (current_track_id IS NOT NULL AND track_started_at IS NOT NULL) OR
        (current_track_id IS NULL AND track_started_at IS NULL)
    )
);

