-- Migration: Add avatar_url column to children table
-- Run this if you already have the database and need to add the avatar_url column

ALTER TABLE children 
ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(500) DEFAULT NULL 
AFTER age;

