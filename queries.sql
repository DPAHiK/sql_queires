--Вывести количество фильмов в каждой категории, отсортировать по убыванию.
select c.name, count(*) as count
from category c 
join film_category fc on c.category_id = fc.category_id
group by c.name
order by count desc; 

--Вывести 10 актеров, чьи фильмы большего всего арендовали, отсортировать по убыванию.
select a.first_name,
       a.last_name,
       COUNT(r.rental_id) as count
from actor a
join film_actor fa on a.actor_id = fa.actor_id
join film f on fa.film_id = f.film_id
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
group by a.first_name, a.last_name
order by count DESC
LIMIT 10;

--Вывести категорию фильмов, на которую потратили больше всего денег.
select c.name as category_name,
       sum(p.amount) as price
from category c
join film_category fc on c.category_id = fc.category_id
join film f on fc.film_id = f.film_id
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
join payment p on r.rental_id = p.rental_id
group by c.name
order by price desc
limit 1;

--Вывести названия фильмов, которых нет в inventory. Написать запрос без использования оператора IN.
select f.title 
from film f
left join inventory i on f.film_id = i.film_id
where i.film_id is null;

--Вывести топ 3 актеров, которые больше всего появлялись в фильмах в категории “Children”. Если у нескольких актеров одинаковое кол-во фильмов, вывести всех.
with children_actor as (select a.first_name, a.last_name, count(f.title) as count
from actor a
join film_actor fa on a.actor_id = fa.actor_id
join film f on f.film_id = fa.film_id
join film_category fc on fc.film_id = f.film_id
join category c on c.category_id = fc.category_id
where c.name = 'Children'
group by a.first_name, a.last_name
order by count desc),

children_actor_ranked as (select ca.first_name, ca.last_name, ca.count, dense_rank() over(order by count desc) as rank
from children_actor ca) 

select car.first_name, car.last_name, car.count
from children_actor_ranked car
where rank <= 3;

-- вывести города с количеством активных и неактивных клиентов (активный — customer.active = 1). отсортировать по количеству неактивных клиентов по убыванию.
select ci.city,
       count(*) filter (where cu.active = 1)  as active_customers,
       count(*) filter (where cu.active = 0)  as inactive_customers
from city ci
join address a on ci.city_id = a.city_id
join customer cu on cu.address_id = a.address_id
group by  ci.city
order by inactive_customers desc;

--Вывести категорию фильмов, у которой самое большое кол-во часов суммарной аренды в городах (customer.address_id в этом city), и которые начинаются на букву “a”. То же самое сделать для городов в которых есть символ “-”. Написать все в одном запросе.
with category_hours as (select c.name, ci.city, sum(r.return_date - r.rental_date) as sum
from category c 
join film_category fc on c.category_id = fc.category_id
join film f on fc.film_id = f.film_id
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
join customer cu on r.customer_id = cu.customer_id
join address a on cu.address_id = a.address_id
join city ci on a.city_id = ci.city_id
group by c.name, ci.city
order by ci.city asc, sum desc),

category_a as (
select name, city, sum, row_number() over (partition by city order by sum desc) as row_num
from category_hours
where city like 'A%'),

category_dash as (
select name, city, sum, row_number() over (partition by city order by sum desc) as row_num
from category_hours
where city like '%-%')

select name, city, sum
from category_a
where row_num = 1
union all
select name, city, sum
from category_dash
where row_num = 1;