-- Venta manual: Alfredo de Jesús, 3 entradas, pago móvil BNC desde Provincial, ref 000006741,
-- Bs 30.643,57 (3 × 10 € a tasa 1021,4524 del 10/12). El formulario rechazó su referencia por los
-- ceros a la izquierda (issue #13). Avisos: las 3 a su WhatsApp 04142000258.
do $$
declare
  v_nombre text := 'Alfredo de Jesús';
  v_metodo text := 'pago_movil_bnc';
  v_referencia text := '000006741';
  v_monto_usd_cents int := 3000;
  v_whatsapps text[] := array['04142000258', '04142000258', '04142000258'];
  v_ref text := normalizar_referencia(v_referencia);
  v_tipo text := case when v_metodo like 'pago_movil%' then 'pago_movil' else v_metodo end;
  v_was text[];
  v_id uuid;
  r record;
begin
  select id into v_id from ordenes where tipo = v_tipo and referencia = v_ref;
  if v_id is null then
    for k in 1 .. coalesce(array_length(v_whatsapps, 1), 0) loop
      v_was[k] := normalizar_whatsapp(v_whatsapps[k]);
      if v_whatsapps[k] is not null and v_was[k] is null then
        raise exception 'WhatsApp % inválido: %', k, v_whatsapps[k];
      end if;
    end loop;
    insert into ordenes (nombre, cedula, telefono, whatsapps, cantidad, metodo, referencia, captura,
                         monto_usd_cents, estado, resuelta_en, aprobada_por, dictamen_motivo, pagador)
    values (v_nombre, 'V25973901', coalesce(v_was[1], '0'), v_was, array_length(v_whatsapps, 1), v_metodo, v_ref,
            'manual.jpg', v_monto_usd_cents, 'aprobada', now(), 'admin', 'venta manual, emitida por Mau (issue #13: el formulario rechazó la referencia con ceros a la izquierda)', null)
    returning id into v_id;
    insert into entradas (id, orden_id, whatsapp, avisada_en)
    select id, v_id, v_was[k], case when v_was[k] is null then now() end
    from (select id, row_number() over (order by id)::int as k
          from (select gen_random_uuid() as id from generate_series(1, array_length(v_whatsapps, 1))) g) s;
  end if;
  for r in select o.numero, e.token, e.whatsapp, row_number() over (order by e.id) as k
           from ordenes o join entradas e on e.orden_id = o.id where o.id = v_id order by e.id loop
    raise notice 'orden #% · entrada % · token % · WhatsApp %', r.numero, r.k, r.token, coalesce(r.whatsapp, '(sin aviso)');
  end loop;
end $$;
