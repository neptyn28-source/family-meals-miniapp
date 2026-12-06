-- Остатки: где лежит продукт — морозилка, холодильник или шкаф.
alter table public.inventory
  add column if not exists storage text not null default 'fridge';

alter table public.inventory drop constraint if exists inventory_storage_check;
alter table public.inventory
  add constraint inventory_storage_check check (storage in ('freezer', 'fridge', 'pantry'));

-- Разложить то, что уже есть: замороженное — в морозилку, сухое и консервы — в шкаф,
-- крупы, мука, сахар, растительное масло, лук и картофель — тоже в шкаф. Остальное — холодильник.
update public.inventory set storage = 'freezer' where state = 'frozen' or frozen;
update public.inventory set storage = 'pantry'
where storage <> 'freezer' and (
  state in ('dry', 'canned')
  or (not opened and name ~* '(круп|мука|сахар|соль|горох|фасол|чечевиц|рис\M|макарон|спагетти|растительн.*масл|подсолнечн.*масл|оливков.*масл|^лук|картоф|чеснок)')
);
