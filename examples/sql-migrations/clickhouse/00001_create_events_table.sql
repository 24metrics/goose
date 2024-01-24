-- +goose Up
CREATE TABLE IF NOT EXISTS events (
    EventDate Date,
    EventTime DateTime,
    OsID      UInt8
) Engine=MergeTree
ORDER BY (EventDate);

-- +goose Down
DROP TABLE events;
