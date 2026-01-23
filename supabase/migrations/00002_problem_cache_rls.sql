-- Migration: Enable RLS on problem_cache table
-- This migration adds Row Level Security to the problem_cache table

-- Enable RLS on problem_cache
ALTER TABLE problem_cache ENABLE ROW LEVEL SECURITY;

-- Policy: Authenticated users can read from cache (cache is shared/not user-specific)
CREATE POLICY "Authenticated users can read cache" ON problem_cache
    FOR SELECT
    USING (auth.role() = 'authenticated');

-- Policy: Only service role can insert/update cache entries
-- This prevents malicious cache pollution from clients
CREATE POLICY "Service role can insert cache" ON problem_cache
    FOR INSERT
    WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role can update cache" ON problem_cache
    FOR UPDATE
    USING (auth.role() = 'service_role');

-- Policy: Only service role can delete cache entries
CREATE POLICY "Service role can delete cache" ON problem_cache
    FOR DELETE
    USING (auth.role() = 'service_role');

-- Add index on problem_hash for faster lookups if not exists
CREATE INDEX IF NOT EXISTS idx_problem_cache_hash ON problem_cache(problem_hash);

-- Add expiration column for cache TTL management
ALTER TABLE problem_cache
    ADD COLUMN IF NOT EXISTS expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '30 days');

-- Create index on expires_at for efficient cleanup queries
CREATE INDEX IF NOT EXISTS idx_problem_cache_expires ON problem_cache(expires_at);

-- Function to clean expired cache entries (run via cron job)
CREATE OR REPLACE FUNCTION cleanup_expired_cache()
RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM problem_cache WHERE expires_at < NOW();
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
