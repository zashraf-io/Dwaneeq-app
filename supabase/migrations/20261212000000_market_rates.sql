-- Daily market rates, the same for every device (docs/SPEC.md, section 4).
--
-- The daily job in the dwaneeq-backups repo writes them with the database's
-- own login. Devices only read them, through market_rates(). No device can
-- write here, so no user can change another user's rates.

begin;

-- Units of [currency] per one US dollar, as in the devices' exchange_rates.
create table public.market_rates (
  rate_on date not null,
  currency text not null
    check (private.is_currency(currency) and currency <> 'USD'),
  per_usd numeric not null check (per_usd > 0),
  primary key (rate_on, currency)
);
alter table public.market_rates enable row level security;
revoke all on public.market_rates from public, anon, authenticated;

-- The rates of [days] that the server has. A device asks for all the days it
-- misses at once.
create function public.market_rates(days date[], sync_version int)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
begin
  perform private.enter(sync_version);
  if cardinality(days) > 1000 then
    raise exception 'too_many_days';
  end if;
  return coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'rate_on', r.rate_on, 'currency', r.currency,
        -- As text, so no digit is lost on the way.
        'per_usd', r.per_usd::text
      ) order by r.rate_on, r.currency
    )
    from public.market_rates r
    where r.rate_on = any (days)
  ), '[]'::jsonb);
end $$;

revoke all on function public.market_rates(date[], int)
from public, anon, authenticated;
grant execute on function public.market_rates(date[], int) to authenticated;

commit;
