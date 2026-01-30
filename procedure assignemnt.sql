CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_events_in_hall_range`(
  IN p_hall_id INT,
  IN p_start_dt DATETIME,
  IN p_end_dt DATETIME
)
BEGIN
  SELECT event_booking_id, event_title, start_dt, end_dt, booking_status
  FROM event_booking
  WHERE hall_id = p_hall_id
    AND start_dt >= p_start_dt
    AND end_dt <= p_end_dt
  ORDER BY start_dt;
END