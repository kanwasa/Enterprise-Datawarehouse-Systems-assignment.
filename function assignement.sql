CREATE DEFINER=`root`@`localhost` FUNCTION `fn_event_service_total`(p_event_id INT) RETURNS decimal(12,2)
    READS SQL DATA
    DETERMINISTIC
BEGIN
  DECLARE total DECIMAL(12,2);

  SELECT COALESCE(SUM(quantity * unit_price), 0)
  INTO total
  FROM event_booking_service
  WHERE event_booking_id = p_event_id;

  RETURN total;
END