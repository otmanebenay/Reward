select cron.schedule(
  'security-event-log-retention',
  '15 3 * * *',
  $job$delete from private.security_event_logs where expires_at < now();$job$
);
