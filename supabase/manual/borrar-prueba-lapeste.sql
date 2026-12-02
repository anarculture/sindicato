-- Borra la compra de prueba del evento La Peste (2-dic-2026): la orden, sus entradas y la lectura de
-- su captura. Solo toca referencias PRUEBALP…; la última línea debe imprimir 0.
delete from lecturas where path in (select captura from ordenes where referencia like 'PRUEBALP%');
delete from entradas where orden_id in (select id from ordenes where referencia like 'PRUEBALP%');
delete from ordenes where referencia like 'PRUEBALP%';
select count(*) as quedan from ordenes where referencia like 'PRUEBALP%';
